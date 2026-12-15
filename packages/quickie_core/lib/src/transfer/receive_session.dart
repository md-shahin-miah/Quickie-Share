/// The receiving side of a transfer, plus the TCP server that accepts
/// incoming connections.
///
/// Files are written to `<saveRoot>/.partial/<transferId>/<index>.part` and
/// moved into place only after their SHA-256 matches the sender's. The length
/// of a `.part` file is the resume offset, so an interrupted transfer
/// continues from the last byte on disk, even after the app restarts.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../crypto/identity.dart';
import '../crypto/secure_channel.dart';
import '../protocol/frames.dart';
import 'hashing.dart';
import 'models.dart';

/// Where and how received files are stored.
class ReceiveConfig {
  const ReceiveConfig({
    required this.saveRoot,
    this.subfolderFor,
    this.onFileSaved,
  });

  /// Folder that received files go into.
  final String saveRoot;

  /// Subfolder for a top-level file, for example "Photos". Files inside a
  /// sent folder keep that folder's structure instead.
  final String? Function(OfferedFile file)? subfolderFor;

  /// Called after a file is verified and moved into place.
  final void Function(String path, OfferedFile file)? onFileSaved;
}

class IncomingRequest {
  IncomingRequest({
    required this.peer,
    required this.offer,
    required this.verificationCode,
  });

  final RemotePeer peer;
  final TransferOffer offer;
  final String verificationCode;

  final Completer<void> _cancelled = Completer<void>();

  /// Completes if the sender gives up before the user answers.
  Future<void> get cancelled => _cancelled.future;
  bool get isCancelled => _cancelled.isCompleted;

  void _cancel() {
    if (!_cancelled.isCompleted) _cancelled.complete();
  }
}

class IncomingDecision {
  const IncomingDecision({
    required this.accept,
    this.trustSender = false,
    this.reason,
  });
  final bool accept;
  final bool trustSender;

  /// Sent back when declining, for example 'no-space'.
  final String? reason;

  static const decline = IncomingDecision(accept: false);
}

typedef IncomingDecider = Future<IncomingDecision> Function(IncomingRequest req);

class ReceiveSession {
  ReceiveSession({
    required RemotePeer peer,
    required TransferOffer offer,
    required this.config,
    this.reconnectWindow = const Duration(seconds: 60),
  }) : job = TransferJob(
         id: offer.transferId,
         direction: TransferDirection.receive,
         offer: offer,
         peer: peer,
       ) {
    job.onPause = _pauseLocal;
    job.onResume = _resumeLocal;
    job.onCancel = _cancelLocal;
    job.onRetry = _retryNow;
  }

  final TransferJob job;
  final ReceiveConfig config;
  final Duration reconnectWindow;

  SecureChannel? _ch;
  Timer? _reconnectTimer;
  Timer? _ticker;
  final Map<int, String> _saved = {};
  final Map<int, int> _failures = {};

  RandomAccessFile? _raf;
  int? _rafIndex;
  Sha256Stream? _hasher;
  int _written = 0;

  /// Bytes written since the last ACK. Senders do not wait for ACKs (they
  /// only show the receiver is alive), so one per few MiB is plenty and each
  /// chunk no longer waits for an encrypted reply to go out.
  int _unacked = 0;
  static const _ackEvery = 8 * 1024 * 1024;

  /// state.json is written at most once a second while files land, not after
  /// every file: with hundreds of photos that rewrite was most of the time.
  Timer? _stateTimer;

  /// Folders already created for this transfer.
  final Set<String> _madeDirs = {};

  Directory get _partialRoot =>
      Directory('${config.saveRoot}${Platform.pathSeparator}.partial');
  Directory get _partialDir => Directory(
    '${_partialRoot.path}${Platform.pathSeparator}${job.offer.transferId}',
  );
  File _partFile(int i) =>
      File('${_partialDir.path}${Platform.pathSeparator}$i.part');
  File get _stateFile =>
      File('${_partialDir.path}${Platform.pathSeparator}state.json');

