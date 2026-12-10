import '../../../../core/usecase/usecase.dart';
import '../entities/transfer_record.dart';
import '../repositories/history_repository.dart';

class GetHistory {
  const GetHistory(this._repo);
  final HistoryRepository _repo;
  List<TransferRecord> call() => _repo.current;
}

class WatchHistory implements StreamUseCase<List<TransferRecord>, NoParams> {
  const WatchHistory(this._repo);
  final HistoryRepository _repo;
  @override
  Stream<List<TransferRecord>> call(NoParams params) => _repo.watch();
}

class AddHistoryRecord implements UseCase<void, TransferRecord> {
  const AddHistoryRecord(this._repo);
  final HistoryRepository _repo;
  @override
  Future<void> call(TransferRecord record) => _repo.add(record);
}

class ClearHistory implements UseCase<void, NoParams> {
  const ClearHistory(this._repo);
  final HistoryRepository _repo;
  @override
  Future<void> call(NoParams params) => _repo.clear();
}

/// Sums for the History and Me screens. Only completed bytes count.
class ComputeHistoryTotals {
  const ComputeHistoryTotals();
  HistoryTotals call(List<TransferRecord> records) {
    var sent = 0, received = 0, files = 0;
    for (final r in records) {
      if (r.outcome != RecordOutcome.completed &&
          r.outcome != RecordOutcome.partial) {
        continue;
      }
      if (r.direction == RecordDirection.sent) {
        sent += r.totalBytes;
      } else {
        received += r.totalBytes;
      }
      files += r.fileCount - r.failedCount;
    }
    return HistoryTotals(sentBytes: sent, receivedBytes: received, files: files);
  }
}
