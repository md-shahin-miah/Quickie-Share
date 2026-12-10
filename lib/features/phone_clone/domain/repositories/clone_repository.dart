import '../../../../core/entities/picked_file.dart';
import '../entities/clone.dart';

abstract interface class CloneRepository {
  Future<CloneInventory> inventory();

  /// Asks for contacts access; true when granted.
  Future<bool> requestContactsAccess();

  /// Builds the list of files to send for [categories]: media with their
  /// original folders, a contacts vCard, the apps list and picked documents.
  Future<List<PickedFile>> collect(
    Set<CloneCategory> categories, {
    List<PickedFile> documents,
  });

  Future<List<AppEntry>> readAppsList(String path);
  Future<bool> isInstalled(String package);
  Future<void> openStoreListing(String package);
}
