import 'dart:async';

import '../../../transfer/domain/entities/transfer_view.dart';
import '../../../transfer/domain/repositories/transfer_repository.dart';
import '../entities/transfer_record.dart';
import '../repositories/history_repository.dart';

/// Writes every finished transfer to history. Started once at launch.
class RecordFinishedTransfers {
  RecordFinishedTransfers(this._transfers, this._history);
  final TransferRepository _transfers;
  final HistoryRepository _history;
  StreamSubscription<TransferView>? _sub;

  void start() {
    _sub ??= _transfers.finished.listen((t) {
      // Declined before anything happened is not worth a history line.
      if (t.status == TStatus.declined && t.transferredBytes == 0) return;
      final outcome = switch (t.status) {
        TStatus.completed => RecordOutcome.completed,
        TStatus.cancelled => RecordOutcome.cancelled,
        TStatus.declined => RecordOutcome.declined,
        _ => t.doneCount > 0 ? RecordOutcome.partial : RecordOutcome.failed,
      };
      unawaited(
        _history.add(
          TransferRecord(
            id: t.id,
            direction: t.isSend ? RecordDirection.sent : RecordDirection.received,
            peerId: t.peerId,
            peerName: t.peerName,
            peerColor: t.peerColor,
            summary: t.summary,
            fileCount: t.files.length,
            totalBytes: t.status == TStatus.completed
                ? t.totalBytes
                : t.transferredBytes,
            outcome: outcome,
            failedCount: t.status == TStatus.completed
                ? 0
                : t.files.length - t.doneCount,
            at: t.finishedAt ?? DateTime.now(),
            localPaths: [
              for (final f in t.files)
                if (f.localPath != null) f.localPath!,
            ],
          ),
        ),
      );
    });
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
  }
}
