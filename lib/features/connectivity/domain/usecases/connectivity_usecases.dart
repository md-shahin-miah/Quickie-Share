import '../../../../core/usecase/usecase.dart';
import '../entities/connection_status.dart';
import '../repositories/connectivity_repository.dart';

class CheckConnection implements UseCase<ConnectionStatus, NoParams> {
  const CheckConnection(this._repo);
  final ConnectivityRepository _repo;
  @override
  Future<ConnectionStatus> call(NoParams params) => _repo.check();
}

enum AppPermission { nearby, media, camera, hotspot, location }

class RequestPermission implements UseCase<PermissionStatusX, AppPermission> {
  const RequestPermission(this._repo);
  final ConnectivityRepository _repo;
  @override
  Future<PermissionStatusX> call(AppPermission p) => switch (p) {
    AppPermission.nearby => _repo.requestNearby(),
    AppPermission.media => _repo.requestMedia(),
    AppPermission.camera => _repo.requestCamera(),
    AppPermission.hotspot => _repo.requestHotspotPermission(),
    AppPermission.location => _repo.requestLocation(),
  };
}

/// One-tap fixes for the turn-on sheet: each does what Android allows
/// (a system dialog where there is one, otherwise the right Settings page).
class TurnOn {
  const TurnOn(this._repo);
  final ConnectivityRepository _repo;

  Future<bool> wifi() => _repo.enableWifi();
  Future<bool> bluetooth() => _repo.enableBluetooth();
  Future<void> locationSwitch() => _repo.openLocationSettings();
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