  /// Takes over [ch] (a new connection or a reconnection), answers the OFFER
  /// with resume offsets and receives until done.
  Future<void> attach(SecureChannel ch, {Future<Message?>? pending}) async {
    _reconnectTimer?.cancel();
    final old = _ch;
    _ch = ch;
    if (old != null && !identical(old, ch)) unawaited(old.close());
    job.peer = ch.peer;
    job.verificationCode = ch.verificationCode;
    _ticker ??= Timer.periodic(const Duration(milliseconds: 500), (_) {
      job.sampleSpeed();
      job.notify();
    });
    try {
      await _closeRaf();
      final answer = await _prepare();
      await ch.sendJson(MsgType.answer, answer);
      job.lostAt = null;
      if (job.status != TransferStatus.paused) {
        job.status = TransferStatus.transferring;
      }
      job.resetSpeed();
      job.notify();
      await _loop(ch, pending);
    } catch (e) {
      if (job.status.isFinished || !identical(_ch, ch)) return;
      await _closeRaf();
      await _flushState();
      await ch.close();
      _onLost();
    }
  }

  Future<Map<String, dynamic>> _prepare() async {
    await _partialDir.create(recursive: true);
    final nomedia = File('${_partialRoot.path}${Platform.pathSeparator}.nomedia');
    if (!await nomedia.exists()) await nomedia.create();
    if (await _stateFile.exists()) {
      try {
        final j = jsonDecode(await _stateFile.readAsString()) as Map;
        final saved = (j['saved'] as Map?) ?? {};
        saved.forEach((k, v) {
          final path = v as String;
          if (File(path).existsSync()) _saved[int.parse(k as String)] = path;
        });
      } catch (_) {}
    }
    final offsets = <int>[];
    final done = <int>[];
    for (var i = 0; i < job.files.length; i++) {
      final fp = job.files[i];
      if (_saved.containsKey(i)) {
        fp.state = FileState.done;
        fp.transferred = fp.file.size;
        fp.path = _saved[i];
        offsets.add(fp.file.size);
        done.add(i);
        continue;
      }
      final part = _partFile(i);
      var len = await part.exists() ? await part.length() : 0;
      if (len > fp.file.size) {
        await part.delete();
        len = 0;
      }
      fp.transferred = len;
      if (fp.state != FileState.failed) fp.state = FileState.waiting;
      offsets.add(len);
    }
    await _writeState();
    return {'accept': true, 'offsets': offsets, 'done': done};
  }

  Future<void> _writeState() async {
    await _stateFile.writeAsString(
      jsonEncode({
        'peer': job.peer?.id,
        'saved': {for (final e in _saved.entries) '${e.key}': e.value},
      }),
    );
  }

  /// Writes state.json within a second (see [_stateTimer]).
  void _scheduleState() {
    _stateTimer ??= Timer(const Duration(seconds: 1), () {
      _stateTimer = null;
      _writeState().catchError((_) {});
    });
  }

  /// Writes a pending state.json now (the connection dropped).
  Future<void> _flushState() async {
    final t = _stateTimer;
    if (t == null) return;
    t.cancel();
    _stateTimer = null;
    try {
      await _writeState();
    } catch (_) {}
  }

