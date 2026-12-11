import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/entities/picked_file.dart';
import '../../../../core/platform/platform_bridge.dart';

/// Where received files can be saved (Settings → Save location).
enum SaveLocation { download, documents, sdcard }

/// Decides where received files go: the folder chosen in Settings
/// (Download/Quickie by default) when the phone lets us write there,
/// otherwise Download/Quickie, then this app's own external folder.
class SaveLocationDataSource {
  SaveLocationDataSource(this._bridge, this._prefs);
  final PlatformBridge _bridge;
  final SharedPreferences _prefs;
  String? _cached;

  static const _key = 'settings.saveLocation';

  SaveLocation get choice =>
      SaveLocation.values.asNameMap()[_prefs.getString(_key)] ?? SaveLocation.download;

  Future<void> setChoice(SaveLocation c) async {
    await _prefs.setString(_key, c.name);
    _cached = null;
  }

  /// The folders this phone offers right now (an SD card only when one is in).
  Future<Map<SaveLocation, String>> options() async {
    final dirs = await _bridge.saveDirs().catchError((_) => <String, String?>{});
    return {
      for (final c in SaveLocation.values)
        if (dirs[c.name] != null) c: dirs[c.name]!,
    };
  }

  Future<String> root() async {
    final cached = _cached;
    if (cached != null && await _writable(cached)) return cached;
    // Tried in order; the fallbacks are only looked up if needed.
    final candidates = <Future<String?> Function()>[
      () async => (await options())[choice],
      _bridge.publicSaveDir,
      () async {
        if (!Platform.isAndroid) return null;
        final ext = await getExternalStorageDirectory();
        return ext == null ? null : '${ext.path}/Quickie';
      },
    ];
    for (final next in candidates) {
      final c = await next().catchError((_) => null);
      if (c != null && await _writable(c)) return _cached = c;
    }
    final docs = await getApplicationDocumentsDirectory();
    return _cached = '${docs.path}${Platform.pathSeparator}Quickie';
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
