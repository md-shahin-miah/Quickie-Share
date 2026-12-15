import '../../../../core/entities/picked_file.dart';
import '../../../../core/l10n/l10n.dart';

enum TDirection { send, receive }

enum TStatus {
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

extension TStatusX on TStatus {
  bool get isFinished =>
      this == TStatus.completed ||
      this == TStatus.failed ||
      this == TStatus.cancelled ||
      this == TStatus.declined;
  bool get isActive => !isFinished;
}

enum TFileState { waiting, transferring, verifying, done, failed }

class TransferFileView {
  const TransferFileView({
    required this.name,
    required this.relativePath,
    required this.size,
    required this.transferred,
    required this.state,
    required this.category,
    this.localPath,
  });

  final String name;
  final String relativePath;
  final int size;
  final int transferred;
  final TFileState state;
  final FileCategory category;
  final String? localPath;

  double get fraction => size == 0
      ? (state == TFileState.done ? 1 : 0)
      : (transferred / size).clamp(0, 1);
}

/// Immutable snapshot of a transfer for the UI.
class TransferView {
  const TransferView({
    required this.id,
    required this.direction,
    required this.status,
    required this.peerName,
    required this.peerModel,
    required this.peerColor,
    required this.files,
    required this.totalBytes,
    required this.transferredBytes,
    required this.speed,
    required this.startedAt,
    this.peerId,
    this.verificationCode,
    this.remaining,
    this.finishedAt,
    this.error,
    this.pausedByPeer = false,
    this.lostAt,
    this.groupId,
    this.text,
    this.joiningHotspot = false,
  });

  /// The sender is joining the receiver's hotspot right now; Android 10+
  /// asks the user to confirm ("Connect to device?").
  final bool joiningHotspot;

  final String id;
  final TDirection direction;
  final TStatus status;
  final String? peerId;
  final String peerName;
  final String peerModel;
  final int peerColor;
  final String? verificationCode;
  final List<TransferFileView> files;
  final int totalBytes;
  final int transferredBytes;

  /// Bytes per second.
  final double speed;
  final Duration? remaining;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final String? error;
  final bool pausedByPeer;
  final DateTime? lostAt;
  final String? groupId;

  /// A message sent with (or instead of) the files.
  final String? text;
  bool get hasText => text != null && text!.isNotEmpty;

  bool get isSend => direction == TDirection.send;
  double get fraction =>
      totalBytes == 0 ? 1 : (transferredBytes / totalBytes).clamp(0, 1);
  int get doneCount => files.where((f) => f.state == TFileState.done).length;
  int get failedCount => files.where((f) => f.state == TFileState.failed).length;
  Duration get elapsed => (finishedAt ?? DateTime.now()).difference(startedAt);

  /// Average speed over the whole transfer, for the completion screen.
  double get averageSpeed {
    final ms = elapsed.inMilliseconds;
    return ms <= 0 ? 0 : totalBytes * 1000 / ms;
  }

  String get summary {
    final s = summarizeCategories(files.map((f) => f.category));
    if (!hasText) return s;
    return files.isEmpty ? tr.aMessage : tr.filesAndAMessage(s);
  }
}
