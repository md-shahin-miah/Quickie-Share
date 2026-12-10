library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Incremental SHA-256: feed bytes as they stream past, read the digest once.
class Sha256Stream {
  Sha256Stream() {
    _input = sha256.startChunkedConversion(_sink);
  }

  final _DigestSink _sink = _DigestSink();
  late final ByteConversionSink _input;

  void add(List<int> bytes) => _input.add(bytes);

  List<int> close() {
    _input.close();
    return _sink.value!.bytes;
  }

  /// Feeds the first [length] bytes of [file] into this hash.
  Future<void> addFilePrefix(File file, int length) async {
    if (length <= 0) return;
    await for (final chunk in file.openRead(0, length)) {
      add(chunk);
    }
  }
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
