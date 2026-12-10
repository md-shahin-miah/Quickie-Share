import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/connection_status.dart';
import '../../domain/usecases/connectivity_usecases.dart';

class ConnectionCheckNotifier extends AsyncNotifier<ConnectionStatus> {
  @override
  Future<ConnectionStatus> build() => sl<CheckConnection>()(const NoParams());

  Future<void> refresh() async {
    state = AsyncData(await sl<CheckConnection>()(const NoParams()));
  }

  Future<PermissionStatusX> request(AppPermission p) async {
    final r = await sl<RequestPermission>()(p);
    await refresh();
    return r;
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
