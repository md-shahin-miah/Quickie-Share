import '../../../../core/usecase/usecase.dart';
import '../entities/connection_status.dart';
import '../repositories/connectivity_repository.dart';

class CheckConnection implements UseCase<ConnectionStatus, NoParams> {
  const CheckConnection(this._repo);
  final ConnectivityRepository _repo;
  @override
  Future<ConnectionStatus> call(NoParams params) => _repo.check();
}

enum AppPermission { nearby, media, camera, hotspot }

class RequestPermission implements UseCase<PermissionStatusX, AppPermission> {
  const RequestPermission(this._repo);
  final ConnectivityRepository _repo;
  @override
  Future<PermissionStatusX> call(AppPermission p) => switch (p) {
    AppPermission.nearby => _repo.requestNearby(),
    AppPermission.media => _repo.requestMedia(),
    AppPermission.camera => _repo.requestCamera(),
    AppPermission.hotspot => _repo.requestHotspotPermission(),
  };
}

class OpenBluetoothSettings implements UseCase<void, NoParams> {
  const OpenBluetoothSettings(this._repo);
  final ConnectivityRepository _repo;
  @override
  Future<void> call(NoParams params) => _repo.openBluetoothSettings();
}

class OpenSystemSettings implements UseCase<void, bool> {
  const OpenSystemSettings(this._repo);
  final ConnectivityRepository _repo;

  /// true opens Wi-Fi settings, false opens this app's settings.
  @override
  Future<void> call(bool wifi) =>
      wifi ? _repo.openWifiSettings() : _repo.openAppSettings();
}