  Future<void> _loop(SecureChannel ch, Future<Message?>? pending) async {
    var m = await (pending ?? ch.receive());
    while (true) {
      if (m == null) {
        throw const SocketException('The other phone closed the connection');
      }
      // While this chunk is written to disk, the next frame is already being
      // read and decrypted. Only after a chunk: more data is coming then.
      Future<Message?>? ahead;
      if (m.type == MsgType.chunk) {
        ahead = ch.receive()..ignore(); // awaited below; errors surface there
      }
      switch (m.type) {
        case MsgType.chunk:
          await _onChunk(ch, m.payload);
        case MsgType.fileEnd:
          await _onFileEnd(ch, m.payload);
        case MsgType.pause:
          job.status = TransferStatus.paused;
          job.pausedByPeer = true;
          job.notify();
        case MsgType.resume:
          job.status = TransferStatus.transferring;
          job.pausedByPeer = false;
          job.resetSpeed();
          job.notify();
        case MsgType.cancel:
          await _closeRaf();
          job.finish(TransferStatus.cancelled, error: 'The sender cancelled');
          await _cleanup();
          await ch.close();
          _ticker?.cancel();
          return;
        case MsgType.done:
          await _closeRaf();
          await _cleanup();
          await ch.send(MsgType.done);
          if (job.failedCount > 0) {
            job.finish(
              TransferStatus.failed,
              error: '${job.failedCount} file(s) could not be verified',
            );
          } else {
            job.finish(TransferStatus.completed);
          }
          _ticker?.cancel();
          await Future<void>.delayed(const Duration(milliseconds: 200));
          await ch.close();
          return;
        default:
          break;
      }
      m = await (ahead ?? ch.receive());
    }
  }

  Future<void> _openFor(int index, int offset) async {
    final part = _partFile(index);
    final hasher = Sha256Stream();
    final RandomAccessFile raf;
    if (offset == 0) {
      // A fresh file (the usual case): one call instead of four.
      raf = await part.open(mode: FileMode.write);
    } else {
      raf = await part.open(mode: FileMode.append);
      final len = await raf.length();
      if (offset > len) {
        await raf.close();
        throw ProtocolException('Chunk starts after the data we have');
      }
      if (offset < len) await raf.truncate(offset);
      await raf.setPosition(offset);
      await hasher.addFilePrefix(part, offset);
    }
    _raf = raf;
    _rafIndex = index;
    _hasher = hasher;
    _written = offset;
  }

  Future<void> _closeRaf() async {
    final raf = _raf;
    _raf = null;
    _rafIndex = null;
    // Frees the worker's state for a file left half-way (no-op if closed).
    _hasher?.close().ignore();
    _hasher = null;
    if (raf != null) {
      try {
        await raf.close();
      } catch (_) {}
    }
  }

  Future<void> _onChunk(SecureChannel ch, Uint8List p) async {
    if (p.length < 12) throw ProtocolException('Short chunk');
    final index = Be.readU32(p, 0);
    final offset = Be.readU64(p, 4);
    if (index >= job.files.length) throw ProtocolException('Bad file index');
    final fp = job.files[index];
    final data = Uint8List.sublistView(p, 12);
    if (_rafIndex != index) {
      await _closeRaf();
      await _openFor(index, offset);
    } else if (offset != _written) {
      if (offset < _written) {
        await _closeRaf();
        await _openFor(index, offset);
      } else {
        throw ProtocolException('Chunks arrived out of order');
      }
    }
    if (_written + data.length > fp.file.size) {
      throw ProtocolException('More data than the sender announced');
    }
    await _raf!.writeFrom(data);
    await _hasher!.add(data);
    _written += data.length;
    fp.transferred = _written;
    fp.state = FileState.transferring;
    _unacked += data.length;
    if (_unacked >= _ackEvery) {
      _unacked = 0;
      final ack = Uint8List(12);
      final bd = ByteData.sublistView(ack);
      bd.setUint32(0, index);
      bd.setUint64(4, _written);
      // Not awaited: the writer keeps frames in order, and a failed write
      // shows up as a closed connection on the next read.
      ch.send(MsgType.ack, ack).ignore();
    }
  }

