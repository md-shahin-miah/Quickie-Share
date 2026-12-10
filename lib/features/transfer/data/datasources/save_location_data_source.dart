import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../../core/entities/picked_file.dart';
import '../../../../core/platform/platform_bridge.dart';

/// Decides where received files go: Download/Quickie when the phone lets us
/// write there (visible in the gallery and file manager), otherwise this
/// app's own external folder.
class SaveLocationDataSource {
  SaveLocationDataSource(this._bridge);
  final PlatformBridge _bridge;
  String? _cached;

  Future<String> root() async {
    final cached = _cached;
    if (cached != null && await _writable(cached)) return cached;
    final candidates = <String>[];
    final public = await _bridge.publicSaveDir();
    if (public != null) candidates.add(public);
    if (Platform.isAndroid) {
      final ext = await getExternalStorageDirectory();
      if (ext != null) candidates.add('${ext.path}/Quickie');
    }
    final docs = await getApplicationDocumentsDirectory();
    candidates.add('${docs.path}${Platform.pathSeparator}Quickie');
    for (final c in candidates) {
      if (await _writable(c)) return _cached = c;
    }
    return _cached = candidates.last;
  }

  Future<bool> _writable(String dir) async {
    try {
      final d = Directory(dir);
      await d.create(recursive: true);
      final probe = File('${d.path}${Platform.pathSeparator}.quickie-probe');
      await probe.writeAsString('ok');
      await probe.delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  static String? subfolderFor(String name) => switch (categoryForName(name)) {
    FileCategory.photo => 'Photos',
    FileCategory.video => 'Videos',
    FileCategory.music => 'Music',
    FileCategory.document => 'Files',
    FileCategory.other => 'Files',
  };

  Future<int?> freeSpace() async {
    try {
      return await _bridge.freeSpace(await root());
    } catch (_) {
      return null;
    }
  }
}
