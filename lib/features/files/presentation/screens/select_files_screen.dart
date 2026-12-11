import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/picked_file.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../connectivity/domain/usecases/connectivity_usecases.dart';
import '../../../connectivity/presentation/providers/connectivity_provider.dart';
import '../../../transfer/presentation/providers/transfer_providers.dart';
import '../../../transfer/presentation/widgets/message_card.dart' show messageFontFeatures;
import '../../domain/entities/media_item.dart';
import '../../domain/entities/send_sources.dart';
import '../providers/media_providers.dart';
import '../widgets/file_thumb.dart';

/// The Send screen's tabs, in the scrollable row at the top.
enum _Tab {
  photos('Photos', Icons.image_rounded, AppColors.green),
  videos('Videos', Icons.play_arrow_rounded, Color(0xFFEF4565)),
  apps('Apps', Icons.apps_rounded, Color(0xFF0EA5E9)),
  music('Music', Icons.music_note_rounded, AppColors.purple),
  contacts('Contacts', Icons.contacts_rounded, Color(0xFF14B8A6)),
  files('Files', Icons.folder_rounded, Color(0xFFF59E0B)),
  text('Text', Icons.notes_rounded, Color(0xFF6366F1));

  const _Tab(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  MediaCategory? get media => switch (this) {
    _Tab.photos => MediaCategory.photos,
    _Tab.videos => MediaCategory.videos,
    _Tab.music => MediaCategory.music,
    _ => null,
  };
}

/// 2.2 Select files: a scrollable row of types (photos, videos, apps, music,
/// contacts, files), Select all, live count and size.
class SelectFilesScreen extends ConsumerStatefulWidget {
  const SelectFilesScreen({super.key});

  @override
  ConsumerState<SelectFilesScreen> createState() => _SelectFilesScreenState();
}

class _SelectFilesScreenState extends ConsumerState<SelectFilesScreen> {
  _Tab _tab = _Tab.photos;
  bool _sending = false;
  bool _searching = false;

