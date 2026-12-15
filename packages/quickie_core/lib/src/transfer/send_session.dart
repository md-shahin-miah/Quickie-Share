/// The sending side of a transfer.
///
/// Flow: connect, handshake, OFFER, wait for the receiver's ANSWER (which
/// carries per-file resume offsets), stream 1 MiB chunks, send each file's
/// SHA-256 at its end, retry a file once if the receiver's hash disagrees,
/// then DONE.
///
/// If the connection drops after the receiver accepted, the session keeps
/// trying to reconnect for [reconnectWindow] and continues from the offsets
/// the receiver reports, so nothing already received is sent again.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../crypto/identity.dart';
import '../crypto/secure_channel.dart';
import '../protocol/frames.dart';
import 'hashing.dart';
import 'models.dart';

class Endpoint {
  const Endpoint(this.host, this.port);
  final String host;
  final int port;
  @override
  String toString() => '$host:$port';
}

class _Stop implements Exception {}

class _Lost implements Exception {}

class SendSession {
  SendSession({
    required this.identity,
    required this.myInfo,
    required this.sources,
    String? text,
    this.endpoints = const [],
    this.refreshEndpoints,
    this.expectedPeerId,
    this.pairingCode,
    PeerInfo? peerInfo,
    SecureChannel? channel,
    Future<Message?>? pendingReceive,
    String? transferId,
    this.reconnectWindow = const Duration(seconds: 60),
  }) : _givenChannel = channel,
       _pendingReceive = pendingReceive { // ignore: prefer_initializing_formals
    final id = transferId ?? newTransferId();
    job = TransferJob(
      id: id,
      direction: TransferDirection.send,
      offer: TransferOffer(
        transferId: id,
        files: [
          for (final s in sources)
            OfferedFile(
              path: s.relativePath,
              size: s.size,
              modifiedMs: s.modifiedMs,
            ),
        ],
        text: text,
      ),
      peerInfo: peerInfo,
    );
    for (var i = 0; i < sources.length; i++) {
      job.files[i].path = sources[i].localPath;
    }
  }

  final DeviceIdentity identity;
  final PeerInfo myInfo;
  final List<FileSource> sources;
  List<Endpoint> endpoints;
  final Future<List<Endpoint>> Function()? refreshEndpoints;
  String? expectedPeerId;
  String? pairingCode;
  final Duration reconnectWindow;
  late final TransferJob job;

  SecureChannel? _givenChannel;
  Future<Message?>? _pendingReceive;
  SecureChannel? _channel;
  bool _accepted = false;
  bool _paused = false;
  Completer<void>? _gateC;
  Completer<void> _lost = Completer<void>();
  Completer<void> _retrySignal = Completer<void>();
  final Map<int, Completer<bool>> _results = {};
  final Map<int, int> _attempts = {};
  Completer<void>? _doneAck;
  Timer? _ticker;
  bool _running = false;

  /// Frames handed to the channel but not yet written. Up to [_window] are
  /// in flight, so reading and hashing the next chunk overlaps encrypting
  /// and writing this one instead of waiting for it.
  final ListQueue<Future<void>> _inflight = ListQueue();
  static const _window = 4;

  Future<void> _push(Future<void> write) async {
    write.ignore(); // awaited below or in _drain; errors surface there
    _inflight.add(write);
    while (_inflight.length > _window) {
      await _inflight.removeFirst();
    }
  }

  /// Waits until every queued frame is written.
  Future<void> _drain() async {
    while (_inflight.isNotEmpty) {
      await _inflight.removeFirst();
    }
  }

  /// Runs until the transfer completes, fails, is declined or cancelled.
  Future<void> run() async {
    job.onPause = _pauseLocal;
    job.onResume = _resumeLocal;
    job.onCancel = _cancelLocal;
    job.onRetry = _retryNow;
    _ticker ??= Timer.periodic(const Duration(milliseconds: 500), (_) {
      job.sampleSpeed();
      job.notify();
    });
    _running = true;
    try {
      await _loop();
    } finally {
      _running = false;
      if (job.status.isFinished) {
        _ticker?.cancel();
        _ticker = null;
      }
      job.notify();
    }
  }

