/// SHA-256 of files as they stream past, computed in background isolates.
///
/// Every byte of a transfer is hashed on both phones. Done on the main
/// isolate, that is the heaviest work left there (encryption runs natively on
/// phones), so it made the UI stutter during big transfers and capped speed
/// at what one core could hash and encrypt together. Here the hashing runs on
/// a small pool of worker isolates, in order, next to everything else.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Incremental SHA-256: feed bytes as they stream past, read the digest once.
class Sha256Stream {
  Sha256Stream() : _worker = _HashPool.instance.next() {
    _id = _worker.open();
  }

  final _HashWorker _worker;
  late final int _id;
  Future<List<int>>? _digest;

  /// Queues [bytes] for hashing (they are copied, so the caller may reuse its
  /// buffer). Completes at once unless the worker has fallen several MiB
  /// behind; then it waits, so memory stays bounded on multi-GB files.
  Future<void> add(List<int> bytes) {
    if (_digest != null) throw StateError('Sha256Stream is closed');
    return _worker.add(_id, bytes);
  }

  /// The digest of everything added. Calling it again returns the same one,
  /// so a hash can also be closed just to free it.
  Future<List<int>> close() => _digest ??= _worker.close(_id);

  /// Feeds the first [length] bytes of [file] into this hash.
  Future<void> addFilePrefix(File file, int length) async {
    if (length <= 0) return;
    await for (final chunk in file.openRead(0, length)) {
      await add(chunk);
    }
  }
}

/// A couple of workers, so parallel transfers (a group send) do not queue
/// behind one another.
class _HashPool {
  _HashPool._();
  static final instance = _HashPool._();

  static const _size = 2;
  final List<_HashWorker> _workers = [for (var i = 0; i < _size; i++) _HashWorker()];
  int _next = 0;

  _HashWorker next() => _workers[_next++ % _size];
}

class _HashWorker {
  /// Most bytes handed to the worker before [add] waits for it to catch up.
  static const _maxBehind = 8 * 1024 * 1024;

  Future<SendPort>? _port;
  int _nextId = 0;
  int _behind = 0;
  Future<void>? _catchingUp;

  /// The worker's port; spawned on first use. Messages are sent through
  /// `.then` on this one future, which keeps them in order.
  Future<SendPort> get _ready => _port ??= _spawn();

  static Future<SendPort> _spawn() async {
    final hello = RawReceivePort();
    final port = Completer<SendPort>();
    hello.handler = (Object? m) {
      hello.close();
      port.complete(m! as SendPort);
    };
    await Isolate.spawn(_main, hello.sendPort, debugName: 'quickie-hash');
    return port.future;
  }

  int open() => _nextId++;

  Future<void> add(int id, List<int> bytes) {
    if (bytes.isEmpty) return Future.value();
    final data = TransferableTypedData.fromList([bytes is Uint8List ? bytes : Uint8List.fromList(bytes)]);
    _behind += bytes.length;
    _ready.then((p) => p.send([_add, id, data]));
    if (_behind < _maxBehind) return _catchingUp ?? Future.value();
    return _catchingUp ??= _ask((reply) => [_sync, reply]).then((_) {
      _behind = 0;
      _catchingUp = null;
    });
  }

  Future<List<int>> close(int id) async {
    final digest = await _ask((reply) => [_close, id, reply]);
    return (digest! as TransferableTypedData).materialize().asUint8List();
  }

  /// Sends a request with a one-off reply port (no port stays open, so the
  /// worker never keeps a finished program alive).
  Future<Object?> _ask(List<Object?> Function(SendPort reply) message) {
    final reply = RawReceivePort();
    final done = Completer<Object?>();
    reply.handler = (Object? m) {
      reply.close();
      done.complete(m);
    };
    _ready.then((p) => p.send(message(reply.sendPort)));
    return done.future;
  }
}

const _add = 0;
const _close = 1;
const _sync = 2;

void _main(SendPort hello) {
  final inbox = ReceivePort();
  hello.send(inbox.sendPort);
  final open = <int, (ByteConversionSink, _DigestSink)>{};
  inbox.listen((Object? raw) {
    final m = raw! as List<Object?>;
    switch (m[0]) {
      case _add:
        final id = m[1]! as int;
        final hash = open.putIfAbsent(id, () {
          final sink = _DigestSink();
          return (sha256.startChunkedConversion(sink), sink);
        });
        hash.$1.add((m[2]! as TransferableTypedData).materialize().asUint8List());
      case _close:
        final id = m[1]! as int;
        final hash = open.remove(id) ??
            () {
              final sink = _DigestSink();
              return (sha256.startChunkedConversion(sink), sink);
            }();
        hash.$1.close();
        final digest = Uint8List.fromList(hash.$2.value!.bytes);
        (m[2]! as SendPort).send(TransferableTypedData.fromList([digest]));
      case _sync:
        (m[1]! as SendPort).send(null);
    }
  });
}

class _DigestSink implements Sink<Digest> {
  Digest? value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}

bool bytesEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}
