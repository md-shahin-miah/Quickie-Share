enum RecordDirection { sent, received }

enum RecordOutcome { completed, partial, failed, cancelled, declined }

/// One finished transfer, kept on this device only.
class TransferRecord {
  const TransferRecord({
    required this.id,
    required this.direction,
    required this.peerId,
    required this.peerName,
    required this.peerColor,
    required this.summary,
    required this.fileCount,
    required this.totalBytes,
    required this.outcome,
    required this.failedCount,
    required this.at,
    this.localPaths = const [],
    this.isComputer = false,
  });

  final String id;
  final RecordDirection direction;
  final String? peerId;
  final String peerName;
  final int peerColor;

  /// "6 photos", "12 photos, 2 videos", "1 video".
  final String summary;
  final int fileCount;
  final int totalBytes;
  final RecordOutcome outcome;
  final int failedCount;
  final DateTime at;

  /// Files on this phone: what was sent, or where received files were saved.
  /// Used for re-sending and opening.
  final List<String> localPaths;

  /// A browser transfer with a computer or iPhone.
  final bool isComputer;
}

class HistoryTotals {
  const HistoryTotals({
    required this.sentBytes,
    required this.receivedBytes,
    required this.files,
  });
  final int sentBytes;
  final int receivedBytes;
  final int files;
}