  Future<void> _onFileEnd(SecureChannel ch, Uint8List p) async {
    if (p.length < 4 + 32) throw ProtocolException('Short FILE_END');
    final index = Be.readU32(p, 0);
    if (index >= job.files.length) throw ProtocolException('Bad file index');
    final fp = job.files[index];
    final expected = p.sublist(4, 36);
    if (_rafIndex != index) {
      // Nothing arrived on this connection: an empty file, or one that was
      // already complete on disk before a reconnect.
      await _closeRaf();
      final part = _partFile(index);
      final len = await part.exists() ? await part.length() : 0;
      await _openFor(index, len);
    }
    var ok = _written == fp.file.size;
    final digest = await _hasher!.close();
    ok = ok && bytesEqual(digest, expected);
    await _closeRaf();
    final part = _partFile(index);
    if (ok) {
      fp.state = FileState.verifying;
      try {
        final dest = await _moveIntoPlace(part, fp.file);
        fp.path = dest;
        fp.state = FileState.done;
        fp.transferred = fp.file.size;
        _saved[index] = dest;
        _scheduleState();
        config.onFileSaved?.call(dest, fp.file);
      } catch (e) {
        ok = false;
        fp.state = FileState.failed;
      }
    } else {
      try {
        await part.delete();
      } catch (_) {}
      final failures = (_failures[index] ?? 0) + 1;
      _failures[index] = failures;
      fp.transferred = 0;
      fp.state = failures >= 2 ? FileState.failed : FileState.waiting;
    }
    job.notify();
    await ch.send(MsgType.fileResult, [...Be.u32(index), ok ? 1 : 0]);
  }

  Future<String> _moveIntoPlace(File part, OfferedFile file) async {
    final rel = safeRelativePath(file.path) ?? 'file';
    final segments = rel.split('/');
    final name = segments.removeLast();
    final sep = Platform.pathSeparator;
    String dir;
    if (segments.isNotEmpty) {
      dir = '${config.saveRoot}$sep${segments.join(sep)}';
    } else {
      final sub = config.subfolderFor?.call(file);
      dir = sub == null || sub.isEmpty
          ? config.saveRoot
          : '${config.saveRoot}$sep$sub';
    }
    if (_madeDirs.add(dir)) await Directory(dir).create(recursive: true);
    final dest = uniquePath(dir, name);
    try {
      await part.rename(dest);
    } on FileSystemException {
      await part.copy(dest);
      await part.delete();
    }
    if (file.modifiedMs > 0) {
      try {
        await File(dest).setLastModified(
          DateTime.fromMillisecondsSinceEpoch(file.modifiedMs),
        );
      } catch (_) {}
    }
    return dest;
  }

  Future<void> _cleanup() async {
    _stateTimer?.cancel();
    _stateTimer = null;
    try {
      if (await _partialDir.exists()) await _partialDir.delete(recursive: true);
    } catch (_) {}
  }

  void _onLost() {
    if (job.status.isFinished) return;
    job.status = TransferStatus.reconnecting;
    job.lostAt ??= DateTime.now();
    job.notify();
    _reconnectTimer?.cancel();
    final left = reconnectWindow - DateTime.now().difference(job.lostAt!);
    _reconnectTimer = Timer(left.isNegative ? Duration.zero : left, () {
      if (job.status == TransferStatus.reconnecting) {
        _ticker?.cancel();
        job.finish(TransferStatus.failed, error: 'Connection lost');
      }
    });
  }

  void _pauseLocal() {
    if (job.status != TransferStatus.transferring) return;
    job.status = TransferStatus.paused;
    job.pausedByPeer = false;
    job.notify();
    _ch?.send(MsgType.pause).catchError((_) {});
  }

  void _resumeLocal() {
    if (job.status != TransferStatus.paused) return;
    job.status = TransferStatus.transferring;
    job.pausedByPeer = false;
    job.resetSpeed();
    job.notify();
    _ch?.send(MsgType.resume).catchError((_) {});
  }

  void _cancelLocal() {
    if (job.status.isFinished) return;
    job.finish(TransferStatus.cancelled, error: 'You cancelled');
    _reconnectTimer?.cancel();
    _ticker?.cancel();
    final ch = _ch;
    () async {
      await _closeRaf();
      if (ch != null && !ch.isClosed) {
        try {
          await ch
              .sendJson(MsgType.cancel, {'reason': 'cancelled'})
              .timeout(const Duration(seconds: 2));
        } catch (_) {}
        await ch.close();
      }
      await _cleanup();
    }();
  }

