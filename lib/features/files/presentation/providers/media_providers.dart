import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/entities/picked_file.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/send_sources.dart';
import '../../domain/usecases/media_usecases.dart';

final mediaCountsProvider = FutureProvider.autoDispose<MediaCounts>(
  (ref) => sl<GetMediaCounts>()(const NoParams()),
);

final thumbnailProvider = FutureProvider.autoDispose.family<Uint8List?, String>(
  (ref, id) async {
    final link = ref.keepAlive();
    final timer = Timer(const Duration(minutes: 2), link.close);
    ref.onDispose(timer.cancel);
    return sl<LoadThumbnail>()(id);
  },
);

class MediaListState {
  const MediaListState({
    this.items = const [],
    this.loading = false,
    this.done = false,
  });
  final List<MediaItem> items;
  final bool loading;
  final bool done;
}

/// Pages through one media category, newest first.
class MediaListNotifier extends Notifier<MediaListState> {
  MediaListNotifier(this.category);
  final MediaCategory category;
  int _page = 0;

  @override
  MediaListState build() {
    Future.microtask(loadMore);
    return const MediaListState(loading: true);
  }

  Future<void> loadMore() async {
    if (state.done || (state.loading && state.items.isNotEmpty)) return;
    state = MediaListState(items: state.items, loading: true);
    final page = await sl<LoadMediaPage>()(LoadMediaPageParams(category, _page));
    _page++;
    if (!ref.mounted) return;
    state = MediaListState(
      items: [...state.items, ...page],
      done: page.length < 90,
    );
  }
}

final mediaListProvider = NotifierProvider.autoDispose
    .family<MediaListNotifier, MediaListState, MediaCategory>(
      MediaListNotifier.new,
    );

/// Text typed into the Select files search box.
class MediaSearchNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String q) => state = q.trim().toLowerCase();
}

final mediaSearchProvider =
    NotifierProvider.autoDispose<MediaSearchNotifier, String>(MediaSearchNotifier.new);

/// Whether [title] matches the current search.
bool matchesSearch(String title, String query) =>
    query.isEmpty || title.toLowerCase().contains(query);

/// Longest message the Text tab accepts (the transfer core's limit).
const maxMessageLength = 50000;

/// The files picked for the next send.
class SelectionState {
  const SelectionState({this.files = const {}, this.resolving = const {}, this.text = ''});
  final Map<String, PickedFile> files;
  final Set<String> resolving;

  /// A message sent along with the files (Text tab); empty for none.
  final String text;

  bool get hasText => text.trim().isNotEmpty;

  /// Something to send: files, a message, or both.
  bool get isEmpty => files.isEmpty && !hasText;

  /// Items, not files: an app split into several APKs counts once; a message
  /// counts as one item.
  int get count =>
      files.keys.map((k) => k.split('#').first).toSet().length + resolving.length + (hasText ? 1 : 0);
  int get totalBytes => files.values.fold(0, (a, f) => a + f.size);
  List<PickedFile> get list => files.values.toList();
  bool isSelected(String key) =>
      files.containsKey(key) || resolving.contains(key);
}

class SelectionNotifier extends Notifier<SelectionState> {
  @override
  SelectionState build() => const SelectionState();

  Future<void> toggle(MediaItem item) async {
    if (state.isSelected(item.key)) {
      remove(item.key);
      return;
    }
    await _resolve([item]);
  }

  Future<void> selectAll(List<MediaItem> items) async {
    final missing = items.where((i) => !state.isSelected(i.key)).toList();
    if (missing.isEmpty) {
      // All already selected: Select all toggles them off.
      final keys = items.map((i) => i.key).toSet();
      state = SelectionState(
        files: Map.of(state.files)..removeWhere((k, _) => keys.contains(k)),
        resolving: state.resolving.difference(keys),
        text: state.text,
      );
      return;
    }
    await _resolve(missing);
  }

  Future<void> _resolve(List<MediaItem> items) async {
    state = SelectionState(
      files: state.files,
      resolving: {...state.resolving, ...items.map((i) => i.key)},
      text: state.text,
    );
    const batch = 8;
    for (var i = 0; i < items.length; i += batch) {
      final chunk = items.skip(i).take(batch).toList();
      final resolved = await Future.wait(
        chunk.map((m) => sl<ResolveMediaItem>()(m).catchError((_) => null)),
      );
      if (!ref.mounted) return;
      final files = Map.of(state.files);
      final resolving = Set.of(state.resolving);
      for (var j = 0; j < chunk.length; j++) {
        final key = chunk[j].key;
        if (!resolving.remove(key)) continue; // deselected meanwhile
        final f = resolved[j];
        if (f != null) files[key] = f;
      }
      state = SelectionState(files: files, resolving: resolving, text: state.text);
    }
  }

