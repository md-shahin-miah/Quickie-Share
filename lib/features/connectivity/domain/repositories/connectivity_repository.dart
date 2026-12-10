import '../entities/connection_status.dart';

abstract interface class ConnectivityRepository {
  Future<ConnectionStatus> check();
  Future<PermissionStatusX> requestNearby();
  Future<PermissionStatusX> requestMedia();
  Future<PermissionStatusX> requestCamera();

  /// Location, only on Android 12 and older, only to host a direct link.
  Future<PermissionStatusX> requestHotspotPermission();
  Future<void> openWifiSettings();
  Future<void> openBluetoothSettings();
  Future<void> openAppSettings();
}
