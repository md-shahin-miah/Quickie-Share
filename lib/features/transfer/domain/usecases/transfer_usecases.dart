import '../../../../core/entities/picked_file.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/nearby_device.dart';
import '../entities/pairing.dart';
import '../entities/transfer_view.dart';
import '../repositories/transfer_repository.dart';

class StartTransferServices implements UseCase<void, NoParams> {
  const StartTransferServices(this._repo);
  final TransferRepository _repo;
  @override
  Future<void> call(NoParams params) => _repo.start();
}

class WatchTransfers implements StreamUseCase<List<TransferView>, NoParams> {
  const WatchTransfers(this._repo);
  final TransferRepository _repo;
  @override
  Stream<List<TransferView>> call(NoParams params) => _repo.watch();
  List<TransferView> get current => _repo.current;
}

class WatchNearbyDevices implements StreamUseCase<List<NearbyDevice>, NoParams> {
  const WatchNearbyDevices(this._repo);
  final DiscoveryRepository _repo;
  @override
  Stream<List<NearbyDevice>> call(NoParams params) => _repo.watch();
  List<NearbyDevice> get current => _repo.current;
  void refresh() => _repo.refresh();
  Future<void> startScanning() => _repo.startScanning();
  Future<void> stopScanning() => _repo.stopScanning();
}

class SendFilesParams {
  const SendFilesParams(this.target, this.files, {this.text});
  final SendTarget target;
  final List<PickedFile> files;

  /// A message sent with (or instead of) the files.
  final String? text;
}

class SendFiles implements UseCase<Result<String>, SendFilesParams> {
  const SendFiles(this._repo);
  final TransferRepository _repo;
  @override
  Future<Result<String>> call(SendFilesParams p) async {
    final text = p.text?.trim().isEmpty ?? true ? null : p.text;
    if (p.files.isEmpty && text == null) {
      return const Err(Failure('Pick at least one file or write a message'));
    }
    try {
      return Ok(await _repo.send(p.target, p.files, text: text));
    } catch (e) {
      return Err(Failure(e.toString()));
    }
  }
}

enum TransferCommand { pause, resume, cancel, retry }

class ControlTransfer {
  const ControlTransfer(this._repo);
  final TransferRepository _repo;
  void call(String id, TransferCommand command) => switch (command) {
    TransferCommand.pause => _repo.pause(id),
    TransferCommand.resume => _repo.resume(id),
    TransferCommand.cancel => _repo.cancel(id),
    TransferCommand.retry => _repo.retry(id),
  };
}

class WatchIncomingOffers implements StreamUseCase<IncomingOffer, NoParams> {
  const WatchIncomingOffers(this._repo);
  final TransferRepository _repo;
  @override
  Stream<IncomingOffer> call(NoParams params) => _repo.incomingOffers;
  Stream<String> get withdrawn => _repo.withdrawnOffers;
}

class RespondToOffer {
  const RespondToOffer(this._repo);
  final TransferRepository _repo;
  void call(String offerId, {required bool accept, bool trust = false}) =>
      _repo.respond(offerId, accept: accept, trust: trust);
}

class GetSaveLocation implements UseCase<String, NoParams> {
  const GetSaveLocation(this._repo);
  final TransferRepository _repo;
  @override
  Future<String> call(NoParams params) => _repo.saveRoot();
}

class ReceiveMode {
  const ReceiveMode(this._repo);
  final TransferRepository _repo;
  Future<ReceiveInfo> enter() => _repo.enterReceiveMode();
  Stream<ReceiveInfo> watch() => _repo.watchReceiveInfo();
  void leave() => _repo.leaveReceiveMode();
  Future<ReceiveInfo> startDirectLink() => _repo.startDirectLink();
  Future<void> stopDirectLink() => _repo.stopDirectLink();
}

/// Turns a scanned QR string or a typed code into something to act on.
sealed class ScanOutcome {
  const ScanOutcome();
}

class ScannedReceiver extends ScanOutcome {
  const ScannedReceiver(this.target);
  final SendTarget target;
}

class ScannedGroup extends ScanOutcome {
  const ScannedGroup({this.qr, this.code, this.device});
  final PeerQr? qr;
  final String? code;
  final NearbyDevice? device;
}

class ScanNotRecognised extends ScanOutcome {
  const ScanNotRecognised(this.message);
  final String message;
}

class ResolveScan {
  const ResolveScan(this._transfers, this._discovery);
  final TransferRepository _transfers;
  final DiscoveryRepository _discovery;

  ScanOutcome fromQr(String raw) {
    final qr = _transfers.parseQr(raw);
    if (qr == null) {
      return const ScanNotRecognised('This is not a Quickie code');
    }
    return switch (qr.kind) {
      QrTargetKind.receiver => ScannedReceiver(QrTarget(qr)),
      QrTargetKind.group => ScannedGroup(qr: qr),
    };
  }

  Future<ScanOutcome> fromCode(String typed) async {
    final code = typed.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (code.length != 6) {
      return const ScanNotRecognised('Codes have 6 letters and numbers');
    }
    final device = await _discovery.findByCode(
      code,
      timeout: const Duration(seconds: 5),
    );
    if (device == null) {
      return const ScanNotRecognised(
        'No phone with that code nearby. Both phones need the same Wi-Fi to use a code; otherwise scan the QR code.',
      );
    }
    if (device.mode == DeviceMode.group) {
      return ScannedGroup(code: code, device: device);
    }
    return ScannedReceiver(CodeTarget(code, device));
  }
}
