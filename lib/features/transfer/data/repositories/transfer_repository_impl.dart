import 'dart:async';
import 'dart:io';

import 'package:quickie_core/quickie_core.dart' as core;

import '../../../../core/entities/hotspot_problem.dart';
import '../../../../core/entities/picked_file.dart';
import '../../../../core/platform/platform_bridge.dart';
import '../../../friends/domain/entities/friend.dart';
import '../../../friends/domain/repositories/friends_repository.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../domain/entities/pairing.dart';
import '../../domain/entities/transfer_view.dart';
import '../../domain/repositories/transfer_repository.dart';
import '../datasources/ble_data_source.dart';
import '../datasources/file_sources.dart';
import '../datasources/network_data_source.dart';
import '../datasources/save_location_data_source.dart';
import '../mappers/transfer_mappers.dart';
import '../../../../core/l10n/l10n.dart';

class _Tracked {
  _Tracked(this.job, {this.groupId, this.port});
  final core.TransferJob job;
  final String? groupId;
  final int? port;
  StreamSubscription<core.TransferJob>? sub;
  bool reportedFinished = false;
  bool joinedWifi = false;

  /// Waiting for Android to join the receiver's hotspot.
  bool joiningHotspot = false;
}

class TransferRepositoryImpl implements TransferRepository {
  TransferRepositoryImpl({
    required NetworkDataSource network,
    required SaveLocationDataSource saveLocation,
    required PlatformBridge bridge,
    required ProfileRepository profile,
    required FriendsRepository friends,
    required BleDataSource ble,
    required DiscoveryRepository discovery,
  }) : _network = network,
       _save = saveLocation,
       _bridge = bridge,
       _profile = profile,
       _friends = friends,
       _ble = ble,
       _discovery = discovery;

  final BleDataSource _ble;
  final DiscoveryRepository _discovery;
  final NetworkDataSource _network;
  final SaveLocationDataSource _save;
  final PlatformBridge _bridge;
  final ProfileRepository _profile;
  final FriendsRepository _friends;

  core.DeviceIdentity get _identity => _network.identity;

  core.ReceiveServer? _server;
  core.ReceiveConfig? _config;
  Future<void>? _starting;
  bool _stopHotspotWhenIdle = false;

  final Map<String, _Tracked> _jobs = {};
  final _listController = StreamController<List<TransferView>>.broadcast();
  final _finishedController = StreamController<TransferView>.broadcast();
  final _incomingController = StreamController<IncomingOffer>.broadcast();
  final _withdrawnController = StreamController<String>.broadcast();
  final Map<String, Completer<core.IncomingDecision>> _offers = {};
  final Map<String, core.RemotePeer> _offerPeers = {};
  Timer? _emitTimer;
  bool _serviceRunning = false;

  bool _receiveMode = false;
  String? _code;
  DateTime _visibleUntil = DateTime.now();
  Timer? _receiveTimer;
  HotspotInfo? _hotspot;
  HotspotProblem? _hotspotProblem;
  final _receiveInfoController = StreamController<ReceiveInfo>.broadcast();

  core.PeerInfo myInfo() {
    final p = _profile.current;
    return core.PeerInfo(
      name: p.displayName,
      model: p.deviceModel,
      color: p.colorIndex,
    );
  }

  // ---------------------------------------------------------------------------
  // Lifecycle

  @override
  Future<void> start() => _starting ??= _start();

  Future<void> _start() async {
    await _network.start();
    final root = await _save.root();
    _config = core.ReceiveConfig(
      saveRoot: root,
      subfolderFor: (f) => SaveLocationDataSource.subfolderFor(f.name),
      onFileSaved: (path, _) => _bridge.scanFile(path).catchError((_) {}),
    );
    final server = core.ReceiveServer(
      identity: _identity,
      info: myInfo,
      currentCode: () => _receiveMode ? _code : null,
      allowNewFrom: (peer) =>
          _receiveMode || _friends.byId(peer.id) != null,
      decide: _decide,
      config: () => _config!,
      onJob: (job) => _track(job),
    );
    await server.start();
    _server = server;
    _announce();
    _profile.watch().listen((_) => _announce());
    _ble.linkRequests.listen(_onLinkRequested);
    _bridge.hotspotStopped.listen((_) => _onHotspotStopped());
    unawaited(core.ReceiveServer.cleanStalePartials(root));
  }