  Future<void> _loop() async {
    while (!job.status.isFinished) {
      try {
        final ch = await _obtainChannel();
        await _runOnChannel(ch);
        return;
      } on _Stop {
        return;
      } catch (e) {
        if (job.status.isFinished) return;
        if (!_accepted) {
          job.finish(TransferStatus.failed, error: describeError(e));
          return;
        }
        if (_givenChannel == null && endpoints.isEmpty) {
          job.finish(TransferStatus.failed, error: 'Connection lost');
          return;
        }
        job.lostAt ??= DateTime.now();
        job.status = TransferStatus.reconnecting;
        job.notify();
        if (DateTime.now().difference(job.lostAt!) > reconnectWindow) {
          job.finish(TransferStatus.failed, error: 'Connection lost');
          return;
        }
        if (_retrySignal.isCompleted) _retrySignal = Completer<void>();
        await Future.any([
          Future<void>.delayed(const Duration(seconds: 2)),
          _retrySignal.future,
        ]);
        if (refreshEndpoints != null) {
          try {
            final fresh = await refreshEndpoints!();
            if (fresh.isNotEmpty) endpoints = fresh;
          } catch (_) {}
        }
      }
    }
  }

  Future<SecureChannel> _obtainChannel() async {
    final given = _givenChannel;
    if (given != null) {
      _givenChannel = null;
      return given;
    }
    Object? last;
    for (final ep in endpoints) {
      if (job.status.isFinished) throw _Stop();
      try {
        final socket = await Socket.connect(
          ep.host,
          ep.port,
          timeout: const Duration(seconds: 4),
        );
        socket.setOption(SocketOption.tcpNoDelay, true);
        return await SecureChannel.initiate(
          socket,
          identity: identity,
          info: myInfo.withRole('send'),
          expectedPeerId: expectedPeerId,
          pairingCode: pairingCode,
        );
      } on HandshakeException {
        rethrow;
      } catch (e) {
        last = e;
      }
    }
    throw last ?? const SocketException('No address to connect to');
  }

  Future<void> _runOnChannel(SecureChannel ch) async {
    _channel = ch;
    _lost = Completer<void>();
    _results.clear();
    _inflight.clear(); // writes on a dead channel; their errors are ignored
    job.peer = ch.peer;
    job.verificationCode = ch.verificationCode;
    job.notify();
    try {
      await ch.sendJson(MsgType.offer, job.offer.toJson());
      if (!_accepted) {
        job.status = TransferStatus.waitingForAccept;
        job.notify();
      }
      final pending = _pendingReceive;
      _pendingReceive = null;
      final answer =
          await (pending ??
              ch.receive(
                timeout: _accepted
                    ? const Duration(seconds: 20)
                    : const Duration(minutes: 3),
              ));
      if (answer == null) {
        throw const SocketException('The other phone closed the connection');
      }
      if (answer.type == MsgType.cancel) {
        job.finish(TransferStatus.cancelled, error: 'The other phone cancelled');
        throw _Stop();
      }
      if (answer.type != MsgType.answer) {
        throw ProtocolException('Expected ANSWER');
      }
      final a = answer.json;
      if (a['accept'] != true) {
        job.finish(
          TransferStatus.declined,
          error: a['reason'] == 'not-visible'
              ? 'The other phone is not visible. Ask them to tap Receive.'
              : a['reason'] == 'no-space'
              ? 'The other phone does not have enough space'
              : 'The other phone declined',
        );
        throw _Stop();
      }
      _accepted = true;
      // From now on the identity is pinned; the code is no longer needed.
      expectedPeerId = ch.peer.id;
      pairingCode = null;

      final offsets = (a['offsets'] as List? ?? const []).cast<int>();
      final done = Set<int>.from((a['done'] as List? ?? const []).cast<int>());
      for (var i = 0; i < job.files.length; i++) {
        final fp = job.files[i];
        if (done.contains(i)) {
          fp.state = FileState.done;
          fp.transferred = fp.file.size;
        } else if (fp.state != FileState.failed) {
          fp.state = FileState.waiting;
          fp.transferred = i < offsets.length
              ? offsets[i].clamp(0, fp.file.size)
              : 0;
        }
      }
      job.lostAt = null;
      job.status = _paused ? TransferStatus.paused : TransferStatus.transferring;
      job.resetSpeed();
      job.notify();

      _doneAck = Completer<void>();
      await Future.wait([_sendAll(ch), _readLoop(ch)], eagerError: true);
      if (job.failedCount > 0) {
        job.finish(
          TransferStatus.failed,
          error: '${job.failedCount} file(s) could not be verified',
        );
      } else {
        job.finish(TransferStatus.completed);
      }
      await ch.close();
    } catch (e) {
      if (!_lost.isCompleted) _lost.complete();
      _openGate();
      await ch.close();
      rethrow;
    }
  }

