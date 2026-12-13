import 'dart:io';

import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/platform/platform_bridge.dart';
import '../../domain/entities/connection_status.dart';
import '../../domain/repositories/connectivity_repository.dart';

class ConnectivityRepositoryImpl implements ConnectivityRepository {
  ConnectivityRepositoryImpl(this._bridge, {required this.sdkInt});

  final PlatformBridge _bridge;
  final int sdkInt;

  /// Android 12+ groups Bluetooth scan/advertise/connect (and, from 13,
  /// NEARBY_WIFI_DEVICES) as "Nearby devices". Below 12, finding phones on a
  /// shared network needs no permission at all.
  bool get _hasNearbyPermission => Platform.isAndroid && sdkInt >= 31;

  List<ph.Permission> get _nearbyPermissions => [
    ph.Permission.bluetoothScan,
    ph.Permission.bluetoothAdvertise,
    ph.Permission.bluetoothConnect,
    if (sdkInt >= 33) ph.Permission.nearbyWifiDevices,
  ];

  PermissionStatusX _combine(Iterable<ph.PermissionStatus> all) {
    final list = all.map(_map).toList();
    if (list.every((s) => s == PermissionStatusX.granted)) return PermissionStatusX.granted;
    if (list.any((s) => s == PermissionStatusX.permanentlyDenied)) {
      return PermissionStatusX.permanentlyDenied;
    }
    return PermissionStatusX.denied;
  }

  PermissionStatusX _map(ph.PermissionStatus s) {
    if (s.isGranted || s.isLimited) return PermissionStatusX.granted;
    if (s.isPermanentlyDenied) return PermissionStatusX.permanentlyDenied;
    return PermissionStatusX.denied;
  }

  @override
  Future<ConnectionStatus> check() async {
    final wifi = await _bridge.wifiState();
    final nearby = _hasNearbyPermission
        ? _combine([for (final p in _nearbyPermissions) await p.status])
        : PermissionStatusX.notNeeded;
    final media = await _mediaStatus();
    final ble = await _bridge.bleState();
    final android = Platform.isAndroid;
    return ConnectionStatus(
      wifiEnabled: wifi.enabled,
      onWifi: wifi.connected,
      nearby: nearby,
      media: media,
      bluetoothSupported: ble.supported,
      bluetoothEnabled: ble.enabled,
      location: _needsLocation
          ? _map(await ph.Permission.locationWhenInUse.status)
          : PermissionStatusX.notNeeded,
      locationOn: _needsLocation ? await _bridge.locationOn() : true,
      // Android 8 to 12 open a hotspot only with location; 11 and older scan
      // for Bluetooth only with it (Android 7 hosts no hotspot at all).
      locationForHotspot: android && sdkInt >= 26 && sdkInt <= 32,
      locationForScan: android && sdkInt < 31 && ble.supported,
    );
  }

  bool get _needsLocation => Platform.isAndroid && sdkInt <= 32;

  @override
  Future<PermissionStatusX> requestLocation() async {
    if (!_needsLocation) return PermissionStatusX.notNeeded;
    return _map(await ph.Permission.locationWhenInUse.request());
  }

  @override
  Future<void> openLocationSettings() => _bridge.openLocationSettings();

  @override
  Future<bool> enableWifi() => _bridge.enableWifi();

  @override
  Future<bool> enableBluetooth() async {
    // Android 12+ shows the dialog only with "Nearby devices" allowed.
    if (_hasNearbyPermission && !(await ph.Permission.bluetoothConnect.status).isGranted) {
      if (!(await ph.Permission.bluetoothConnect.request()).isGranted) return false;
    }
    return _bridge.enableBluetooth();
  }

  Future<PermissionStatusX> _mediaStatus() async {
    if (!Platform.isAndroid) return PermissionStatusX.notNeeded;
    if (sdkInt >= 33) {
      return _map(await ph.Permission.photos.status);
    }
    return _map(await ph.Permission.storage.status);
  }

  @override
  Future<PermissionStatusX> requestNearby() async {
    if (!_hasNearbyPermission) return PermissionStatusX.notNeeded;
    final result = await _nearbyPermissions.request();
    return _combine(result.values);
  }

  @override
  Future<PermissionStatusX> requestMedia() async {
    if (!Platform.isAndroid) return PermissionStatusX.notNeeded;
    final state = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        androidPermission: AndroidPermission(
          type: RequestType.common,
          mediaLocation: false,
        ),
      ),
    );
    if (sdkInt < 33) {
      // Saving to Download/ on Android 10 and older needs storage access.
      await ph.Permission.storage.request();
    }
    if (sdkInt >= 33) {
      // Music sits behind its own permission from Android 13.
      await ph.Permission.audio.request();
    }
    return state.hasAccess ? PermissionStatusX.granted : PermissionStatusX.denied;
  }

  @override
  Future<PermissionStatusX> requestCamera() async =>
      _map(await ph.Permission.camera.request());

  @override
  Future<PermissionStatusX> requestHotspotPermission() async {
    if (!Platform.isAndroid) return PermissionStatusX.notNeeded;
    if (sdkInt >= 33) return _map(await ph.Permission.nearbyWifiDevices.request());
    return _map(await ph.Permission.locationWhenInUse.request());
  }

  @override
  Future<void> openWifiSettings() => _bridge.openWifiSettings();

  @override
  Future<void> openBluetoothSettings() => _bridge.openBluetoothSettings();

  @override
  Future<void> openAppSettings() => ph.openAppSettings();
}
