import '../entities/transfer_record.dart';

abstract interface class HistoryRepository {
  List<TransferRecord> get current;
  Stream<List<TransferRecord>> watch();
  Future<void> add(TransferRecord record);
  Future<void> clear();
}