  Future<void> _sendAll(SecureChannel ch) async {
    for (var i = 0; i < job.files.length; i++) {
      final fp = job.files[i];
      if (fp.state == FileState.done || fp.state == FileState.failed) continue;
      await _sendFile(ch, i, fp.transferred);
    }
    await _drain();
    // Wait for every verification; re-send a file once if it failed.
    while (true) {
      final pending = Map<int, Completer<bool>>.from(_results);
      if (pending.isEmpty) break;
      for (final entry in pending.entries) {
        final ok = await Future.any([
          entry.value.future,
          _lost.future.then<bool>((_) => throw _Lost()),
        ]);
        _results.remove(entry.key);
        final fp = job.files[entry.key];
        if (ok) {
          fp.state = FileState.done;
          fp.transferred = fp.file.size;
        } else {
          final attempts = (_attempts[entry.key] ?? 0) + 1;
          _attempts[entry.key] = attempts;
          if (attempts >= 2) {
            fp.state = FileState.failed;
          } else {
            fp.transferred = 0;
            await _sendFile(ch, entry.key, 0);
            await _drain();
          }
        }
        job.notify();
      }
    }
    _checkLive();
    await ch.send(MsgType.done);
    await Future.any([
      _doneAck!.future.timeout(const Duration(seconds: 20)),
      _lost.future.then((_) => throw _Lost()),
    ]);
  }

  Future<void> _sendFile(SecureChannel ch, int index, int offset) async {
    final fp = job.files[index];
    final src = sources[index];
    fp.state = FileState.transferring;
    final hasher = Sha256Stream();
    // A file that was deleted, or got shorter, after it was offered is a
    // problem with that file, not with the connection. Throwing here would
    // reconnect, resume at the same spot and fail again forever. Instead the
    // file is ended early: the receiver sees the size is wrong and reports
    // it, and the usual retry-once-then-mark-failed path finishes the job.
    final RandomAccessFile raf;
    try {
      raf = await src.open();
    } catch (_) {
      await _endFile(ch, index, hasher);
      return;
    }
    try {
      final buf = Uint8List(kChunkSize);
      // Re-hash what the receiver already has so the final digest covers the
      // whole file.
      var pos = 0;
      while (pos < offset) {
        final n = await _read(raf, buf, min(kChunkSize, offset - pos));
        if (n <= 0) break;
        await hasher.add(Uint8List.sublistView(buf, 0, n));
        pos += n;
      }
      // Shorter than what the receiver already has: send nothing more.
      var short = pos < offset;
      if (!short) {
        try {
          await raf.setPosition(offset);
        } catch (_) {
          short = true;
        }
      }
      while (!short && pos < src.size) {
        await _gate();
        _checkLive();
        final n = await _read(raf, buf, min(kChunkSize, src.size - pos));
        if (n <= 0) break; // Shorter than offered: end it here.
        final data = Uint8List.sublistView(buf, 0, n);
        await hasher.add(data);
        final payload = Uint8List(12 + n);
        final bd = ByteData.sublistView(payload);
        bd.setUint32(0, index);
        bd.setUint64(4, pos);
        payload.setRange(12, 12 + n, data);
        await _push(ch.send(MsgType.chunk, payload));
        pos += n;
        fp.transferred = pos;
      }
      await _endFile(ch, index, hasher);
    } finally {
      // Frees the worker's state if the file stopped half-way.
      hasher.close().ignore();
      try {
        await raf.close();
      } catch (_) {}
    }
  }

  /// Reads from the file; a read error counts as the end of the file.
  Future<int> _read(RandomAccessFile raf, Uint8List buf, int len) async {
    try {
      return await raf.readInto(buf, 0, len);
    } catch (_) {
      return -1;
    }
  }

  Future<void> _endFile(SecureChannel ch, int index, Sha256Stream hasher) async {
    final digest = await hasher.close();
    job.files[index].state = FileState.verifying;
    _results[index] = Completer<bool>();
    final end = Uint8List(4 + digest.length);
    ByteData.sublistView(end).setUint32(0, index);
    end.setRange(4, end.length, digest);
    await _push(ch.send(MsgType.fileEnd, end));
  }

