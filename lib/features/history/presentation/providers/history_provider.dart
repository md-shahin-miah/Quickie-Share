import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/transfer_record.dart';
import '../../domain/usecases/history_usecases.dart';

class HistoryNotifier extends Notifier<List<TransferRecord>> {
  @override
  List<TransferRecord> build() {
    final sub = sl<WatchHistory>()(const NoParams()).listen((r) => state = r);
    ref.onDispose(sub.cancel);
    return sl<GetHistory>()();
  }

  Future<void> clear() => sl<ClearHistory>()(const NoParams());
}

final historyProvider = NotifierProvider<HistoryNotifier, List<TransferRecord>>(
  HistoryNotifier.new,
);

final historyTotalsProvider = Provider<HistoryTotals>(
  (ref) => sl<ComputeHistoryTotals>()(ref.watch(historyProvider)),
);

enum HistoryFilter { all, sent, received }

class HistoryFilterNotifier extends Notifier<HistoryFilter> {
  @override
  HistoryFilter build() => HistoryFilter.all;
  void set(HistoryFilter f) => state = f;
}

final historyFilterProvider =
    NotifierProvider<HistoryFilterNotifier, HistoryFilter>(
      HistoryFilterNotifier.new,
    );

final filteredHistoryProvider = Provider<List<TransferRecord>>((ref) {
  final filter = ref.watch(historyFilterProvider);
  final all = ref.watch(historyProvider);
  return switch (filter) {
    HistoryFilter.all => all,
    HistoryFilter.sent =>
      all.where((r) => r.direction == RecordDirection.sent).toList(),
    HistoryFilter.received =>
      all.where((r) => r.direction == RecordDirection.received).toList(),
  };
});
