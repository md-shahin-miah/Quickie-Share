import 'dart:io';
import 'dart:typed_data';

import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/entities/picked_file.dart';
import '../../../../core/platform/platform_bridge.dart';
import '../../../../core/platform/document_mapper.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/send_sources.dart';
import '../../domain/repositories/media_repository.dart';
import '../datasources/media_library_data_source.dart';

class MediaRepositoryImpl implements MediaRepository {
  MediaRepositoryImpl(this._source, this._bridge);
  final MediaLibraryDataSource _source;
  final PlatformBridge _bridge;

  static RequestType _type(MediaCategory c) => switch (c) {
    MediaCategory.photos => RequestType.image,
    MediaCategory.videos => RequestType.video,
    MediaCategory.music => RequestType.audio,
    MediaCategory.files => RequestType.common,
  };

  @override
  Future<MediaCounts> counts() async {
    final access = await _source.hasAccess();
    if (!access) return const MediaCounts({}, hasAccess: false);
    final results = await Future.wait([
      _source.count(RequestType.image),
      _source.count(RequestType.video),
      _source.count(RequestType.audio).catchError((_) => 0),
    ]);
    return MediaCounts({
      MediaCategory.photos: results[0],
      MediaCategory.videos: results[1],
      MediaCategory.music: results[2],
    }, hasAccess: true);
  }

  @override
  Future<List<MediaItem>> page(
    MediaCategory category,
    int page, {
    int size = 90,
  }) async {
    if (category == MediaCategory.files) return const [];
    try {
      final list = await _source.page(_type(category), page, size);
      return [
        for (final e in list)
          MediaItem(
            id: e.id,
            category: category,
            createdAt: e.createDateTime,
            title: e.title ?? '',
            durationSec: e.duration,
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<Uint8List?> thumbnail(String mediaId, {int size = 240}) async {
    try {
      return await _source.thumbnail(mediaId, size);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<PickedFile?> resolve(MediaItem item) async {
    final file = await _source.file(item.id);
    if (file == null || !await file.exists()) return null;
    final stat = await file.stat();
    final name = file.uri.pathSegments.last;
    return PickedFile(
      key: item.key,
      name: name,
      path: file.path,
      size: stat.size,
      modified: stat.modified,
      category: switch (item.category) {
        MediaCategory.photos => FileCategory.photo,
        MediaCategory.videos => FileCategory.video,
        MediaCategory.music => FileCategory.music,
        MediaCategory.files => categoryForName(name),
      },
      mediaId: item.id,
      durationSec: item.durationSec,
    );
  }

  @override
  Future<List<PickedFile>> pickDocuments({List<String> mimes = const []}) async => [
    for (final d in await _bridge.pickDocuments(mimes: mimes.isEmpty ? null : mimes))
      pickedFromDocument(d),
  ];

  @override
  Future<List<AppEntry>> apps() async {
    try {
      final list = await _bridge.appPackages();
      return [
        for (final a in list)
          AppEntry(package: a.package, label: a.label, version: a.version, apks: a.apks, size: a.size),
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<Uint8List?> appIcon(String package) async {
    try {
      return await _bridge.appIcon(package);
    } catch (_) {
      return null;
    }
  }

  static String _safeName(String s) {
    final cleaned = s.replaceAll(RegExp(r'[\\/:*?"<>|]'), ' ').trim();
    return cleaned.isEmpty ? 'App' : cleaned;
  }

  @override
  List<PickedFile> appFiles(AppEntry app) {
    final name = _safeName(app.label);
    final out = <PickedFile>[];
    for (var i = 0; i < app.apks.length; i++) {
      final path = app.apks[i];
      final file = File(path);
      final size = file.existsSync() ? file.lengthSync() : 0;
      // One APK: "WhatsApp.apk". Split app: "WhatsApp/base.apk", "WhatsApp/split_config.arm64_v8a.apk"...
      final fileName = app.isSplit ? path.split('/').last : '$name.apk';
      out.add(
        PickedFile(
          key: '${app.key}#$i',
          name: fileName,
          path: path,
          size: size,
          category: FileCategory.document,
          relativePath: app.isSplit ? '$name/$fileName' : fileName,
        ),
      );
    }
    return out;
  }

  @override
  Future<List<ContactEntry>?> contacts() async {
    try {
      if (!await ph.Permission.contacts.isGranted) return null;
      final list = await _bridge.contactList();
      return [for (final c in list) ContactEntry(key: c.key, name: c.name, phone: c.phone)];
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> requestContactsAccess() async =>
      (await ph.Permission.contacts.request()).isGranted;

  @override
  Future<PickedFile?> exportContacts(List<String> keys) async {
    if (keys.isEmpty) return null;
    final r = await _bridge.exportContacts(keys: keys);
    if (r == null || r.$2 == 0) return null;
    final file = File(r.$1);
    return PickedFile(
      key: 'contacts',
      name: file.uri.pathSegments.last,
      path: file.path,
      size: await file.length(),
      modified: DateTime.now(),
      category: FileCategory.document,
    );
  }

  @override
  Future<List<PickedFile>> pickFolder() async =>
      [for (final d in await _bridge.pickFolder()) pickedFromDocument(d)];

  @override
  Future<List<PickedFile>> takeSharedFiles() async =>
      [for (final d in await _bridge.takeSharedFiles()) pickedFromDocument(d)];

  @override
  Future<String?> takeSharedText() => _bridge.takeSharedText();

  @override
  Stream<void> get sharedFilesArrived => _bridge.sharedFilesArrived;
}
