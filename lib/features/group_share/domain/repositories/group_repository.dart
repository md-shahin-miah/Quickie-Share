import '../../../../core/entities/picked_file.dart';
import '../../../transfer/domain/entities/nearby_device.dart';
import '../../../transfer/domain/entities/pairing.dart';
import '../entities/group_state.dart';

abstract interface class GroupRepository {
  // Hosting
  Future<GroupHostState> host();
  Stream<GroupHostState> watchHost();
  Future<GroupHostState> startDirectLink();
  Future<List<String>> sendToAll(List<PickedFile> files);
  Future<void> stopHosting();

  // Joining
  /// Connects to a group; returns the host's name.
  Future<String> join({PeerQr? qr, String? code, NearbyDevice? device});

  /// Completes with the transfer id when the host starts sending, or null if
  /// the host closed the group.
  Future<String?> waitForTransfer();
  Future<void> leave();
}
