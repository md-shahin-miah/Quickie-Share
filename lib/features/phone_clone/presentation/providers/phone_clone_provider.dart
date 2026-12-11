import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/entities/picked_file.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../files/domain/usecases/media_usecases.dart';
import '../../../transfer/domain/entities/pairing.dart';
import '../../../transfer/domain/usecases/transfer_usecases.dart';
import '../../domain/entities/clone.dart';
import '../../domain/usecases/clone_usecases.dart';
import '../../../../core/l10n/l10n.dart';

class CloneState {
  const CloneState({
    this.inventory = CloneInventory.empty,
    this.loading = true,
    this.categories = const {
      CloneCategory.photos,
      CloneCategory.videos,
      CloneCategory.music,
      CloneCategory.contacts,
      CloneCategory.documents,
      CloneCategory.apps,
    },
    this.documents = const [],
    this.target,
    this.preparing = false,
  });

  final CloneInventory inventory;
  final bool loading;
  final Set<CloneCategory> categories;
  final List<PickedFile> documents;

  /// The new phone.
  final SendTarget? target;
  final bool preparing;

  int get documentBytes => documents.fold(0, (a, f) => a + f.size);

  CloneState copyWith({
    CloneInventory? inventory,
    bool? loading,
    Set<CloneCategory>? categories,
    List<PickedFile>? documents,
    SendTarget? target,
    bool? preparing,
  }) => CloneState(
    inventory: inventory ?? this.inventory,
    loading: loading ?? this.loading,
    categories: categories ?? this.categories,
    documents: documents ?? this.documents,
    target: target ?? this.target,
    preparing: preparing ?? this.preparing,
  );
}

class PhoneCloneNotifier extends Notifier<CloneState> {
  @override
  CloneState build() {
    Future.microtask(_load);
    return const CloneState();
  }

  Future<void> _load() async {
    final inv = await sl<GetCloneInventory>()(const NoParams());
    if (ref.mounted) state = state.copyWith(inventory: inv, loading: false);
  }

  void toggle(CloneCategory c) {
    final s = Set.of(state.categories);
    s.contains(c) ? s.remove(c) : s.add(c);
    state = state.copyWith(categories: s);
  }

  void clearAll() => state = state.copyWith(categories: {});

  void setTarget(SendTarget target) => state = state.copyWith(target: target);

  Future<void> allowContacts() async {
    if (await sl<RequestContactsAccess>()(const NoParams())) {
      await _load();
      final s = Set.of(state.categories)..add(CloneCategory.contacts);
      state = state.copyWith(categories: s);
    }
  }

  Future<void> pickDocuments() async {
    final picked = await sl<PickDocuments>()(const NoParams());
    if (!ref.mounted || picked.isEmpty) return;
    state = state.copyWith(
      documents: [...state.documents, ...picked],
      categories: {...state.categories, CloneCategory.documents},
    );
  }

  /// Gathers everything and starts the transfer to the new phone.
  Future<Result<String>> start() async {
    final target = state.target;
    if (target == null) return Err(Failure(tr.chooseNewPhoneFirst));
    state = state.copyWith(preparing: true);
    try {
      final files = await sl<PrepareClone>()(
        PrepareCloneParams(state.categories, documents: state.documents),
      );
      if (files.isEmpty) return Err(Failure(tr.nothingToCopy));
      return await sl<SendFiles>()(SendFilesParams(target, files));
    } finally {
      if (ref.mounted) state = state.copyWith(preparing: false);
    }
  }
}

final phoneCloneProvider =
    NotifierProvider.autoDispose<PhoneCloneNotifier, CloneState>(
      PhoneCloneNotifier.new,
    );

final cloneEstimateProvider = Provider.autoDispose<(int, Duration)>((ref) {
  final s = ref.watch(phoneCloneProvider);
  return sl<EstimateClone>()(s.inventory, s.categories, documentBytes: s.documentBytes);
});
