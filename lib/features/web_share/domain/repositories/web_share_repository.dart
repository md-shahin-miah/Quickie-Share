import '../../../../core/entities/picked_file.dart';
import '../entities/web_share_state.dart';

abstract interface class WebShareRepository {
  Future<WebShareState> start();
  Stream<WebShareState> watch();
  void offer(List<PickedFile> files);
  Future<WebShareState> startDirectLink();
  Future<void> stop();
}
