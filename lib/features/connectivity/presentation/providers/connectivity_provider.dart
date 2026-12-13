import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/connection_status.dart';
import '../../domain/usecases/connectivity_usecases.dart';

class ConnectionCheckNotifier extends AsyncNotifier<ConnectionStatus> {
  @override
  Future<ConnectionStatus> build() => sl<CheckConnection>()(const NoParams());

  /// Checks again and returns the fresh status.
  Future<ConnectionStatus> refresh() async {
    final s = await sl<CheckConnection>()(const NoParams());
    state = AsyncData(s);
    return s;
  }

  Future<PermissionStatusX> request(AppPermission p) async {
    final r = await sl<RequestPermission>()(p);
    await refresh();
    return r;
  }

  /// The one-tap fix for [item]: a permission dialog, the system Bluetooth
  /// dialog, Wi-Fi on (or its panel), or the Location page. A permission
  /// the user declined for good opens this app's settings instead.
  Future<void> fix(ConnectItem item) async {
    final s = state.value ?? await refresh();
    final turnOn = sl<TurnOn>();
    switch (item) {
      case ConnectItem.wifi:
        if (await turnOn.wifi()) await _settle((s) => s.wifiEnabled);
      case ConnectItem.bluetooth:
        if (await turnOn.bluetooth()) await _settle((s) => s.bluetoothEnabled);
      case ConnectItem.locationSwitch:
        await turnOn.locationSwitch();
      case ConnectItem.nearby:
        if (s.nearby == PermissionStatusX.permanentlyDenied) {
          await openAppSettings();
        } else {
          await sl<RequestPermission>()(AppPermission.nearby);
        }
      case ConnectItem.locationAccess:
        if (s.location == PermissionStatusX.permanentlyDenied) {
          await openAppSettings();
        } else {
          await sl<RequestPermission>()(AppPermission.location);
        }
    }
    await refresh();
  }

  /// Wi-Fi and Bluetooth take a moment to come on after the system says yes.
  Future<void> _settle(bool Function(ConnectionStatus) on) async {
    for (var i = 0; i < 10; i++) {
      if (on(await refresh())) return;
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
  }

  Future<void> openWifiSettings() => sl<OpenSystemSettings>()(true);
  Future<void> openBluetoothSettings() => sl<OpenBluetoothSettings>()(const NoParams());
  Future<void> openAppSettings() => sl<OpenSystemSettings>()(false);
}

final connectionCheckProvider =
    AsyncNotifierProvider<ConnectionCheckNotifier, ConnectionStatus>(
      ConnectionCheckNotifier.new,
    );

/// Convenience for one-off permission requests from any screen.
final requestPermissionProvider = Provider<RequestPermission>(
  (ref) => sl<RequestPermission>(),
);
