/// Group send: one sender, up to eight receivers.
///
/// The host listens; receivers join by scanning the host's QR code or typing
/// its code. When the host sends, every member gets its own encrypted session
/// and all of them run at the same time, so nobody waits in line.
library;

import 'dart:async';
import 'dart:io';

import '../crypto/identity.dart';
import '../crypto/secure_channel.dart';
import '../protocol/frames.dart';
import 'models.dart';
import 'receive_session.dart';
import 'send_session.dart';

class GroupMember {
  GroupMember(this.channel, this.watch);
  final SecureChannel channel;

  /// Pending read that completes if the member leaves before the send starts.
  final Future<Message?> watch;
  bool left = false;

  RemotePeer get peer => channel.peer;
}

class GroupHost {
  GroupHost({
    required this.identity,
    required this.info,
    required this.code,
    this.maxMembers = 8,
  });

  final DeviceIdentity identity;
  final PeerInfo info;
  final String code;
  final int maxMembers;

  ServerSocket? _server;
  final List<GroupMember> _members = [];
  final _changes = StreamController<List<GroupMember>>.broadcast();
  bool _sending = false;
  int _joining = 0;

  int? get port => _server?.port;

  /// Phones in the middle of joining (handshake running).
  int get joining => _joining;
  List<GroupMember> get members =>
      _members.where((m) => !m.left).toList(growable: false);
  Stream<List<GroupMember>> get changes => _changes.stream;

  Future<void> start({int preferredPort = 47830}) async {
    ServerSocket? server;
    for (var p = preferredPort; p < preferredPort + 10 && server == null; p++) {
      try {
        server = await ServerSocket.bind(InternetAddress.anyIPv4, p);
      } catch (_) {}
    }
    server ??= await ServerSocket.bind(InternetAddress.anyIPv4, 0);
    _server = server;
    server.listen(_handle, onError: (_) {});
  }

  Future<void> _handle(Socket socket) async {
    if (_sending || members.length >= maxMembers) {
      socket.destroy();
      return;
    }
    _joining++;
    _emit();
    SecureChannel ch;
    try {
      ch = await SecureChannel.respond(
        socket,
        identity: identity,
        info: info.withRole('group'),
        pairingCode: code,
      );
    } catch (_) {
      _joining--;
      _emit();
      return;
    }
    _joining--;
    if (ch.peer.info.role != 'join') {
      _emit();
      await ch.close();
      return;
    }
    _members.removeWhere((m) => m.peer.id == ch.peer.id);
    final watch = ch.receive();
    final member = GroupMember(ch, watch);
    watch.then(
      (m) {
        if (!_sending) _leave(member);
      },
      onError: (_) => _leave(member),
    );
    _members.add(member);
    _emit();
  }

  void _leave(GroupMember m) {
    m.left = true;
    unawaited(m.channel.close());
    _emit();
  }

  void _emit() {
    if (!_changes.isClosed) _changes.add(members);
  }

  /// Starts one send session per member over the existing connections.
  List<SendSession> sendToAll(List<FileSource> sources) {
    _sending = true;
    final sessions = <SendSession>[];
    final transferBase = newTransferId();
    var i = 0;
    for (final m in members) {
      final session = SendSession(
        identity: identity,
        myInfo: info,
        sources: sources,
        channel: m.channel,
        pendingReceive: m.watch,
        peerInfo: m.peer.info,
        transferId: '${transferBase.substring(0, 14)}${(i++).toRadixString(16).padLeft(2, '0')}',
      );
      sessions.add(session);
      unawaited(session.run());
    }
    unawaited(_server?.close());
    _server = null;
    return sessions;
  }

  Future<void> close() async {
    await _server?.close();
    _server = null;
    if (!_sending) {
      for (final m in _members) {
        await m.channel.close();
      }
    }
    await _changes.close();
  }
}

/// Joins a group as a receiver. [onJob] fires when the host starts sending;
/// the returned future completes when the transfer ends.
class GroupJoin {
  GroupJoin({
    required this.identity,
    required this.info,
    required this.endpoints,
    required this.config,
    this.expectedHostId,
    this.code,
  });

  final DeviceIdentity identity;
  final PeerInfo info;
  final List<Endpoint> endpoints;
  final ReceiveConfig config;
  final String? expectedHostId;
  final String? code;

  SecureChannel? _ch;
  RemotePeer? get host => _ch?.peer;

  /// Connects and completes the handshake.
  Future<RemotePeer> connect() async {
    Object? last;
    for (final ep in endpoints) {
      try {
        final socket = await Socket.connect(
          ep.host,
          ep.port,
          timeout: const Duration(seconds: 4),
        );
        socket.setOption(SocketOption.tcpNoDelay, true);
        _ch = await SecureChannel.initiate(
          socket,
          identity: identity,
          info: info.withRole('join'),
          expectedPeerId: expectedHostId,
          pairingCode: expectedHostId == null ? code : null,
        );
        return _ch!.peer;
      } on HandshakeException {
        rethrow;
      } catch (e) {
        last = e;
      }
    }
    throw last ?? const SocketException('Could not reach the group');
  }

  /// Waits for the host's offer and receives it. Joining is consent, so the
  /// offer is accepted without another prompt.
  Future<TransferJob?> waitForTransfer() async {
    final ch = _ch;
    if (ch == null) throw StateError('connect() first');
    final m = await ch.receive();
    if (m == null || m.type != MsgType.offer) {
      await ch.close();
      return null;
    }
    final offer = TransferOffer.fromJson(m.json);
    final session = ReceiveSession(
      peer: ch.peer,
      offer: offer,
      config: config,
    );
    unawaited(session.attach(ch));
    return session.job;
  }

  Future<void> leave() async => _ch?.close();
}