  void addFiles(List<PickedFile> files) {
    state = SelectionState(
      files: {...state.files, for (final f in files) f.key: f},
      resolving: state.resolving,
      text: state.text,
    );
  }

  void setFiles(List<PickedFile> files) {
    state = SelectionState(files: {for (final f in files) f.key: f}, text: state.text);
  }

  /// The message for the Text tab, capped at what a transfer may carry.
  void setText(String text) {
    final capped = text.length > maxMessageLength ? text.substring(0, maxMessageLength) : text;
    state = SelectionState(files: state.files, resolving: state.resolving, text: capped);
  }

  void remove(String key) {
    state = SelectionState(
      files: Map.of(state.files)..remove(key),
      resolving: Set.of(state.resolving)..remove(key),
      text: state.text,
    );
  }

  void clear() => state = const SelectionState();

  Future<void> pickDocuments() async {
    final picked = await sl<PickDocuments>()(const NoParams());
    if (ref.mounted) addFiles(picked);
  }

  /// Opens the system picker for one kind of file; returns how many were added.
  Future<int> pickKind(FileKind kind) async {
    final picked = await sl<PickDocuments>().ofKind(kind);
    if (ref.mounted) addFiles(picked);
    return picked.length;
  }

  bool isAppSelected(AppEntry app) => state.files.containsKey('${app.key}#0');

  void toggleApp(AppEntry app) {
    if (isAppSelected(app)) {
      state = SelectionState(
        files: Map.of(state.files)..removeWhere((k, _) => k.startsWith('${app.key}#')),
        resolving: state.resolving,
        text: state.text,
      );
    } else {
      addFiles(sl<SendApps>().files(app));
    }
  }

  /// Puts the contacts vCard in the selection, or takes it out (null).
  void setContactsFile(PickedFile? file) {
    final files = Map.of(state.files)..remove('contacts');
    if (file != null) files['contacts'] = file;
    state = SelectionState(files: files, resolving: state.resolving, text: state.text);
  }

  /// Adds every file in a folder, keeping the folder's structure.
  Future<int> pickFolder() async {
    final picked = await sl<PickDocuments>().folder();
    if (ref.mounted) addFiles(picked);
    return picked.length;
  }
}

final selectionProvider = NotifierProvider<SelectionNotifier, SelectionState>(
  SelectionNotifier.new,
);

// Apps tab ---------------------------------------------------------------------

final installedAppsProvider = FutureProvider.autoDispose<List<AppEntry>>(
  (ref) => sl<SendApps>().list(),
);

final appIconProvider = FutureProvider.autoDispose.family<Uint8List?, String>((ref, package) async {
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 2), link.close);
  ref.onDispose(timer.cancel);
  return sl<SendApps>().icon(package);
});

// Contacts tab -----------------------------------------------------------------

/// The phone's contacts; [ContactsState.allowed] is false without permission.
class ContactsState {
  const ContactsState({this.loading = true, this.allowed = true, this.items = const []});
  final bool loading;
  final bool allowed;
  final List<ContactEntry> items;
}

class ContactsNotifier extends Notifier<ContactsState> {
  @override
  ContactsState build() {
    Future.microtask(_load);
    return const ContactsState();
  }

  Future<void> _load() async {
    final list = await sl<SendContacts>().list();
    if (!ref.mounted) return;
    state = list == null
        ? const ContactsState(loading: false, allowed: false)
        : ContactsState(loading: false, items: list);
  }

  Future<void> requestAccess() async {
    final ok = await sl<SendContacts>().requestAccess();
    if (!ref.mounted) return;
    if (ok) {
      state = const ContactsState();
      await _load();
    }
  }
}

final contactsProvider = NotifierProvider.autoDispose<ContactsNotifier, ContactsState>(
  ContactsNotifier.new,
);

/// The contacts ticked on the Contacts tab. Every change rewrites the vCard
/// in the selection; sending or clearing the selection clears the ticks.
class ContactPickNotifier extends Notifier<Set<String>> {
  int _generation = 0;

  @override
  Set<String> build() {
    ref.listen(selectionProvider, (prev, next) {
      if (state.isNotEmpty && next.files.isEmpty && next.resolving.isEmpty) state = {};
    });
    return {};
  }

  void toggle(String key) => _set(state.contains(key) ? ({...state}..remove(key)) : {...state, key});

  void setAll(Iterable<String> keys) => _set(keys.toSet());

  Future<void> _set(Set<String> keys) async {
    state = keys;
    final gen = ++_generation;
    final file = keys.isEmpty ? null : await sl<SendContacts>().export(keys.toList());
    if (!ref.mounted || gen != _generation) return;
    ref.read(selectionProvider.notifier).setContactsFile(file);
  }
}

final contactPickProvider = NotifierProvider<ContactPickNotifier, Set<String>>(
  ContactPickNotifier.new,
);
