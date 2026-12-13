import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/entities/picked_file.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/nearby_device.dart';
import '../../domain/entities/pairing.dart';
import '../../domain/entities/transfer_view.dart';
import '../../../connectivity/domain/usecases/connectivity_usecases.dart';
import '../../domain/usecases/transfer_usecases.dart';

/// Every transfer in this session, newest first.
class TransfersNotifier extends Notifier<List<TransferView>> {
  @override
  List<TransferView> build() {
    final uc = sl<WatchTransfers>();
    final sub = uc(const NoParams()).listen((t) => state = t);
    ref.onDispose(sub.cancel);
    return uc.current;
  }

  void control(String id, TransferCommand command) =>
      sl<ControlTransfer>()(id, command);
}

final transfersProvider =
    NotifierProvider<TransfersNotifier, List<TransferView>>(
      TransfersNotifier.new,
    );

final transferByIdProvider = Provider.family<TransferView?, String>((ref, id) {
  for (final t in ref.watch(transfersProvider)) {
    if (t.id == id) return t;
  }
  return null;
});

/// Devices nearby, refreshed every few seconds while a screen watches.
class NearbyNotifier extends Notifier<List<NearbyDevice>> {
  @override
  List<NearbyDevice> build() {
    final uc = sl<WatchNearbyDevices>();
    final sub = uc(const NoParams()).listen((d) => state = d);
    uc.refresh();
    uc.startScanning();
    final timer = Timer.periodic(const Duration(seconds: 3), (_) => uc.refresh());
    ref.onDispose(() {
      sub.cancel();
      timer.cancel();
      uc.stopScanning();
    });
    return uc.current;
  }

  void refresh() => sl<WatchNearbyDevices>().refresh();
}

final nearbyProvider =
    NotifierProvider.autoDispose<NearbyNotifier, List<NearbyDevice>>(
      NearbyNotifier.new,
    );

/// Receive mode lasts as long as the Receive screen watches this provider.
class ReceiveModeNotifier extends AsyncNotifier<ReceiveInfo> {
  @override
  Future<ReceiveInfo> build() async {
    final mode = sl<ReceiveMode>();
    final sub = mode.watch().listen((info) => state = AsyncData(info));
    ref.onDispose(() {
      sub.cancel();
      mode.leave();
    });
    // Receive opens the direct link straight away, so Android asks for the
    // permission it needs first. Declined, Receive still works on shared Wi-Fi.
    await sl<RequestPermission>()(AppPermission.hotspot);
    return mode.enter();
  }

  /// Tries the hotspot again; the QR code stays up either way.
  Future<void> retryHotspot() async {
    state = AsyncData(await sl<ReceiveMode>().retryHotspot());
  }
}

final receiveModeProvider =
    AsyncNotifierProvider.autoDispose<ReceiveModeNotifier, ReceiveInfo>(
      ReceiveModeNotifier.new,
    );

/// Why the user is picking files, which decides what "Send" does next.
enum SendPurpose { nearby, target, group, web }

class SendFlow {
  const SendFlow({this.purpose = SendPurpose.nearby, this.target});
  final SendPurpose purpose;

  /// Already chosen recipient (friend tap, scanned QR, typed code).
  final SendTarget? target;
}

class SendFlowNotifier extends Notifier<SendFlow> {
  @override
  SendFlow build() => const SendFlow();
  void set(SendFlow flow) => state = flow;
  void reset() => state = const SendFlow();
}

final sendFlowProvider = NotifierProvider<SendFlowNotifier, SendFlow>(
  SendFlowNotifier.new,
);

/// Starts a transfer of files and an optional message; returns its id or a
/// failure.
final sendFilesProvider = Provider<
  Future<Result<String>> Function(SendTarget, List<PickedFile>, {String? text})
>((ref) {
  return (target, files, {text}) => sl<SendFiles>()(SendFilesParams(target, files, text: text));
});

final resolveScanProvider = Provider<ResolveScan>((ref) => sl<ResolveScan>());