  Future<void> _send() async {
    final selection = ref.read(selectionProvider);
    if (selection.isEmpty) return;
    final flow = ref.read(sendFlowProvider);
    switch (flow.purpose) {
      case SendPurpose.nearby:
        context.push(Routes.sendTo);
      case SendPurpose.group:
      case SendPurpose.web:
        context.pop();
      case SendPurpose.target:
        final target = flow.target;
        if (target == null) {
          context.push(Routes.sendTo);
          return;
        }
        setState(() => _sending = true);
        final result = await ref.read(sendFilesProvider)(target, selection.list, text: selection.text);
        if (!mounted) return;
        setState(() => _sending = false);
        result.fold((id) {
          ref.read(selectionProvider.notifier).clear();
          ref.read(sendFlowProvider.notifier).reset();
          context.pushReplacement(Routes.transfer(id));
        }, (f) => showSnack(context, f.message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final counts = ref.watch(mediaCountsProvider);
    final apps = ref.watch(installedAppsProvider);
    final contacts = ref.watch(contactsProvider);
    final selection = ref.watch(selectionProvider);
    final flow = ref.watch(sendFlowProvider);
    final hasAccess = counts.value?.hasAccess ?? true;
    int? countOf(_Tab t) => switch (t) {
      _Tab.apps => apps.value?.length,
      _Tab.contacts => contacts.allowed && !contacts.loading ? contacts.items.length : null,
      _Tab.files || _Tab.text => null,
      _ => counts.value?.of(t.media!),
    };
    final media = _tab.media;
    // Group Share and Share to PC send files only.
    final textAllowed = flow.purpose == SendPurpose.nearby || flow.purpose == SendPurpose.target;
    final tabs = [for (final t in _Tab.values) if (t != _Tab.text || textAllowed) t];
    final canSend = selection.resolving.isEmpty && (textAllowed ? !selection.isEmpty : selection.files.isNotEmpty);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            QTopBar(
              title: flow.target != null ? 'Send to ${flow.target!.displayName}' : 'Select files',
              onBack: () => context.pop(),
              trailing: CircleIconButton(
                icon: _searching ? Icons.close_rounded : Icons.search_rounded,
                tooltip: _searching ? 'Close search' : 'Search',
                onTap: () {
                  setState(() => _searching = !_searching);
                  if (!_searching) ref.read(mediaSearchProvider.notifier).set('');
                },
              ),
            ),
            if (_searching)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: TextField(
                  autofocus: true,
                  onChanged: ref.read(mediaSearchProvider.notifier).set,
                  decoration: InputDecoration(
                    hintText: 'Search by name',
                    prefixIcon: Icon(Icons.search_rounded, color: context.q.muted),
                    isDense: true,
                  ),
                ),
              ),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                itemCount: tabs.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final t = tabs[i];
                  return _CategoryTab(
                    tab: t,
                    count: countOf(t),
                    selected: t == _tab,
                    onTap: () => setState(() => _tab = t),
                  );
                },
              ),
            ),
            Expanded(
              child: switch (_tab) {
                _Tab.files => const _FilesTab(),
                _Tab.apps => const _AppsTab(),
                _Tab.contacts => const _ContactsTab(),
                _Tab.text => const _TextTab(),
                _ when !hasAccess => _NoAccess(
                  onAllow: () async {
                    await ref.read(connectionCheckProvider.notifier).request(AppPermission.media);
                    ref.invalidate(mediaCountsProvider);
                    ref.invalidate(mediaListProvider(media!));
                  },
                ),
                _Tab.music => _MusicList(key: const ValueKey('music')),
                _ => _MediaGrid(key: ValueKey(_tab), category: media!),
              },
            ),
            _BottomBar(
              selection: selection,
              canSend: canSend,
              sending: _sending,
              label: switch (flow.purpose) {
                SendPurpose.group || SendPurpose.web => 'Done',
                _ => 'Send',
              },
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    required this.tab,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final _Tab tab;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Material(
      color: q.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppColors.primary : q.border,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 76,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconTile(icon: tab.icon, color: tab.color, size: 30, solid: true),
              const SizedBox(height: 6),
              Text(tab.label, style: AppText.tiny.copyWith(fontSize: 12, color: q.ink)),
              const SizedBox(height: 1),
              Text(
                count == null ? ' ' : _fmtCount(count!),
                style: AppText.tiny.copyWith(color: q.muted, fontSize: 10.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmtCount(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }
}

class _MediaGrid extends ConsumerWidget {
  const _MediaGrid({super.key, required this.category});
  final MediaCategory category;

  static String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]}${d.year != now.year ? ' ${d.year}' : ''}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(mediaListProvider(category));
    final query = ref.watch(mediaSearchProvider);
    final items = list.items.where((m) => matchesSearch(m.title, query)).toList();
    final selection = ref.watch(selectionProvider);
    final q = context.q;
    if (items.isEmpty) {
      return Center(
        child: list.loading
            ? const CircularProgressIndicator()
            : Text(
                query.isNotEmpty
                    ? 'Nothing matches "$query"'
                    : category == MediaCategory.photos
                    ? 'No photos on this phone'
                    : 'No videos on this phone',
                style: AppText.body.copyWith(color: q.muted),
              ),
      );
    }
    // Group by day.
    final sections = <String, List<MediaItem>>{};
    for (final m in items) {
      sections.putIfAbsent(_dayLabel(m.createdAt), () => []).add(m);
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels > n.metrics.maxScrollExtent - 600) {
          ref.read(mediaListProvider(category).notifier).loadMore();
        }
        return false;
      },
      child: CustomScrollView(
        slivers: [
          for (final entry in sections.entries) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(child: Text(entry.key, style: AppText.title)),
                    GestureDetector(
                      onTap: () => ref.read(selectionProvider.notifier).selectAll(entry.value),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Text(
                            entry.value.every((m) => selection.isSelected(m.key)) ? 'Deselect all' : 'Select all',
                            style: AppText.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  // 3 across on phones, more on tablets and in landscape.
                  maxCrossAxisExtent: 150,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                delegate: SliverChildBuilderDelegate(
                  (c, i) => _GridTile(item: entry.value[i], seed: i),
                  childCount: entry.value.length,
                ),
              ),
            ),
          ],
          if (list.loading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
        ],
      ),
    );
  }
}

