import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../../../../core/di/injection.dart';
import '../../../../core/entities/picked_file.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/platform/platform_bridge.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../providers/media_providers.dart';
import '../widgets/file_thumb.dart';

/// Files tab → Phone storage: every folder on the phone (and SD card), like a
/// file manager. Tick files or whole folders; folders keep their structure.
class StorageBrowserScreen extends ConsumerStatefulWidget {
  const StorageBrowserScreen({super.key});

  @override
  ConsumerState<StorageBrowserScreen> createState() => _StorageBrowserScreenState();
}

class _StorageBrowserScreenState extends ConsumerState<StorageBrowserScreen> with WidgetsBindingObserver {
  final _bridge = sl<PlatformBridge>();

  bool? _access;
  List<({String path, bool removable})> _roots = const [];
  String? _root;
  String? _dir;
  List<FileSystemEntity> _entries = const [];
  bool _loading = false;
  bool _adding = false;

  /// Ticked paths: files, and folders sent whole.
  final Map<String, bool> _picked = {}; // path -> isFolder

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAccess();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Back from Settings → All files access: look again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _access != true) _checkAccess();
  }

  Future<void> _checkAccess() async {
    var ok = await _bridge.allFilesAccess().catchError((_) => false);
    // Android 10 and older: the ordinary storage permission.
    ok ??= await ph.Permission.storage.isGranted;
    if (!mounted) return;
    setState(() => _access = ok);
    if (ok == true && _roots.isEmpty) {
      final roots = await _bridge.storageRoots().catchError((_) => <({String path, bool removable})>[]);
      if (!mounted || roots.isEmpty) return;
      _roots = roots;
      await _open(roots.first.path, root: roots.first.path);
    }
  }

  Future<void> _allow() async {
    final full = await _bridge.allFilesAccess().catchError((_) => false);
    if (full == null) {
      final s = await ph.Permission.storage.request();
      if (s.isPermanentlyDenied) await ph.openAppSettings();
      await _checkAccess();
    } else {
      await _bridge.requestAllFilesAccess();
    }
  }

  Future<void> _open(String dir, {String? root}) async {
    setState(() {
      _loading = true;
      _dir = dir;
      if (root != null) _root = root;
    });
    List<FileSystemEntity> list;
    try {
      list = await Directory(dir).list(followLinks: false).where((e) => !_name(e.path).startsWith('.')).toList();
    } catch (_) {
      list = [];
    }
    list.sort((a, b) {
      final ad = a is Directory, bd = b is Directory;
      if (ad != bd) return ad ? -1 : 1;
      return _name(a.path).toLowerCase().compareTo(_name(b.path).toLowerCase());
    });
    if (!mounted || _dir != dir) return;
    setState(() {
      _entries = list;
      _loading = false;
    });
  }

  static String _name(String path) => path.substring(path.lastIndexOf('/') + 1);

  bool get _atRoot => _dir == null || _dir == _root;

  void _up() {
    final d = _dir;
    if (d == null || _atRoot) return;
    _open(d.substring(0, d.lastIndexOf('/')));
  }

  void _toggle(FileSystemEntity e) {
    setState(() {
      if (_picked.remove(e.path) == null) _picked[e.path] = e is Directory;
    });
  }

  PickedFile _file(File f, String relativePath) {
    final stat = f.statSync();
    return PickedFile(
      key: 'path:${f.path}',
      name: _name(f.path),
      path: f.path,
      size: stat.size,
      modified: stat.modified,
      category: categoryForName(f.path),
      relativePath: relativePath,
    );
  }

  /// Every picked file, and every file under a picked folder (hidden ones
  /// left out), each with its path inside that folder.
  Future<List<PickedFile>> _collect() async {
    final out = <PickedFile>[];
    for (final e in _picked.entries) {
      if (!e.value) {
        final f = File(e.key);
        if (f.existsSync()) out.add(_file(f, _name(e.key)));
        continue;
      }
      final base = e.key.substring(0, e.key.lastIndexOf('/') + 1);
      await for (final x in Directory(e.key).list(recursive: true, followLinks: false).handleError((_) {})) {
        if (x is! File) continue;
        final rel = x.path.substring(base.length);
        if (rel.split('/').any((part) => part.startsWith('.'))) continue;
        out.add(_file(x, rel));
      }
    }
    return out;
  }

  Future<void> _add() async {
    setState(() => _adding = true);
    final files = await _collect();
    if (!mounted) return;
    ref.read(selectionProvider.notifier).addFiles(files);
    showSnack(context, tr.addedFiles(files.length));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final access = _access;
    return PopScope(
      canPop: _atRoot,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _up();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              QTopBar(
                title: tr.phoneStorage,
                onBack: () => _atRoot ? context.pop() : _up(),
              ),
              if (access == null)
                const Expanded(child: Center(child: CircularProgressIndicator()))
              else if (!access)
                Expanded(child: _Gate(onAllow: _allow))
              else ...[
                if (_roots.length > 1)
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        for (final r in _roots)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(r.removable ? tr.saveSdCard : tr.internalStorage),
                              selected: _root == r.path,
                              onSelected: (_) => _open(r.path, root: r.path),
                            ),
                          ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _atRoot ? '/' : _dir!.substring(_root!.length),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.small.copyWith(color: q.muted),
                    ),
                  ),
                ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _entries.isEmpty
                      ? Center(child: Text(tr.folderEmpty, style: AppText.body.copyWith(color: q.muted)))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          itemCount: _entries.length,
                          itemBuilder: (c, i) => _row(_entries[i]),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: PillButton(
                    label: _picked.isEmpty ? tr.nothingSelected : tr.addSelected(_picked.length),
                    loading: _adding,
                    onPressed: _picked.isEmpty || _adding ? null : _add,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(FileSystemEntity e) {
    final q = context.q;
    final isDir = e is Directory;
    final name = _name(e.path);
    final checked = _picked.containsKey(e.path);
    int? size;
    if (!isDir) {
      try {
        size = (e as File).lengthSync();
      } catch (_) {}
    }
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: isDir
          ? const IconTile(icon: Icons.folder_rounded, color: Color(0xFFF59E0B), size: 40)
          : FileThumb(category: categoryForName(name), path: e.path, seed: name.length, size: 40),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.title.copyWith(fontSize: 14)),
      subtitle: size == null ? null : Text(Fmt.bytes(size), style: AppText.small.copyWith(color: q.muted)),
      trailing: Checkbox(value: checked, onChanged: (_) => _toggle(e)),
      onTap: isDir ? () => _open(e.path) : () => _toggle(e),
    );
  }
}

class _Gate extends StatelessWidget {
  const _Gate({required this.onAllow});
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const IconTile(icon: Icons.sd_storage_rounded, color: AppColors.primary, size: 64),
          const SizedBox(height: 16),
          Text(tr.allowAllFilesTitle, style: AppText.h3, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            tr.allowAllFilesExplain,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: context.q.muted),
          ),
          const SizedBox(height: 20),
          PillButton(label: tr.allowAccess, expand: false, onPressed: onAllow),
        ],
      ),
    );
  }
}
