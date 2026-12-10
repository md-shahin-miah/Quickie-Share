import '../../../../core/entities/picked_file.dart';
import '../../../../core/error/failure.dart';
import '../../../transfer/domain/entities/nearby_device.dart';
import '../../../transfer/domain/entities/pairing.dart';
import '../entities/group_state.dart';
import '../repositories/group_repository.dart';

class HostGroup {
  const HostGroup(this._repo);
  final GroupRepository _repo;
  Future<GroupHostState> call() => _repo.host();
  Stream<GroupHostState> watch() => _repo.watchHost();
  Future<GroupHostState> startDirectLink() => _repo.startDirectLink();
  Future<void> stop() => _repo.stopHosting();
}

class SendToGroup {
  const SendToGroup(this._repo);
  final GroupRepository _repo;
  Future<Result<List<String>>> call(List<PickedFile> files) async {
    if (files.isEmpty) return const Err(Failure('Pick at least one file'));
    final ids = await _repo.sendToAll(files);
    if (ids.isEmpty) return const Err(Failure('Nobody has joined yet'));
    return Ok(ids);
  }
}

class JoinGroup {
  const JoinGroup(this._repo);
  final GroupRepository _repo;

  Future<Result<String>> call({
    PeerQr? qr,
    String? code,
    NearbyDevice? device,
  }) async {
    try {
      return Ok(await _repo.join(qr: qr, code: code, device: device));
    } catch (e) {
      return Err(Failure('Could not join the group: $e'));
    }
  }

  Future<String?> waitForTransfer() => _repo.waitForTransfer();
  Future<void> leave() => _repo.leave();
}
