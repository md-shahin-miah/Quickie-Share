enum PermissionStatusX { granted, denied, permanentlyDenied, notNeeded }

extension PermissionStatusXx on PermissionStatusX {
  bool get ok =>
      this == PermissionStatusX.granted || this == PermissionStatusX.notNeeded;
}

/// What the connection-help screen checks.
class ConnectionStatus {
  const ConnectionStatus({
    required this.wifiEnabled,
    required this.onWifi,
    required this.nearby,
    required this.media,
    this.bluetoothSupported = false,
    this.bluetoothEnabled = false,
  });

  final bool wifiEnabled;

  /// Bluetooth finds phones that are not on the same Wi-Fi.
  final bool bluetoothSupported;
  final bool bluetoothEnabled;

  /// Joined to some Wi-Fi network (needed for same-network discovery).
  final bool onWifi;
  final PermissionStatusX nearby;
  final PermissionStatusX media;

  int get problems =>
      (wifiEnabled ? 0 : 1) +
      (nearby.ok ? 0 : 1) +
      (bluetoothSupported && !bluetoothEnabled ? 1 : 0);
}