  /// Android closed the hotspot: Receive must stop showing it as on.
  Future<void> _onHotspotStopped() async {
    if (_hotspot == null) return;
    _hotspot = null;
    _hotspotProblem = HotspotProblem.stopped;
    if (_receiveMode) _receiveInfoController.add(await _receiveInfo());
  }

  /// A phone that heard us over Bluetooth asks for a direct link: start the
  /// hotspot (only while Receive is open) and send back its details.
  Future<void> _onLinkRequested(String address) async {
    if (!_receiveMode) {
      await _ble.respondLink(address, LinkOffer.refusal());
      return;
    }
    // The phone's own hotspot is on: Android allows no direct link beside
    // it, so tell the sender to join that hotspot instead.
    if (_hotspot == null && await NetworkDataSource.phoneHotspotAddress() != null) {
      await _ble.respondLink(address, LinkOffer.phoneHotspot(_server!.port!).encode());
      return;
    }
    try {
      await startDirectLink();
      final h = _hotspot!;
      await _ble.respondLink(
        address,
        LinkOffer(
          ssid: h.ssid,
          passphrase: h.passphrase,
          security: h.security,
          port: _server!.port!,
        ).encode(),
      );
    } catch (e) {
      await _ble.respondLink(address, LinkOffer.refusal());
      // Show Receive why the asking phone could not connect.
      _hotspotProblem = hotspotProblemOf(e);
      _receiveInfoController.add(await _receiveInfo());
    }
  }

  Future<void> _advertiseBle() async {
    final info = myInfo();
    await _ble.advertise(
      deviceId: _identity.id,
      name: info.name,
      color: info.color,
      port: _server!.port!,
    );
  }

