/// Data types shared by the sender and receiver sides of a transfer.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import '../crypto/secure_channel.dart';

enum FileKind { photo, video, audio, document, app, other }

FileKind kindForName(String name) {
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  const photo = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'heif', 'bmp', 'dng', 'raw'};
  const video = {'mp4', 'mkv', 'mov', 'avi', 'webm', '3gp', 'm4v', 'ts'};
  const audio = {'mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg', 'opus', 'amr', 'wma'};
  const doc = {'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'csv', 'rtf', 'odt', 'epub', 'zip', 'rar', '7z'};
  if (photo.contains(ext)) return FileKind.photo;
  if (video.contains(ext)) return FileKind.video;
  if (audio.contains(ext)) return FileKind.audio;
  if (doc.contains(ext)) return FileKind.document;
  if (ext == 'apk') return FileKind.app;
  return FileKind.other;
}

/// One file as described in an OFFER. [path] is relative and uses '/', so a
/// folder send keeps its structure.
class OfferedFile {
  const OfferedFile({
    required this.path,
    required this.size,
    required this.modifiedMs,
  });

  final String path;
  final int size;
  final int modifiedMs;

  String get name => path.split('/').last;
  FileKind get kind => kindForName(name);

  Map<String, dynamic> toJson() => {'p': path, 's': size, 'm': modifiedMs};

  static OfferedFile fromJson(Map<String, dynamic> j) => OfferedFile(
    path: j['p'] as String,
    size: j['s'] as int,
    modifiedMs: j['m'] as int? ?? 0,
  );
}

class TransferOffer {
  const TransferOffer({required this.transferId, required this.files, this.text});

  /// Longest text a transfer may carry, in characters.
  static const maxText = 50000;

  final String transferId;
  final List<OfferedFile> files;

  /// Text sent with (or instead of) files: a note, a link, a Wi-Fi password.
  /// It travels inside the encrypted OFFER and is never written to disk.
  final String? text;

  bool get hasText => text != null && text!.isNotEmpty;

  int get totalBytes => files.fold(0, (a, f) => a + f.size);

  Map<FileKind, int> get countsByKind {
    final m = <FileKind, int>{};
    for (final f in files) {
      m[f.kind] = (m[f.kind] ?? 0) + 1;
    }
    return m;
  }

  Map<String, dynamic> toJson() => {
    'id': transferId,
    'files': [for (final f in files) f.toJson()],
    if (hasText) 't': text,
  };

  static TransferOffer fromJson(Map<String, dynamic> j) {
    final files = (j['files'] as List)
        .map((e) => OfferedFile.fromJson(e as Map<String, dynamic>))
        .toList();
    final id = j['id'] as String;
    if (!RegExp(r'^[a-f0-9]{8,32}$').hasMatch(id)) {
      throw const FormatException('Bad transfer id');
    }
    for (final f in files) {
      if (f.size < 0) throw const FormatException('Negative size');
    }
    final text = j['t'];
    if (text != null && (text is! String || text.length > maxText)) {
      throw const FormatException('Bad text');
    }
    return TransferOffer(transferId: id, files: files, text: text as String?);
  }
}

/// A file the sender can read. Kept abstract so platforms can supply their
/// own readers later (for example Android content URIs).
abstract class FileSource {
  String get relativePath;
  int get size;
  int get modifiedMs;
  Future<RandomAccessFile> open();

  /// Optional local path, used for previews and re-sending from history.
  String? get localPath;
}

class LocalFileSource implements FileSource {
  LocalFileSource(this.file, {String? relativePath, int? size, int? modifiedMs})
    : relativePath = relativePath ?? file.uri.pathSegments.last,
      size = size ?? file.lengthSync(),
      modifiedMs =
          modifiedMs ?? file.lastModifiedSync().millisecondsSinceEpoch;

  final File file;
  @override
  final String relativePath;
  @override
  final int size;
  @override
  final int modifiedMs;

  @override
  String? get localPath => file.path;

  @override
  Future<RandomAccessFile> open() => file.open();
}

enum TransferDirection { send, receive }

enum TransferStatus {
  connecting,
  waitingForAccept,
  transferring,
  paused,
  reconnecting,
  completed,
  failed,
  cancelled,
  declined,
}

extension TransferStatusX on TransferStatus {
  bool get isFinished =>
      this == TransferStatus.completed ||
      this == TransferStatus.failed ||
      this == TransferStatus.cancelled ||
      this == TransferStatus.declined;
}

enum FileState { waiting, transferring, verifying, done, failed }

class FileProgress {
  FileProgress(this.file);
  final OfferedFile file;
  int transferred = 0;
  FileState state = FileState.waiting;

  /// Where the file was written (receiver) or read from (sender).
  String? path;

