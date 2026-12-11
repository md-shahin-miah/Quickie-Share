import 'dart:typed_data';

import '../../../../core/entities/picked_file.dart';
import '../entities/media_item.dart';
import '../entities/send_sources.dart';

abstract interface class MediaRepository {
  Future<MediaCounts> counts();

  /// Newest first.
  Future<List<MediaItem>> page(MediaCategory category, int page, {int size});
  Future<Uint8List?> thumbnail(String mediaId, {int size});

  /// Resolves a library item to a readable file.
  Future<PickedFile?> resolve(MediaItem item);

  /// Opens the system document picker, narrowed to [mimes] when given.
  Future<List<PickedFile>> pickDocuments({List<String> mimes});

  /// Installed apps, by name.
  Future<List<AppEntry>> apps();
  Future<Uint8List?> appIcon(String package);

  /// The app's APK files, ready to send (split apps keep them in one folder).
  List<PickedFile> appFiles(AppEntry app);

  /// Contacts by name, or null without contacts permission.
  Future<List<ContactEntry>?> contacts();
  Future<bool> requestContactsAccess();

  /// The given contacts as one .vcf file to send.
  Future<PickedFile?> exportContacts(List<String> keys);

  /// Opens the system folder picker; files keep their paths in the folder.
  Future<List<PickedFile>> pickFolder();

  /// Files shared to Quickie from another app, if any are waiting.
  Future<List<PickedFile>> takeSharedFiles();
  Future<String?> takeSharedText();
  Stream<void> get sharedFilesArrived;
}