  /// The sender drives reconnection; on this side "retry" just restarts the
  /// waiting window.
  void _retryNow() {
    if (job.status == TransferStatus.reconnecting) {
      job.lostAt = DateTime.now();
      _onLost();
    }
  }
}

/// Listens for incoming connections and turns them into [ReceiveSession]s.
class ReceiveServer {
  ReceiveServer({
    required this.identity,
    required this.info,
    required this.currentCode,
    required this.allowNewFrom,
    required this.decide,
    required this.config,
    required this.onJob,
    this.preferredPort = 47820,
  });

  final DeviceIdentity identity;
  final PeerInfo Function() info;

  /// The six-character code currently on screen, if any.
  final String? Function() currentCode;

  /// Whether a new (non-resume) transfer from [peer] may even be offered to
  /// the user: true while the Receive screen is open, or for trusted friends.
  final bool Function(RemotePeer peer) allowNewFrom;

  final IncomingDecider decide;
  final ReceiveConfig Function() config;
  final void Function(TransferJob job) onJob;
  final int preferredPort;

  ServerSocket? _server;
  final Map<String, ReceiveSession> _sessions = {};

  int? get port => _server?.port;
  bool get isRunning => _server != null;

  Future<void> start() async {
    if (_server != null) return;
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

  Future<void> stop() async {
    final s = _server;
    _server = null;
    await s?.close();
  }

  Future<void> _handle(Socket socket) async {
    socket.setOption(SocketOption.tcpNoDelay, true);
    SecureChannel ch;
    try {
      ch = await SecureChannel.respond(
        socket,
        identity: identity,
        info: info().withRole('receive'),
        pairingCode: currentCode(),
      );
    } catch (_) {
      return;
    }
    try {
      final m = await ch.receive(timeout: const Duration(seconds: 30));
      if (m == null || m.type != MsgType.offer) {
        await ch.close();
        return;
      }
      final offer = TransferOffer.fromJson(m.json);

      final existing = _sessions[offer.transferId];
      if (existing != null &&
          existing.job.peer?.id == ch.peer.id &&
          !existing.job.status.isFinished) {
        unawaited(existing.attach(ch));
        return;
      }

      if (!allowNewFrom(ch.peer)) {
        await ch.sendJson(MsgType.answer, {
          'accept': false,
          'reason': 'not-visible',
        });
        await ch.close();
        return;
      }

      final req = IncomingRequest(
        peer: ch.peer,
        offer: offer,
        verificationCode: ch.verificationCode,
      );
      // Watch the connection while the user decides, so the prompt can close
      // if the sender gives up.
      final watch = ch.receive();
      watch.then(
        (msg) {
          if (msg == null || msg.type == MsgType.cancel) req._cancel();
        },
        onError: (_) => req._cancel(),
      );
      final decision = await Future.any([
        decide(req),
        req.cancelled.then((_) => IncomingDecision.decline),
      ]);
      if (req.isCancelled) {
        await ch.close();
        return;
      }
      if (!decision.accept) {
        await ch.sendJson(MsgType.answer, {
          'accept': false,
          'reason': decision.reason ?? 'declined',
        });
        await ch.close();
        return;
      }
      final session = ReceiveSession(
        peer: ch.peer,
        offer: offer,
        config: config(),
      );
      _sessions[offer.transferId] = session;
      onJob(session.job);
      unawaited(session.attach(ch, pending: watch));
    } catch (_) {
      await ch.close();
    }
  }

  /// Removes `.partial` folders older than [maxAge] under [saveRoot].
  static Future<void> cleanStalePartials(
    String saveRoot, {
    Duration maxAge = const Duration(days: 7),
  }) async {
    final dir = Directory('$saveRoot${Platform.pathSeparator}.partial');
    if (!await dir.exists()) return;
    await for (final e in dir.list()) {
      if (e is! Directory) continue;
      try {
        final stat = await e.stat();
        if (DateTime.now().difference(stat.modified) > maxAge) {
          await e.delete(recursive: true);
        }
      } catch (_) {}
    }
  }
}