class _GridTile extends ConsumerWidget {
  const _GridTile({required this.item, required this.seed});
  final MediaItem item;
  final int seed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectionProvider.select((s) => s.isSelected(item.key)));
    final resolving = ref.watch(selectionProvider.select((s) => s.resolving.contains(item.key)));
    return GestureDetector(
      onTap: () => ref.read(selectionProvider.notifier).toggle(item),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            FileThumb(
              category: item.category == MediaCategory.videos ? FileCategory.video : FileCategory.photo,
              mediaId: item.id,
              seed: seed,
              size: box.maxWidth,
              radius: 12,
            ),
            if (selected)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary, width: 3),
                    color: AppColors.primary.withValues(alpha: 0.12),
                  ),
                ),
              ),
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.primary : Colors.white.withValues(alpha: 0.35),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: resolving
                    ? const Padding(
                        padding: EdgeInsets.all(3),
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : selected
                    ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                    : null,
              ),
            ),
            if (item.category == MediaCategory.videos)
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 11),
                      Text(
                        Fmt.countdown(Duration(seconds: item.durationSec)),
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MusicList extends ConsumerWidget {
  const _MusicList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(mediaListProvider(MediaCategory.music));
    final query = ref.watch(mediaSearchProvider);
    final items = list.items.where((m) => matchesSearch(m.title, query)).toList();
    final selection = ref.watch(selectionProvider);
    final q = context.q;
    if (items.isEmpty) {
      return Center(
        child: list.loading
            ? const CircularProgressIndicator()
            : Text(
                query.isEmpty ? 'No music on this phone' : 'Nothing matches "$query"',
                style: AppText.body.copyWith(color: q.muted),
              ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      itemCount: items.length + 1,
      itemBuilder: (c, i) {
        if (i == 0) {
          return Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => ref.read(selectionProvider.notifier).selectAll(items),
              icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
              label: const Text('Select all'),
            ),
          );
        }
        final m = items[i - 1];
        final selected = selection.isSelected(m.key);
        return ListTile(
          contentPadding: EdgeInsets.zero,
          onTap: () => ref.read(selectionProvider.notifier).toggle(m),
          leading: FileThumb(category: FileCategory.music, seed: i, size: 44),
          title: Text(m.title.isEmpty ? 'Song' : m.title, style: AppText.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(Fmt.countdown(Duration(seconds: m.durationSec)), style: AppText.small.copyWith(color: q.muted)),
          trailing: Icon(
            selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            color: selected ? AppColors.primary : q.muted,
          ),
        );
      },
    );
  }
}

/// Files: a card per kind of file (each opens the system picker for that kind),
/// a whole folder, and the files picked so far.
class _FilesTab extends ConsumerWidget {
  const _FilesTab();

  static (IconData, Color) _look(FileKind k) => switch (k) {
    FileKind.documents => (Icons.description_rounded, const Color(0xFF3B82F6)),
    FileKind.ebooks => (Icons.menu_book_rounded, const Color(0xFF14B8A6)),
    FileKind.archives => (Icons.folder_zip_rounded, const Color(0xFFF59E0B)),
    FileKind.apks => (Icons.android_rounded, AppColors.green),
    FileKind.any => (Icons.folder_open_rounded, AppColors.purple),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = context.q;
    final query = ref.watch(mediaSearchProvider);
    final docs = ref
        .watch(selectionProvider)
        .files
        .entries
        .where((e) => e.value.mediaId == null && !e.key.startsWith('app:') && e.key != 'contacts')
        .map((e) => e.value)
        .where((f) => matchesSearch(f.relativePath ?? f.name, query))
        .toList();

    Widget card({
      required IconData icon,
      required Color color,
      required String title,
      required String hint,
      required VoidCallback onTap,
    }) => QCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: icon, color: color, size: 38),
          const SizedBox(height: 10),
          Text(title, style: AppText.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(hint, style: AppText.small.copyWith(color: q.muted), maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        GridView.extent(
          // 2 across on phones, more on tablets and in landscape.
          maxCrossAxisExtent: 280,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            for (final k in FileKind.values)
              card(
                icon: _look(k).$1,
                color: _look(k).$2,
                title: k.label,
                hint: k.hint,
                onTap: () async {
                  final n = await ref.read(selectionProvider.notifier).pickKind(k);
                  if (n > 0 && context.mounted) showSnack(context, 'Added ${Fmt.plural(n, 'file')}');
                },
              ),
            card(
              icon: Icons.drive_folder_upload_rounded,
              color: AppColors.primary,
              title: 'Whole folder',
              hint: 'Keeps its structure, names and dates',
              onTap: () async {
                final n = await ref.read(selectionProvider.notifier).pickFolder();
                if (n > 0 && context.mounted) showSnack(context, 'Added ${Fmt.plural(n, 'file')} with their folders');
              },
            ),
          ],
        ),
        if (docs.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Picked files', style: AppText.title.copyWith(color: q.muted)),
          const SizedBox(height: 4),
        ],
        for (final f in docs)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: FileThumb(category: f.category, seed: f.name.length, size: 44),
            title: Text(f.relativePath ?? f.name, style: AppText.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(Fmt.bytes(f.size), style: AppText.small.copyWith(color: q.muted)),
            trailing: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => ref.read(selectionProvider.notifier).remove(f.key),
            ),
          ),
      ],
    );
  }
}

