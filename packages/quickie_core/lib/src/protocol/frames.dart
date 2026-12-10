/// Length-prefixed framing for the Quickie wire protocol.
///
/// Every frame on the wire is `[u32 big-endian length][body]`. Before the
/// handshake finishes the body is plaintext; afterwards it is an AEAD box
/// produced by `SecureChannel`.
///
/// This file is part of the transfer core: pure Dart, no Flutter imports.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Protocol version, sent in the first byte of every HELLO.
const int kProtocolVersion = 1;

/// Largest frame either side will accept. A 1 MiB chunk plus headers and the
/// AEAD tag fits comfortably.
const int kMaxFrameSize = 2 * 1024 * 1024;

/// Payload size of one data chunk.
const int kChunkSize = 1024 * 1024;

/// Message types carried inside frames.
abstract final class MsgType {
  static const int hello = 0x01;
  static const int finished = 0x02;
  static const int offer = 0x10;
  static const int answer = 0x11;
  static const int chunk = 0x20;
  static const int fileEnd = 0x21;
  static const int fileResult = 0x22;
  static const int ack = 0x23;
  static const int pause = 0x30;
  static const int resume = 0x31;
  static const int cancel = 0x40;
  static const int done = 0x41;
}

class ProtocolException implements Exception {
  ProtocolException(this.message);
  final String message;
  @override
  String toString() => 'ProtocolException: $message';
}

/// Raised when a read waits longer than its timeout.
class FrameTimeoutException implements Exception {
  @override
  String toString() => 'FrameTimeoutException';
}

/// Splits a byte stream into frames, with backpressure: the underlying
/// subscription is paused while unread frames pile up.
class FrameReader {
  FrameReader(Stream<Uint8List> source) {
    _sub = source.listen(
      _onData,
      onError: _onError,
      onDone: _onDone,
      cancelOnError: true,
    );
  }

  late final StreamSubscription<Uint8List> _sub;
  final ListQueue<Uint8List> _chunks = ListQueue();
  int _headOffset = 0;
  int _available = 0;
  final ListQueue<Uint8List> _frames = ListQueue();
  Completer<Uint8List?>? _waiter;
  Timer? _waiterTimer;
  Object? _error;
  bool _closed = false;
  bool _paused = false;

  void _onData(Uint8List data) {
    if (data.isEmpty) return;
    _chunks.add(data);
    _available += data.length;
    _extract();
  }

  void _extract() {
    while (_available >= 4) {
      final len = _peekU32();
      if (len > kMaxFrameSize) {
        _fail(ProtocolException('Frame of $len bytes is too large'));
        return;
      }
      if (_available < 4 + len) break;
      _take(4);
      _deliver(_take(len));
    }
    if (_frames.length >= 4 && !_paused) {
      _paused = true;
      _sub.pause();
    }
  }

  int _peekU32() {
    var value = 0;
    var need = 4;
    var offset = _headOffset;
    for (final chunk in _chunks) {
      while (offset < chunk.length && need > 0) {
        value = (value << 8) | chunk[offset];
        offset++;
        need--;
      }
      if (need == 0) break;
      offset = 0;
    }
    return value;
  }

  Uint8List _take(int n) {
    final out = Uint8List(n);
    var written = 0;
    while (written < n) {
      final chunk = _chunks.first;
      final m = math.min(chunk.length - _headOffset, n - written);
      out.setRange(written, written + m, chunk, _headOffset);
      written += m;
      _headOffset += m;
      if (_headOffset == chunk.length) {
        _chunks.removeFirst();
        _headOffset = 0;
      }
    }
    _available -= n;
    return out;
  }

  void _deliver(Uint8List frame) {
    final waiter = _waiter;
    if (waiter != null) {
      _clearWaiter();
      waiter.complete(frame);
    } else {
      _frames.add(frame);
    }
  }

  void _clearWaiter() {
    _waiter = null;
    _waiterTimer?.cancel();
    _waiterTimer = null;
  }

  /// The next frame, or null when the peer closed the connection cleanly.
  Future<Uint8List?> next({Duration? timeout}) {
    if (_frames.isNotEmpty) {
      final frame = _frames.removeFirst();
      if (_paused && _frames.length < 2) {
        _paused = false;
        _sub.resume();
      }
      return Future.value(frame);
    }
    if (_error != null) return Future.error(_error!);
    if (_closed) return Future.value(null);
    if (_paused) {
      _paused = false;
      _sub.resume();
    }
    if (_waiter != null) {
      throw StateError('FrameReader.next() called while a read is pending');
    }
    final completer = Completer<Uint8List?>();
    _waiter = completer;
    if (timeout != null) {
      _waiterTimer = Timer(timeout, () {
        if (identical(_waiter, completer)) {
          _clearWaiter();
          completer.completeError(FrameTimeoutException());
        }
      });
    }
    return completer.future;
  }

  void _onError(Object error, [StackTrace? stack]) => _fail(error);

  void _fail(Object error) {
    _error ??= error;
    _sub.cancel();
    final waiter = _waiter;
    _clearWaiter();
    waiter?.completeError(error);
  }

  void _onDone() {
    _closed = true;
    final waiter = _waiter;
    _clearWaiter();
    waiter?.complete(null);
  }

  Future<void> cancel() => _sub.cancel();
}

/// Writes frames to a socket. Writes are serialised so that a frame is never
/// interleaved with another and `flush` provides backpressure.
class FrameWriter {
  FrameWriter(this._socket);

  final Socket _socket;
  Future<void> _tail = Future.value();

  /// Runs [op] after every previously queued write has finished.
  Future<T> serial<T>(Future<T> Function() op) {
    final result = _tail.then((_) => op());
    _tail = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Writes one frame immediately. Only call from inside [serial].
  Future<void> writeNow(Uint8List body) async {
    final header = ByteData(4)..setUint32(0, body.length);
    _socket.add(header.buffer.asUint8List());
    _socket.add(body);
    await _socket.flush();
  }

  Future<void> write(Uint8List body) => serial(() => writeNow(body));
}

/// Small helpers for big-endian integer encoding.
abstract final class Be {
  static Uint8List u32(int v) =>
      (ByteData(4)..setUint32(0, v)).buffer.asUint8List();

  static int readU32(Uint8List b, int offset) =>
      ByteData.sublistView(b, offset, offset + 4).getUint32(0);

  static int readU64(Uint8List b, int offset) =>
      ByteData.sublistView(b, offset, offset + 8).getUint64(0);

  static void writeU32(ByteData d, int offset, int v) => d.setUint32(offset, v);

  static void writeU64(ByteData d, int offset, int v) => d.setUint64(offset, v);
}
