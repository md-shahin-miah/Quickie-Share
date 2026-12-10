import '../../../../core/entities/picked_file.dart';
import '../entities/web_share_state.dart';
import '../repositories/web_share_repository.dart';

/// Browser transfer: the phone serves a page any browser can open.
class BrowserShare {
  const BrowserShare(this._repo);
  final WebShareRepository _repo;
  Future<WebShareState> start() => _repo.start();
  Stream<WebShareState> watch() => _repo.watch();
  void offer(List<PickedFile> files) => _repo.offer(files);
  Future<WebShareState> startDirectLink() => _repo.startDirectLink();
  Future<void> stop() => _repo.stop();
}