  Future<void> _readLoop(SecureChannel ch) async {
    while (true) {
      final m = await ch.receive();
      if (m == null) {
        throw const SocketException('The other phone closed the connection');
      }
      switch (m.type) {
        case MsgType.ack:
          break;
        case MsgType.fileResult:
          final idx = Be.readU32(m.payload, 0);
          final ok = m.payload.length > 4 && m.payload[4] == 1;
          final c = _results[idx];
          if (c != null && !c.isCompleted) c.complete(ok);
        case MsgType.pause:
          _paused = true;
          job.pausedByPeer = true;
          job.status = TransferStatus.paused;
          job.notify();
        case MsgType.resume:
          _paused = false;
          job.pausedByPeer = false;
          job.status = TransferStatus.transferring;
          job.resetSpeed();
          _openGate();
          job.notify();
        case MsgType.cancel:
          job.finish(TransferStatus.cancelled, error: 'The other phone cancelled');
          throw _Stop();
        case MsgType.done:
          _doneAck?.complete();
          return;
        default:
          break;
      }
    }
  }

  void _checkLive() {
    if (job.status.isFinished) throw _Stop();
    if (_lost.isCompleted) throw _Lost();
  }

  Future<void> _gate() async {
    while (_paused) {
      _gateC ??= Completer<void>();
      await Future.any([_gateC!.future, _lost.future]);
      _checkLive();
    }
  }

  void _openGate() {
    final c = _gateC;
    _gateC = null;
    if (c != null && !c.isCompleted) c.complete();
  }

  void _pauseLocal() {
    if (job.status != TransferStatus.transferring) return;
    _paused = true;
    job.pausedByPeer = false;
    job.status = TransferStatus.paused;
    job.notify();
    _channel?.send(MsgType.pause).catchError((_) {});
  }

  void _resumeLocal() {
    if (job.status != TransferStatus.paused) return;
    _paused = false;
    job.pausedByPeer = false;
    job.status = TransferStatus.transferring;
    job.resetSpeed();
    _openGate();
    job.notify();
    _channel?.send(MsgType.resume).catchError((_) {});
  }

  void _cancelLocal() {
    if (job.status.isFinished) return;
    job.finish(TransferStatus.cancelled, error: 'You cancelled');
    final ch = _channel;
    if (ch != null && !ch.isClosed) {
      ch
          .sendJson(MsgType.cancel, {'reason': 'cancelled'})
          .timeout(const Duration(seconds: 2))
          .catchError((_) {})
          .whenComplete(ch.close);
    }
    if (!_lost.isCompleted) _lost.complete();
    _openGate();
    if (!_retrySignal.isCompleted) _retrySignal.complete();
    _ticker?.cancel();
  }

  void _retryNow() {
    if (job.status == TransferStatus.reconnecting) {
      if (!_retrySignal.isCompleted) _retrySignal.complete();
      return;
    }
    if (job.status == TransferStatus.failed && _accepted && !_running) {
      job.status = TransferStatus.reconnecting;
      job.finishedAt = null;
      job.error = null;
      job.lostAt = DateTime.now();
      for (final f in job.files) {
        if (f.state == FileState.failed) {
          f.state = FileState.waiting;
          _attempts.remove(job.files.indexOf(f));
        }
      }
      job.notify();
      unawaited(run());
    }
  }
}

/// Turns an exception into one short sentence for the screen.
String describeError(Object e) {
  if (e is HandshakeException) return e.message;
  if (e is SocketException) {
    final msg = e.osError?.message ?? e.message;
    if (msg.toLowerCase().contains('refused')) {
      return 'The other phone is not receiving right now';
    }
    if (msg.toLowerCase().contains('unreachable') ||
        msg.toLowerCase().contains('timed out')) {
      return 'Could not reach the other phone';
    }
    return 'Connection problem: $msg';
  }
  if (e is FrameTimeoutException || e is TimeoutException) {
    return 'The other phone did not answer in time';
  }
  if (e is FileSystemException) return 'Could not read ${e.path ?? 'a file'}';
  if (e is ProtocolException) return 'Something went wrong: ${e.message}';
  return e.toString();
}
