import 'dart:io';
import 'dart:typed_data';

import 'package:photo_manager/photo_manager.dart';

/// Talks to the system media library (photo_manager).
class MediaLibraryDataSource {
  final Map<String, AssetEntity> _cache = {};

  Future<bool> hasAccess() async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;
    final s = await PhotoManager.getPermissionState(
      requestOption: const PermissionRequestOption(),
    );
    return s.hasAccess;
  }

  Future<int> count(RequestType type) async {
    if (!await hasAccess()) return 0;
    return PhotoManager.getAssetCount(type: type);
  }

  Future<List<AssetEntity>> page(RequestType type, int page, int size) async {
    if (!await hasAccess()) return const [];
    final list = await PhotoManager.getAssetListPaged(
      page: page,
      pageCount: size,
      type: type,
      filterOption: FilterOptionGroup(
        orders: [const OrderOption(type: OrderOptionType.createDate, asc: false)],
      ),
    );
    for (final e in list) {
      _cache[e.id] = e;
    }
    return list;
  }

  Future<AssetEntity?> entity(String id) async =>
      _cache[id] ?? await AssetEntity.fromId(id);

  Future<Uint8List?> thumbnail(String id, int size) async {
    final e = await entity(id);
    if (e == null) return null;
    if (e.type == AssetType.audio) return null;
    return e.thumbnailDataWithSize(ThumbnailSize.square(size), quality: 80);
  }

  Future<File?> file(String id) async {
    final e = await entity(id);
    return e?.originFile;
  }
}
