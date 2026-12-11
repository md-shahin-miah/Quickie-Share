import 'dart:typed_data';

import '../../../../core/entities/picked_file.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/media_item.dart';
import '../entities/send_sources.dart';
import '../repositories/media_repository.dart';

class GetMediaCounts implements UseCase<MediaCounts, NoParams> {
  const GetMediaCounts(this._repo);
  final MediaRepository _repo;
  @override
  Future<MediaCounts> call(NoParams params) => _repo.counts();
}

class LoadMediaPageParams {
  const LoadMediaPageParams(this.category, this.page, {this.size = 90});
  final MediaCategory category;
  final int page;
  final int size;
}

class LoadMediaPage implements UseCase<List<MediaItem>, LoadMediaPageParams> {
  const LoadMediaPage(this._repo);
  final MediaRepository _repo;
  @override
  Future<List<MediaItem>> call(LoadMediaPageParams p) =>
      _repo.page(p.category, p.page, size: p.size);
}

class LoadThumbnail implements UseCase<Uint8List?, String> {
  const LoadThumbnail(this._repo);
  final MediaRepository _repo;
  @override
  Future<Uint8List?> call(String mediaId) => _repo.thumbnail(mediaId);
}

class ResolveMediaItem implements UseCase<PickedFile?, MediaItem> {
  const ResolveMediaItem(this._repo);
  final MediaRepository _repo;
  @override
  Future<PickedFile?> call(MediaItem item) => _repo.resolve(item);
}

class PickDocuments implements UseCase<List<PickedFile>, NoParams> {
  const PickDocuments(this._repo);
  final MediaRepository _repo;
  @override
  Future<List<PickedFile>> call(NoParams params) => _repo.pickDocuments();
  Future<List<PickedFile>> ofKind(FileKind kind) => _repo.pickDocuments(mimes: kind.mimes);
  Future<List<PickedFile>> folder() => _repo.pickFolder();
}

/// The Send screen's Apps tab: installed apps, sent as their APK files.
class SendApps {
  const SendApps(this._repo);
  final MediaRepository _repo;
  Future<List<AppEntry>> list() => _repo.apps();
  Future<Uint8List?> icon(String package) => _repo.appIcon(package);
  List<PickedFile> files(AppEntry app) => _repo.appFiles(app);
}

/// The Send screen's Contacts tab: picked contacts, sent as one vCard.
class SendContacts {
  const SendContacts(this._repo);
  final MediaRepository _repo;

  /// Null without contacts permission.
  Future<List<ContactEntry>?> list() => _repo.contacts();
  Future<bool> requestAccess() => _repo.requestContactsAccess();
  Future<PickedFile?> export(List<String> keys) => _repo.exportContacts(keys);
}

/// "Share → Quickie" from another app.
class TakeSharedFiles implements UseCase<List<PickedFile>, NoParams> {
  const TakeSharedFiles(this._repo);
  final MediaRepository _repo;
  @override
  Future<List<PickedFile>> call(NoParams params) => _repo.takeSharedFiles();

  /// A link or note shared from another app, sent as a message.
  Future<String?> text() => _repo.takeSharedText();
  Stream<void> get arrivals => _repo.sharedFilesArrived;
}
