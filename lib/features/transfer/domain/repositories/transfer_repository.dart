import '../../../../core/entities/picked_file.dart';
import '../entities/nearby_device.dart';
import '../entities/pairing.dart';
import '../entities/transfer_view.dart';

abstract interface class DiscoveryRepository {
  List<NearbyDevice> get current;
  Stream<List<NearbyDevice>> watch();

  /// Ask every device nearby to announce itself now.
  void refresh();

  /// Finds the device showing [code], waiting up to [timeout].
  Future<NearbyDevice?> findByCode(String code, {Duration timeout});

  /// Finds a device by its id on the network or over Bluetooth.
  Future<NearbyDevice?> findById(String id, {Duration timeout});

  /// Bluetooth scanning, while a screen that lists phones is open.
  Future<void> startScanning();
  Future<void> stopScanning();
}

abstract interface class TransferRepository {
  /// Starts the background pieces (receive server, discovery). Idempotent.
  Future<void> start();

  List<TransferView> get current;
  Stream<List<TransferView>> watch();

  /// Each transfer once, when it finishes.
  Stream<TransferView> get finished;

  Stream<IncomingOffer> get incomingOffers;

  /// Ids of offers withdrawn by the sender before the user answered.
  Stream<String> get withdrawnOffers;

  void respond(String offerId, {required bool accept, bool trust = false});

  /// Creates the transfer at once (status "connecting") and returns its id.
  /// Starts sending [files] and, if given, the message [text].
  Future<String> send(SendTarget target, List<PickedFile> files, {String? text});

  void pause(String id);
  void resume(String id);
  void cancel(String id);
  void retry(String id);

  /// Makes this phone visible to everyone nearby for a while.
  Future<ReceiveInfo> enterReceiveMode();
  void leaveReceiveMode();

  /// New QR details, e.g. after a direct link started on request.
  Stream<ReceiveInfo> watchReceiveInfo();

  /// Starts a local-only hotspot so a phone with no shared Wi-Fi can join.
  Future<ReceiveInfo> startDirectLink();

  /// Tries to open Receive's hotspot again (after the user turned Location
  /// on, say); the result carries the problem if it still cannot.
  Future<ReceiveInfo> retryHotspot();
  Future<void> stopDirectLink();

  /// Parses a scanned QR code; null if it is not a Quickie code.
  PeerQr? parseQr(String raw);

  /// Where received files are saved.
  Future<String> saveRoot();
}
