import 'dart:async';
import 'dart:io';

import 'package:quickie_core/quickie_core.dart' as core;

import '../../../../core/entities/picked_file.dart';
import '../../../../core/platform/platform_bridge.dart';
import '../../../transfer/data/datasources/file_sources.dart';
import '../../../transfer/data/datasources/network_data_source.dart';
import '../../../transfer/data/repositories/transfer_repository_impl.dart';
import '../../../transfer/domain/entities/nearby_device.dart';
import '../../../transfer/domain/entities/pairing.dart';
import '../../domain/entities/group_state.dart';
import '../../domain/repositories/group_repository.dart';
import '../../../../core/l10n/l10n.dart';

class GroupRepositoryImpl implements GroupRepository {
  GroupRepositoryImpl({
    required NetworkDataSource network,
    required TransferRepositoryImpl transfers,
    required PlatformBridge bridge,
  }) : _network = network,
       _transfers = transfers,
       _bridge = bridge;

  final NetworkDataSource _network;
  final TransferRepositoryImpl _transfers;
  final PlatformBridge _bridge;

  core.GroupHost? _host;
  GroupHostState? _state;
  StreamSubscription<List<core.GroupMember>>? _membersSub;
  final _controller = StreamController<GroupHostState>.broadcast();
  HotspotInfo? _hotspot;

  core.GroupJoin? _join;

  // ---------------------------------------------------------------------------
  // Hosting

  @override
  Future<GroupHostState> host() async {
    if (_host != null && _state != null) return _state!;
    await _transfers.start();
    final code = core.newPairingCode();
    final host = core.GroupHost(
      identity: _network.identity,
      info: _transfers.myInfo(),
      code: code,
    );
    await host.start();
    _host = host;
    final info = _transfers.myInfo();
    _network.setOverride(
      core.Announcement(
        id: _network.identity.id,
        name: info.name,
        model: info.model,
        color: info.color,
        port: host.port!,
        mode: core.AnnounceMode.group,
        codeTag: core.codeTagFor(code),
      ),
    );
    _state = GroupHostState(
      code: code,
      qrData: await _qr(code),
      members: const [],
    );
    _membersSub = host.changes.listen((members) {
      _emit(
        _state!.copyWith(
          joining: host.joining,
          members: [
            for (final m in members)
              GroupMemberView(
                id: m.peer.id,
                name: m.peer.info.name,
                colorIndex: m.peer.info.color,
              ),
          ],
        ),
      );
    });
    return _state!;
  }

  Future<String> _qr(String code) async {
    final info = _transfers.myInfo();
    return core.QrPayload(
      kind: core.QrKind.group,
      identityKey: _network.identity.publicKey,
      name: info.name,
      color: info.color,
      addresses: await NetworkDataSource.localAddresses(),
      port: _host!.port!,
      code: code,
      ssid: _hotspot?.ssid,
      passphrase: _hotspot?.passphrase,
      security: _hotspot?.security,
    ).encode();
  }

  void _emit(GroupHostState s) {
    _state = s;
    if (!_controller.isClosed) _controller.add(s);
  }

  @override
  Stream<GroupHostState> watchHost() => _controller.stream;

  @override
  Future<GroupHostState> startDirectLink() async {
    final state = _state;
    if (state == null) throw StateError('Not hosting');
    if (_hotspot == null && await NetworkDataSource.phoneHotspotAddress() != null) {
      throw SocketException(tr.phoneHotspotOnGroup);
    }
    _hotspot ??= await _bridge.startHotspot();
    if (_hotspot == null) {
      throw SocketException(tr.directLinkNotAvailable);
    }
    await Future<void>.delayed(const Duration(seconds: 1));
    _emit(
      state.copyWith(
        qrData: await _qr(state.code),
        hotspotSsid: _hotspot!.ssid,
        hotspotPassphrase: _hotspot!.passphrase,
      ),
    );
    return _state!;
  }

  @override
  Future<List<String>> sendToAll(List<PickedFile> files) async {
    final host = _host;
    if (host == null || host.members.isEmpty) return const [];
    final sources = [for (final f in files) fileSourceFor(f, _bridge)];
    final sessions = host.sendToAll(sources);
    final groupId = _state!.code;
    for (final s in sessions) {
      _transfers.track(s.job, groupId: groupId);
    }
    final ids = [for (final s in sessions) s.job.id];
    _emit(_state!.copyWith(sending: true, transferIds: ids));
    _network.setOverride(null);
    return ids;
  }

  @override
  Future<void> stopHosting() async {
    await _membersSub?.cancel();
    _membersSub = null;
    final host = _host;
    _host = null;
    _state = null;
    _network.setOverride(null);
    await host?.close();
    if (_hotspot != null) {
      _hotspot = null;
      try {
        await _bridge.stopHotspot();
      } catch (_) {}
    }
  }

  // ---------------------------------------------------------------------------
  // Joining

  bool _joinedWifi = false;

  @override
  Future<String> join({PeerQr? qr, String? code, NearbyDevice? device}) async {
    await _transfers.start();
    var endpoints = <core.Endpoint>[
      if (qr != null)
        for (final a in qr.addresses) core.Endpoint(a, qr.port),
      if (device != null && device.host != null) core.Endpoint(device.host!, device.port),
    ];
    if (qr != null && qr.hasHotspot && !await _reachable(endpoints)) {
      final joined = await _bridge
          .joinWifi(qr.ssid!, qr.passphrase!, security: qr.security)
          .catchError((_) => const JoinResult(ok: false));
      _joinedWifi = joined.ok;
      if (joined.gateway != null) {
        endpoints = [core.Endpoint(joined.gateway!, qr.port), ...endpoints];
      }
    }
    final join = core.GroupJoin(
      identity: _network.identity,
      info: _transfers.myInfo(),
      endpoints: endpoints,
      config: _transfers.receiveConfig,
      expectedHostId: qr?.peerId ?? device?.id,
      code: qr == null ? code : null,
    );
    final host = await join.connect();
    _join = join;
    return host.info.name;
  }

  @override
  Future<String?> waitForTransfer() async {
    final join = _join;
    if (join == null) return null;
    final job = await join.waitForTransfer();
    if (job == null) {
      await leave();
      return null;
    }
    _transfers.track(job, groupId: 'joined');
    if (_joinedWifi) {
      unawaited(
        job.changes.firstWhere((j) => j.status.isFinished).then((_) {
          _joinedWifi = false;
          return _bridge.leaveWifi();
        }).catchError((_) {}),
      );
    }
    return job.id;
  }

  @override
  Future<void> leave() async {
    await _join?.leave();
    _join = null;
    if (_joinedWifi) {
      _joinedWifi = false;
      try {
        await _bridge.leaveWifi();
      } catch (_) {}
    }
  }

  Future<bool> _reachable(List<core.Endpoint> endpoints) async {
    for (final e in endpoints) {
      try {
        final s = await Socket.connect(
          e.host,
          e.port,
          timeout: const Duration(milliseconds: 1200),
        );
        s.destroy();
        return true;
      } catch (_) {}
    }
    return false;
  }
}
