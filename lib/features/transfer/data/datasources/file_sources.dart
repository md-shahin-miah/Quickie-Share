import 'dart:io';

import 'package:quickie_core/quickie_core.dart' as core;

import '../../../../core/entities/picked_file.dart';
import '../../../../core/platform/platform_bridge.dart';

/// Reads a content:// document through a file descriptor, so documents,
/// shared files and folders are streamed straight from where they live and
/// never copied to a temporary file first.
class ContentFileSource implements core.FileSource {
  ContentFileSource(
    this._bridge, {
    required this.uri,
    required this.relativePath,
    required this.size,
    required this.modifiedMs,
  });

  final PlatformBridge _bridge;
  final String uri;
  @override
  final String relativePath;
  @override
  final int size;
  @override
  final int modifiedMs;

  @override
  String? get localPath => uri;

  @override
  Future<RandomAccessFile> open() async {
    final fd = await _bridge.openFd(uri);
    try {
      return await File('/proc/self/fd/$fd').open();
    } finally {
      await _bridge.closeFd(fd);
    }
  }
}

/// Turns what the user picked into something the transfer core can read.
core.FileSource fileSourceFor(PickedFile f, PlatformBridge bridge) {
  final rel = f.relativePath ?? f.name;
  final modified = f.modified?.millisecondsSinceEpoch ?? 0;
  if (f.path.startsWith('content://')) {
    return ContentFileSource(
      bridge,
      uri: f.path,
      relativePath: rel,
      size: f.size,
      modifiedMs: modified,
    );
  }
  return core.LocalFileSource(
    File(f.path),
    relativePath: rel,
    size: f.size,
    modifiedMs: f.modified == null ? null : modified,
  );
}