  void _announce() {
    final server = _server;
    if (server == null) return;
    final info = myInfo();
    _network.setBase(
      core.Announcement(
        id: _identity.id,
        name: info.name,
        model: info.model,
        color: info.color,
        port: server.port!,
        mode: _receiveMode
            ? core.AnnounceMode.receive
            : core.AnnounceMode.friends,
        codeTag: _receiveMode && _code != null ? core.codeTagFor(_code!) : null,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Transfers list

  @override
  List<TransferView> get current => [
    for (final t in _jobs.values)
      TransferMappers.view(t.job, groupId: t.groupId, joiningHotspot: t.joiningHotspot),
  ]..sort((a, b) => b.startedAt.compareTo(a.startedAt));

  @override
  Stream<List<TransferView>> watch() => _listController.stream;

  @override
  Stream<TransferView> get finished => _finishedController.stream;

  /// Registers a job from this repository or another feature (group send).
  void track(core.TransferJob job, {String? groupId, int? port}) =>
      _track(job, groupId: groupId, port: port);

  _Tracked _track(core.TransferJob job, {String? groupId, int? port}) {
    final t = _Tracked(job, groupId: groupId, port: port);
    _jobs[job.id] = t;
    t.sub = job.changes.listen((_) => _onJobChanged(t));
    _onJobChanged(t);
    return t;
  }

  void _onJobChanged(_Tracked t) {
    if (t.job.status.isFinished && !t.reportedFinished) {
      t.reportedFinished = true;
      _onFinished(t);
    }
    _emitTimer ??= Timer(const Duration(milliseconds: 120), () {
      _emitTimer = null;
      _listController.add(current);
      _updateService();
    });
  }

  void _onFinished(_Tracked t) {
    final view = TransferMappers.view(t.job, groupId: t.groupId);
    _finishedController.add(view);
    // Settings → Sound when done (a group send would ring once per member).
    if (view.status == TStatus.completed && view.groupId == null && _bridge.doneSound) {
      unawaited(_bridge.playDone().catchError((_) {}));
    }
    if (t.joinedWifi) unawaited(_bridge.leaveWifi().catchError((_) {}));
    final peer = t.job.peer;
    if (peer != null && view.status == TStatus.completed) {
      final friend = _friends.byId(peer.id);
      if (friend != null) {
        unawaited(
          _friends.upsert(
            friend.copyWith(
              name: peer.info.name,
              model: peer.info.model,
              colorIndex: peer.info.color,
              lastHost: peer.address.address,
              lastPort: t.port,
            ),
          ),
        );
      }
    }
  }

  void _updateService() {
    final active = _jobs.values.where((t) => !t.job.status.isFinished).length;
    if (active > 0 && !_serviceRunning) {
      _serviceRunning = true;
      unawaited(
        _bridge
            .startTransferService('Quickie', tr.transferringFiles)
            .catchError((_) {}),
      );
    } else if (active == 0 && _serviceRunning) {
      _serviceRunning = false;
      unawaited(_bridge.stopTransferService().catchError((_) {}));
    }
    if (active == 0 && _stopHotspotWhenIdle && !_receiveMode) {
      _stopHotspotWhenIdle = false;
      unawaited(stopDirectLink());
    }
  }

  // ---------------------------------------------------------------------------
  // Receiving

  @override
  Stream<IncomingOffer> get incomingOffers => _incomingController.stream;

  @override
  Stream<String> get withdrawnOffers => _withdrawnController.stream;

  Future<core.IncomingDecision> _decide(core.IncomingRequest req) async {
    final friend = _friends.byId(req.peer.id);
    final free = await _save.freeSpace();
    final total = req.offer.totalBytes;
    final fits = free == null || free > total;
    if (friend != null && friend.alwaysAccept && fits) {
      return const core.IncomingDecision(accept: true);
    }
    final counts = req.offer.countsByKind;
    final photos = counts[core.FileKind.photo] ?? 0;
    final videos = counts[core.FileKind.video] ?? 0;
    final id = core.newTransferId();
    final completer = Completer<core.IncomingDecision>();
    _offers[id] = completer;
    _offerPeers[id] = req.peer;
    _incomingController.add(
      IncomingOffer(
        id: id,
        transferId: req.offer.transferId,
        peerId: req.peer.id,
        peerName: req.peer.info.name,
        peerModel: req.peer.info.model,
        peerColor: req.peer.info.color,
        fileCount: req.offer.files.length,
        totalBytes: total,
        photoCount: photos,
        videoCount: videos,
        otherCount: req.offer.files.length - photos - videos,
        fileNames: [for (final f in req.offer.files.take(12)) f.name],
        text: req.offer.text,
        verificationCode: req.verificationCode,
        isFriend: friend != null,
        freeBytes: free,
      ),
    );
    unawaited(
      req.cancelled.then((_) {
        _offerPeers.remove(id);
        if (_offers.remove(id) != null) _withdrawnController.add(id);
      }),
    );
    return completer.future;
  }

  @override
  void respond(String offerId, {required bool accept, bool trust = false}) {
    final completer = _offers.remove(offerId);
    final peer = _offerPeers.remove(offerId);
    if (completer == null || completer.isCompleted) return;
    if (accept && trust && peer != null) {
      unawaited(
        trustPeer(
          id: peer.id,
          name: peer.info.name,
          model: peer.info.model,
          color: peer.info.color,
          alwaysAccept: true,
        ),
      );
    }
    completer.complete(core.IncomingDecision(accept: accept));
  }

  /// Saves the sender of an offer as a friend (used with "Always accept").
  Future<void> trustPeer({
    required String id,
    required String name,
    required String model,
    required int color,
    required bool alwaysAccept,
  }) async {
    final existing = _friends.byId(id);
    await _friends.upsert(
      (existing ??
              Friend(
                id: id,
                name: name,
                model: model,
                colorIndex: color,
                addedAt: DateTime.now(),
              ))
          .copyWith(alwaysAccept: alwaysAccept),
    );
  }

  @override
  Future<ReceiveInfo> enterReceiveMode() async {
    await start();
    _receiveMode = true;
    _stopHotspotWhenIdle = false;
    _code ??= core.newPairingCode();
    _visibleUntil = DateTime.now().add(const Duration(minutes: 10));
    _receiveTimer?.cancel();
    _receiveTimer = Timer(const Duration(minutes: 10), leaveReceiveMode);
    _announce();
    _network.discovery.query();
    unawaited(_advertiseBle());
    // Open the hotspot straight away, like other sharing apps do, so the QR
    // code always carries it: a sender on another Wi-Fi (or none) joins it
    // with one tap, without waiting for a Bluetooth request that may never
    // come. Phones on the same Wi-Fi still connect over it first. Phones
    // that cannot run a hotspot beside Wi-Fi open a Wi-Fi Direct group
    // instead, which joins the same way and keeps their Wi-Fi connected.
    // With the phone's own hotspot on, Android allows no second one;
    // other phones join that hotspot instead. If it cannot open, Receive
    // shows why (Location off, permission...) with a fix.
    final phoneHotspot = await NetworkDataSource.phoneHotspotAddress();
    if (phoneHotspot == null) await _openHotspot();
    return _receiveInfo();
  }

  /// Opens the hotspot, remembering why when it cannot. Calls that overlap
  /// (Fix tapped while coming back from Settings) share one attempt.
  Future<void> _openHotspot() => _opening ??= () async {
    try {
      await startDirectLink();
      _hotspotProblem = null;
    } catch (e) {
      _hotspotProblem = hotspotProblemOf(e);
    } finally {
      _opening = null;
    }
  }();
  Future<void>? _opening;

  @override
  Future<ReceiveInfo> retryHotspot() async {
    if (_hotspot == null && await NetworkDataSource.phoneHotspotAddress() == null) {
      await _openHotspot();
    }
    final info = await _receiveInfo();
    _receiveInfoController.add(info);
    return info;
  }

  @override
  Stream<ReceiveInfo> watchReceiveInfo() => _receiveInfoController.stream;

  @override
  void leaveReceiveMode() {
    _receiveMode = false;
    _code = null;
    _hotspotProblem = null;
    _receiveTimer?.cancel();
    _receiveTimer = null;
    _announce();
    unawaited(_ble.stopAdvertising());
    if (_hotspot == null) return;
    // A transfer may be running over the direct link: keep it up until done.
    final busy = _jobs.values.any((t) => !t.job.status.isFinished);
    if (busy) {
      _stopHotspotWhenIdle = true;
    } else {
      unawaited(stopDirectLink());
    }
  }

  @override
  Future<ReceiveInfo> startDirectLink() async {
    _hotspot ??= await _bridge.startHotspot();
    if (_hotspot == null) {
      throw SocketException(tr.directLinkNotAvailable);
    }
    // Give the hotspot interface a moment to get its address.
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final addrs = await NetworkDataSource.localAddresses();
      if (addrs.isNotEmpty) break;
    }
    final info = await _receiveInfo();
    _receiveInfoController.add(info);
    return info;
  }

  @override
  Future<void> stopDirectLink() async {
    if (_hotspot == null) return;
    _hotspot = null;
    try {
      await _bridge.stopHotspot();
    } catch (_) {}
  }

  Future<ReceiveInfo> _receiveInfo() async {
    final addresses = await NetworkDataSource.localAddresses();
    final info = myInfo();
    final port = _server!.port!;
    final hotspot = _hotspot;
    final qr = core.QrPayload(
      kind: core.QrKind.receive,
      identityKey: _identity.publicKey,
      name: info.name,
      color: info.color,
      addresses: addresses,
      port: port,
      code: _code ?? '',
      ssid: hotspot?.ssid,
      passphrase: hotspot?.passphrase,
      security: hotspot?.security,
    );
    final phoneHotspotOn = hotspot == null && await NetworkDataSource.phoneHotspotAddress() != null;
    return ReceiveInfo(
      code: _code ?? '',
      qrData: qr.encode(),
      addresses: addresses,
      port: port,
      visibleUntil: _visibleUntil,
      hotspotSsid: hotspot?.ssid,
      hotspotPassphrase: hotspot?.passphrase,
      phoneHotspotOn: phoneHotspotOn,
      hotspotProblem: hotspot == null && !phoneHotspotOn ? _hotspotProblem ?? HotspotProblem.failed : null,
    );
  }

  // ---------------------------------------------------------------------------
  // Sending

  @override
  Future<String> send(SendTarget target, List<PickedFile> files, {String? text}) async {
    await start();
    final sources = [for (final f in files) fileSourceFor(f, _bridge)];

    var endpoints = <core.Endpoint>[];
    String? expectedId;
    String? code;
    String? bleAddress;
    core.PeerInfo? peerInfo;
    PeerQr? qr;
    switch (target) {
      case NearbyTarget(:final device):
        if (device.host != null) endpoints = [core.Endpoint(device.host!, device.port)];
        bleAddress = device.bleAddress;
        expectedId = device.id;
        peerInfo = core.PeerInfo(name: device.name, model: device.model, color: device.colorIndex);
      case FriendTarget(:final friend):
        expectedId = friend.id;
        endpoints = _endpointsFor(friend.id);
        if (endpoints.isEmpty && friend.lastHost != null && friend.lastPort != null) {
          endpoints = [core.Endpoint(friend.lastHost!, friend.lastPort!)];
        }
        bleAddress = _ble.byId(friend.id)?.address;
        peerInfo = core.PeerInfo(name: friend.name, model: friend.model, color: friend.colorIndex);
      case QrTarget(qr: final q):
        qr = q;
        expectedId = q.peerId;
        endpoints = [for (final a in q.addresses) core.Endpoint(a, q.port)];
        peerInfo = core.PeerInfo(name: q.name, model: '', color: q.colorIndex);
      case CodeTarget(code: final c, :final device):
        code = c;
        expectedId = device.id;
        if (device.host != null) endpoints = [core.Endpoint(device.host!, device.port)];
        bleAddress = device.bleAddress;
        peerInfo = core.PeerInfo(name: device.name, model: device.model, color: device.colorIndex);
    }

    final pinnedId = expectedId;
    late final core.SendSession session;
    session = core.SendSession(
      identity: _identity,
      myInfo: myInfo(),
      sources: sources,
      text: text,
      endpoints: endpoints,
      refreshEndpoints: () async {
        final fresh = _endpointsFor(pinnedId);
        return fresh.isNotEmpty ? fresh : session.endpoints;
      },
      expectedPeerId: expectedId,
      pairingCode: code,
      peerInfo: peerInfo,
    );
    final tracked = _track(
      session.job,
      port: endpoints.isEmpty ? null : endpoints.first.port,
    );

    final scanned = qr;
    final knownBle = bleAddress;
    unawaited(() async {
      try {
        await _connectPath(session, tracked, scanned, pinnedId, knownBle, target.displayName);
      } catch (e) {
        session.job.finish(core.TransferStatus.failed, error: core.describeError(e));
      }
    }());
    return session.job.id;
  }

  /// The fallback ladder: shared network first; otherwise the hotspot in a
  /// scanned QR code; otherwise ask the phone over Bluetooth to open one.
  Future<void> _connectPath(
    core.SendSession session,
    _Tracked tracked,
    PeerQr? qr,
    String? peerId,
    String? bleAddress,
    String name,
  ) async {
    final endpoints = session.endpoints;
    if (endpoints.isNotEmpty && await _reachable(endpoints)) {
      await session.run();
      return;
    }
    LinkOffer? link;
    if (qr != null && qr.hasHotspot) {
      link = LinkOffer(
        ssid: qr.ssid!,
        passphrase: qr.passphrase!,
        security: qr.security,
        port: qr.port,
      );
    }
    if (link == null && peerId != null) {
      final address = bleAddress ?? (await _discovery.findById(peerId))?.bleAddress;
      if (address != null) link = await _ble.requestLink(address);
    }
    if (link == null) {
      if (endpoints.isEmpty) {
        session.job.finish(
          core.TransferStatus.failed,
          error: tr.notNearbyAskReceive(name),
        );
        return;
      }
      await session.run();
      return;
    }
    if (link.phoneHotspot) {
      session.job.finish(core.TransferStatus.failed, error: tr.joinTheirHotspot(name));
      return;
    }
    // The transfer screen explains Android's "Connect to device?" prompt.
    tracked.joiningHotspot = true;
    _onJobChanged(tracked);
    final joined = await _bridge
        .joinWifi(link.ssid, link.passphrase, security: link.security)
        .catchError((_) => const JoinResult(ok: false));
    tracked.joiningHotspot = false;
    _onJobChanged(tracked);
    if (!joined.ok) {
      session.job.finish(
        core.TransferStatus.failed,
        error: tr.couldNotJoinDirectLink(name, link.ssid),
      );
      return;
    }
    tracked.joinedWifi = true;
    session.endpoints = [
      if (joined.gateway != null) core.Endpoint(joined.gateway!, link.port),
      ...endpoints,
    ];
    await session.run();
  }

  List<core.Endpoint> _endpointsFor(String? id) {
    if (id == null) return const [];
    return [
      for (final p in _network.discovery.current)
        if (p.id == id) core.Endpoint(p.address.address, p.port),
    ];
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

  core.TransferJob? _job(String id) => _jobs[id]?.job;

  @override
  void pause(String id) => _job(id)?.pause();
  @override
  void resume(String id) => _job(id)?.resume();
  @override
  void cancel(String id) => _job(id)?.cancel();
  @override
  void retry(String id) => _job(id)?.retryNow();

  @override
  PeerQr? parseQr(String raw) {
    final p = core.QrPayload.tryParse(raw);
    return p == null ? null : TransferMappers.qr(p);
  }

  @override
  Future<String> saveRoot() => _save.root();

  /// For other features in the data layer (group send, browser transfer).
  core.ReceiveConfig get receiveConfig => _config!;
  core.DeviceIdentity get identity => _identity;
}
