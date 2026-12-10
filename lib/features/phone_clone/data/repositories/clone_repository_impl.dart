import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../../../../core/entities/picked_file.dart';
import '../../../../core/platform/document_mapper.dart';
import '../../../../core/platform/platform_bridge.dart';
import '../../domain/entities/clone.dart';
import '../../domain/repositories/clone_repository.dart';

class CloneRepositoryImpl implements CloneRepository {
  CloneRepositoryImpl(this._bridge);
  final PlatformBridge _bridge;

  @override
  Future<CloneInventory> inventory() async {
    final stats = await _bridge.mediaStats();
    MediaTotals t(String k) => MediaTotals(stats[k]?.count ?? 0, stats[k]?.bytes ?? 0);
    final contactsAllowed = await ph.Permission.contacts.isGranted;
    final apps = await _bridge.installedApps();
    return CloneInventory(
      photos: t('images'),
      videos: t('video'),
      music: t('audio'),
      contacts: contactsAllowed ? await _bridge.contactCount() : null,
      apps: apps.length,
    );
  }

  @override
  Future<bool> requestContactsAccess() async =>
      (await ph.Permission.contacts.request()).isGranted;

  @override
  Future<List<PickedFile>> collect(
    Set<CloneCategory> categories, {
    List<PickedFile> documents = const [],
  }) async {
    final out = <PickedFile>[];
    Future<void> media(String kind) async {
      for (final d in await _bridge.mediaFiles(kind)) {
        out.add(pickedFromDocument(d));
      }
    }

    if (categories.contains(CloneCategory.photos)) await media('images');
    if (categories.contains(CloneCategory.videos)) await media('video');
    if (categories.contains(CloneCategory.music)) await media('audio');
    if (categories.contains(CloneCategory.documents)) out.addAll(documents);

    if (categories.contains(CloneCategory.contacts) &&
        await ph.Permission.contacts.isGranted) {
      final exported = await _bridge.exportContacts();
      if (exported != null && exported.$2 > 0) {
        out.add(_local(exported.$1, CloneFiles.contacts));
      }
    }
    if (categories.contains(CloneCategory.apps)) {
      final apps = await _bridge.installedApps();
      if (apps.isNotEmpty) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}${Platform.pathSeparator}${CloneFiles.apps}');
        await file.writeAsString(
          jsonEncode({
            'quickieApps': 1,
            'apps': [
              for (final a in apps) {'package': a.$1, 'label': a.$2},
            ],
          }),
        );
        out.add(_local(file.path, CloneFiles.apps));
      }
    }
    return out;
  }

  PickedFile _local(String path, String name) {
    final f = File(path);
    return PickedFile(
      key: 'path:$path',
      name: name,
      path: path,
      size: f.lengthSync(),
      modified: f.lastModifiedSync(),
      category: FileCategory.document,
    );
  }

  @override
  Future<List<AppEntry>> readAppsList(String path) async {
    try {
      final j = jsonDecode(await File(path).readAsString()) as Map<String, dynamic>;
      return [
        for (final a in (j['apps'] as List).cast<Map<String, dynamic>>())
          if (RegExp(r'^[A-Za-z0-9_.]{3,200}$').hasMatch(a['package'] as String))
            AppEntry(package: a['package'] as String, label: a['label'] as String? ?? a['package'] as String),
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<bool> isInstalled(String package) => _bridge.isInstalled(package);

  @override
  Future<void> openStoreListing(String package) => _bridge.openPlayStore(package);
}
