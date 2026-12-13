import '../entities/connection_status.dart';

abstract interface class ConnectivityRepository {
  Future<ConnectionStatus> check();
  Future<PermissionStatusX> requestNearby();
  Future<PermissionStatusX> requestMedia();
  Future<PermissionStatusX> requestCamera();

  /// Location, only on Android 12 and older, only to host a direct link.
  Future<PermissionStatusX> requestHotspotPermission();

  /// Location access on Android 12 and older (hotspot, Bluetooth scanning);
  /// notNeeded on 13+.
  Future<PermissionStatusX> requestLocation();
  Future<void> openWifiSettings();
  Future<void> openBluetoothSettings();
  Future<void> openLocationSettings();
  Future<void> openAppSettings();

  /// Turns Wi-Fi on where Android allows it, else opens the Wi-Fi panel.
  Future<bool> enableWifi();

  /// The system "turn on Bluetooth?" dialog.
  Future<bool> enableBluetooth();
}