  double get fraction =>
      file.size == 0 ? (state == FileState.done ? 1 : 0) : transferred / file.size;
}

/// Live state of one transfer, observed by the UI through [changes].
class TransferJob {
  TransferJob({
    required this.id,
    required this.direction,
    required this.offer,
    this.peer,
    this.peerInfo,
  }) : files = [for (final f in offer.files) FileProgress(f)],
       startedAt = DateTime.now();

  final String id;
  final TransferDirection direction;
  final TransferOffer offer;
  final List<FileProgress> files;
  final DateTime startedAt;

  RemotePeer? peer;

  /// Known before connecting (from discovery), replaced by [peer]'s info once
  /// the handshake completes.
  PeerInfo? peerInfo;

  TransferStatus status = TransferStatus.connecting;
  DateTime? finishedAt;
  String? error;
  String? verificationCode;
  bool pausedByPeer = false;

  /// When the connection dropped, so the UI can count down the retry window.
  DateTime? lostAt;

  double _speed = 0;
  int _speedBytes = 0;
  DateTime _speedAt = DateTime.now();

  final _changes = StreamController<TransferJob>.broadcast(sync: false);
  Stream<TransferJob> get changes => _changes.stream;

  // Commands wired by the session that owns this job.
  void Function()? onPause;
  void Function()? onResume;
  void Function()? onCancel;
  void Function()? onRetry;

  int get totalBytes => offer.totalBytes;
  int get transferredBytes => files.fold(0, (a, f) => a + f.transferred);
  int get doneCount => files.where((f) => f.state == FileState.done).length;
  int get failedCount => files.where((f) => f.state == FileState.failed).length;
  double get fraction => totalBytes == 0 ? 1 : transferredBytes / totalBytes;

  /// Bytes per second, smoothed.
  double get speed => status == TransferStatus.transferring ? _speed : 0;

  Duration? get remaining {
    if (speed < 1) return null;
    return Duration(
      milliseconds: ((totalBytes - transferredBytes) / speed * 1000).round(),
    );
  }

  Duration get elapsed => (finishedAt ?? DateTime.now()).difference(startedAt);

  String get peerName => peer?.info.name ?? peerInfo?.name ?? 'Phone';

  void sampleSpeed() {
    final now = DateTime.now();
    final ms = now.difference(_speedAt).inMilliseconds;
    if (ms < 400) return;
    final bytes = transferredBytes;
    final instant = max(0, bytes - _speedBytes) * 1000 / ms;
    _speed = _speed == 0 ? instant : _speed * 0.6 + instant * 0.4;
    _speedBytes = bytes;
    _speedAt = now;
  }

  void resetSpeed() {
    _speed = 0;
    _speedBytes = transferredBytes;
    _speedAt = DateTime.now();
  }

  void notify() {
    if (!_changes.isClosed) _changes.add(this);
  }

  void pause() => onPause?.call();
  void resume() => onResume?.call();
  void cancel() => onCancel?.call();
  void retryNow() => onRetry?.call();

  void finish(TransferStatus s, {String? error}) {
    if (status.isFinished) return;
    status = s;
    this.error = error;
    finishedAt = DateTime.now();
    notify();
  }
}

String newTransferId() {
  final r = Random.secure();
  return List.generate(16, (_) => r.nextInt(16).toRadixString(16)).join();
}

/// Makes a peer-supplied relative path safe to join under a folder: no
/// absolute paths, no '..', no empty segments, no control or reserved chars.
String? safeRelativePath(String input) {
  final parts = input
      .replaceAll('\\', '/')
      .split('/')
      .map((s) => s.replaceAll(RegExp(r'[\x00-\x1F\x7F<>:"|?*]'), '_').trim())
      .where((s) => s.isNotEmpty && s != '.')
      .toList();
  if (parts.isEmpty || parts.any((s) => s == '..')) return null;
  if (parts.length > 32) return null;
  return parts.map((s) => s.length > 120 ? s.substring(0, 120) : s).join('/');
}

/// [dir]/[name], or "name (1).ext" and so on if that already exists.
String uniquePath(String dir, String name) {
  var candidate = '$dir${Platform.pathSeparator}$name';
  if (!File(candidate).existsSync() && !Directory(candidate).existsSync()) {
    return candidate;
  }
  final dot = name.lastIndexOf('.');
  final base = dot > 0 ? name.substring(0, dot) : name;
  final ext = dot > 0 ? name.substring(dot) : '';
  for (var i = 1; i < 10000; i++) {
    candidate = '$dir${Platform.pathSeparator}$base ($i)$ext';
    if (!File(candidate).existsSync()) return candidate;
  }
  return '$dir${Platform.pathSeparator}$base ${DateTime.now().millisecondsSinceEpoch}$ext';
}
