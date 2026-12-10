import '../../../../core/entities/picked_file.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/clone.dart';
import '../repositories/clone_repository.dart';

class GetCloneInventory implements UseCase<CloneInventory, NoParams> {
  const GetCloneInventory(this._repo);
  final CloneRepository _repo;
  @override
  Future<CloneInventory> call(NoParams params) => _repo.inventory();
}

class RequestContactsAccess implements UseCase<bool, NoParams> {
  const RequestContactsAccess(this._repo);
  final CloneRepository _repo;
  @override
  Future<bool> call(NoParams params) => _repo.requestContactsAccess();
}

class PrepareCloneParams {
  const PrepareCloneParams(this.categories, {this.documents = const []});
  final Set<CloneCategory> categories;
  final List<PickedFile> documents;
}

class PrepareClone implements UseCase<List<PickedFile>, PrepareCloneParams> {
  const PrepareClone(this._repo);
  final CloneRepository _repo;
  @override
  Future<List<PickedFile>> call(PrepareCloneParams p) =>
      _repo.collect(p.categories, documents: p.documents);
}

/// Total bytes and a time estimate for the chosen categories.
class EstimateClone {
  const EstimateClone();

  (int bytes, Duration time) call(
    CloneInventory inv,
    Set<CloneCategory> categories, {
    int documentBytes = 0,
  }) {
    var bytes = 0;
    if (categories.contains(CloneCategory.photos)) bytes += inv.photos.bytes;
    if (categories.contains(CloneCategory.videos)) bytes += inv.videos.bytes;
    if (categories.contains(CloneCategory.music)) bytes += inv.music.bytes;
    if (categories.contains(CloneCategory.documents)) bytes += documentBytes;
    // Contacts and the app list are a few kilobytes.
    final seconds = (bytes / kEstimateBytesPerSecond).ceil();
    return (bytes, Duration(seconds: seconds));
  }
}

class AppsRestore {
  const AppsRestore(this._repo);
  final CloneRepository _repo;
  Future<List<AppEntry>> read(String path) => _repo.readAppsList(path);
  Future<bool> isInstalled(String package) => _repo.isInstalled(package);
  Future<void> open(String package) => _repo.openStoreListing(package);
}