/// Apps: installed apps in a grid, each sent as its APK files.
class _AppsTab extends ConsumerWidget {
  const _AppsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = context.q;
    final query = ref.watch(mediaSearchProvider);
    final apps = ref.watch(installedAppsProvider);
    ref.watch(selectionProvider);
    final sel = ref.read(selectionProvider.notifier);
    final list = (apps.value ?? const <AppEntry>[]).where((a) => matchesSearch(a.label, query)).toList();
    if (list.isEmpty) {
      return Center(
        child: apps.isLoading
            ? const CircularProgressIndicator()
            : Text(
                query.isEmpty ? 'No apps to send' : 'Nothing matches "$query"',
                style: AppText.body.copyWith(color: q.muted),
              ),
      );
    }
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          sliver: SliverToBoxAdapter(
            child: Text(
              'Apps are sent as install files (APK). Some apps from Play come in several parts; Quickie sends all of them in one folder.',
              style: AppText.small.copyWith(color: q.muted),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              // 4 across on phones, more on tablets and in landscape.
              maxCrossAxisExtent: 100,
              mainAxisSpacing: 6,
              crossAxisSpacing: 4,
              childAspectRatio: 0.72,
            ),
            delegate: SliverChildBuilderDelegate(
              (c, i) {
                final app = list[i];
                final selected = sel.isAppSelected(app);
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => sel.toggleApp(app),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: selected ? AppColors.primary.withValues(alpha: 0.10) : null,
                      border: Border.all(color: selected ? AppColors.primary : Colors.transparent, width: 2),
                    ),
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
                          child: Column(
                            children: [
                              _AppIcon(package: app.package, size: 48),
                              const SizedBox(height: 6),
                              Text(
                                app.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: AppText.tiny.copyWith(fontSize: 12, color: q.ink),
                              ),
                              Text(
                                Fmt.bytes(app.size),
                                style: AppText.tiny.copyWith(fontSize: 10.5, color: q.muted),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Icon(
                            selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: selected ? AppColors.primary : q.border,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              childCount: list.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _AppIcon extends ConsumerWidget {
  const _AppIcon({required this.package, required this.size});
  final String package;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(appIconProvider(package)).value;
    if (bytes == null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFF0EA5E9).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(size * 0.26),
        ),
        child: Icon(Icons.android_rounded, color: const Color(0xFF0EA5E9), size: size * 0.5),
      );
    }
    return Image.memory(bytes, width: size, height: size, gaplessPlayback: true);
  }
}

/// Contacts: tick contacts; they are sent together as one vCard (.vcf) file.
class _ContactsTab extends ConsumerWidget {
  const _ContactsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = context.q;
    final state = ref.watch(contactsProvider);
    final picked = ref.watch(contactPickProvider);
    final query = ref.watch(mediaSearchProvider);
    if (!state.allowed) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const IconTile(icon: Icons.contacts_rounded, color: Color(0xFF14B8A6), size: 64),
            const SizedBox(height: 16),
            const Text('Allow access to contacts', style: AppText.h3),
            const SizedBox(height: 8),
            Text(
              'Quickie reads your contacts only to show them here. The ones you tick are sent as one contact file, straight to the other phone.',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: q.muted),
            ),
            const SizedBox(height: 20),
            PillButton(
              label: 'Allow access',
              expand: false,
              onPressed: () => ref.read(contactsProvider.notifier).requestAccess(),
            ),
          ],
        ),
      );
    }
    final items = state.items.where((c) => matchesSearch('${c.name} ${c.phone ?? ''}', query)).toList();
    if (items.isEmpty) {
      return Center(
        child: state.loading
            ? const CircularProgressIndicator()
            : Text(
                query.isEmpty ? 'No contacts on this phone' : 'Nothing matches "$query"',
                style: AppText.body.copyWith(color: q.muted),
              ),
      );
    }
    final allPicked = items.every((c) => picked.contains(c.key));
    final pick = ref.read(contactPickProvider.notifier);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      itemCount: items.length + 1,
      itemBuilder: (c, i) {
        if (i == 0) {
          return Row(
            children: [
              Expanded(
                child: Text(
                  picked.isEmpty ? 'Sent as one contact file' : '${picked.length} ticked, sent as one contact file',
                  style: AppText.small.copyWith(color: q.muted),
                ),
              ),
              TextButton.icon(
                onPressed: () => pick.setAll(
                  allPicked ? picked.difference(items.map((e) => e.key).toSet()) : {...picked, ...items.map((e) => e.key)},
                ),
                icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                label: Text(allPicked ? 'Deselect all' : 'Select all'),
              ),
            ],
          );
        }
        final contact = items[i - 1];
        final selected = picked.contains(contact.key);
        final initial = contact.name.trim().isEmpty ? '#' : contact.name.trim()[0].toUpperCase();
        return ListTile(
          contentPadding: EdgeInsets.zero,
          onTap: () => pick.toggle(contact.key),
          leading: CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.thumbColors[contact.name.length % AppColors.thumbColors.length],
            child: Text(initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          title: Text(
            contact.name.isEmpty ? (contact.phone ?? 'No name') : contact.name,
            style: AppText.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: contact.phone == null
              ? null
              : Text(contact.phone!, style: AppText.small.copyWith(color: q.muted)),
          trailing: Icon(
            selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            color: selected ? AppColors.primary : q.muted,
          ),
        );
      },
    );
  }
}

class _NoAccess extends StatelessWidget {
  const _NoAccess({required this.onAllow});
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const IconTile(icon: Icons.photo_library_outlined, color: AppColors.green, size: 64),
          const SizedBox(height: 16),
          const Text('Allow access to photos', style: AppText.h3),
          const SizedBox(height: 8),
          Text(
            'Quickie only reads the photos and videos you pick to send.',
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: context.q.muted),
          ),
          const SizedBox(height: 20),
          PillButton(label: 'Allow access', expand: false, onPressed: onAllow),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.selection,
    required this.canSend,
    required this.onSend,
    required this.sending,
    required this.label,
  });

  final SelectionState selection;
  final bool canSend;
  final VoidCallback onSend;
  final bool sending;
  final String label;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final files = selection.list;
    return Container(
      decoration: BoxDecoration(
        color: q.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, -6)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              SizedBox(
                width: files.isEmpty ? 0 : 22.0 + 18 * (files.length.clamp(1, 3) - 1) + 22,
                height: 44,
                child: Stack(
                  children: [
                    for (var i = 0; i < files.length && i < 3; i++)
                      Positioned(
                        left: i * 18.0,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: q.surface, width: 2),
                          ),
                          child: FileThumb(
                            category: files[i].category,
                            mediaId: files[i].mediaId,
                            seed: i,
                            size: 40,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (files.isNotEmpty) const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selection.count == 0 ? 'Nothing selected' : '${selection.count} selected',
                      style: AppText.title,
                    ),
                    Text(
                      selection.resolving.isNotEmpty
                          ? 'Adding…'
                          : files.isEmpty && selection.hasText
                          ? 'A message'
                          : selection.hasText
                          ? '${Fmt.bytes(selection.totalBytes)} and a message'
                          : '${Fmt.bytes(selection.totalBytes)} in total',
                      style: AppText.small.copyWith(color: q.muted),
                    ),
                  ],
                ),
              ),
              PillButton(
                label: label,
                expand: false,
                height: 50,
                loading: sending,
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: canSend ? onSend : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Text: a note, a link or a Wi-Fi password, sent with (or instead of) files.
/// It travels inside the encrypted transfer and is never saved as a file.
class _TextTab extends ConsumerStatefulWidget {
  const _TextTab();

  @override
  ConsumerState<_TextTab> createState() => _TextTabState();
}

class _TextTabState extends ConsumerState<_TextTab> {
  late final TextEditingController _controller =
      TextEditingController(text: ref.read(selectionProvider).text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _set(String text) {
    ref.read(selectionProvider.notifier).setText(text);
    final capped = ref.read(selectionProvider).text;
    if (capped != _controller.text) {
      _controller.value = TextEditingValue(
        text: capped,
        selection: TextSelection.collapsed(offset: capped.length),
      );
    }
    setState(() {});
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final pasted = data?.text;
    if (!mounted) return;
    if (pasted == null || pasted.isEmpty) {
      showSnack(context, 'Nothing to paste');
      return;
    }
    final c = _controller;
    final sel = c.selection.isValid ? c.selection : TextSelection.collapsed(offset: c.text.length);
    final text = c.text.replaceRange(sel.start, sel.end, pasted);
    c.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: sel.start + pasted.length));
    _set(text);
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final empty = _controller.text.isEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        TextField(
          controller: _controller,
          onChanged: _set,
          minLines: 6,
          maxLines: 12,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(fontFeatures: messageFontFeatures),
          decoration: const InputDecoration(
            hintText: 'Type or paste a message, a link or a Wi-Fi password',
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _paste,
              icon: const Icon(Icons.content_paste_rounded, size: 18),
              label: const Text('Paste'),
            ),
            const SizedBox(width: 8),
            if (!empty)
              TextButton.icon(
                onPressed: () {
                  _controller.clear();
                  _set('');
                },
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('Clear'),
              ),
            const Spacer(),
            Text(
              '${_controller.text.length} / $maxMessageLength',
              style: AppText.tiny.copyWith(color: q.muted),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline_rounded, size: 16, color: q.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Sent end-to-end encrypted, with any files you picked. '
                'The other phone can copy it or open a link with one tap.',
                style: AppText.small.copyWith(color: q.muted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
