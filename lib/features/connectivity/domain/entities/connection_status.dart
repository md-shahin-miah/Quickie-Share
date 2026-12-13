enum PermissionStatusX { granted, denied, permanentlyDenied, notNeeded }

extension PermissionStatusXx on PermissionStatusX {
  bool get ok =>
      this == PermissionStatusX.granted || this == PermissionStatusX.notNeeded;
}

/// Why the user is about to connect: it decides what has to be on.
enum ConnectPurpose { send, receive }

/// One thing the turn-on sheet and Connection help can check and fix.
enum ConnectItem {
  /// Sending joins the other phone's hotspot, so Wi-Fi must be on.
  wifi,

  /// Finds phones that are not on the same Wi-Fi.
  bluetooth,

  /// "Nearby devices" permission (Android 12+).
  nearby,

  /// Location access (Android 12 and older): the hotspot needs it on 8 to 12,
  /// Bluetooth scanning on 11 and older. Never used to read a location.
  locationAccess,

  /// The phone's Location switch, needed for the same reasons.
  locationSwitch,
}

/// What the connection-help screen and the turn-on sheet check.
class ConnectionStatus {
  const ConnectionStatus({
    required this.wifiEnabled,
    required this.onWifi,
    required this.nearby,
    required this.media,
    this.bluetoothSupported = false,
    this.bluetoothEnabled = false,
    this.location = PermissionStatusX.notNeeded,
    this.locationOn = true,
    this.locationForHotspot = false,
    this.locationForScan = false,
  });

  final bool wifiEnabled;

  /// Bluetooth finds phones that are not on the same Wi-Fi.
  final bool bluetoothSupported;
  final bool bluetoothEnabled;

  /// Joined to some Wi-Fi network (needed for same-network discovery).
  final bool onWifi;
  final PermissionStatusX nearby;
  final PermissionStatusX media;

  /// Location access; notNeeded on Android 13+.
  final PermissionStatusX location;

  /// The phone's Location switch.
  final bool locationOn;

  /// Android 8 to 12: opening a hotspot (Receive) needs location.
  final bool locationForHotspot;

  /// Android 11 and older: finding phones over Bluetooth (Send) needs it.
  final bool locationForScan;

  bool get locationNeeded => locationForHotspot || locationForScan;

  /// The items that matter for [purpose] on this phone, in the order the
  /// turn-on sheet lists and fixes them: permission dialogs and the system
  /// Bluetooth dialog first, then what opens a Settings page.
  List<ConnectItem> itemsFor(ConnectPurpose purpose) {
    final location = purpose == ConnectPurpose.receive ? locationForHotspot : locationForScan;
    return [
      if (nearby != PermissionStatusX.notNeeded) ConnectItem.nearby,
      if (location) ConnectItem.locationAccess,
      if (bluetoothSupported) ConnectItem.bluetooth,
      if (purpose == ConnectPurpose.send) ConnectItem.wifi,
      if (location) ConnectItem.locationSwitch,
    ];
  }

  bool isOk(ConnectItem item) => switch (item) {
    ConnectItem.wifi => wifiEnabled,
    ConnectItem.bluetooth => !bluetoothSupported || bluetoothEnabled,
    ConnectItem.nearby => nearby.ok,
    ConnectItem.locationAccess => location.ok,
    ConnectItem.locationSwitch => locationOn,
  };

  List<ConnectItem> missingFor(ConnectPurpose purpose) =>
      [for (final i in itemsFor(purpose)) if (!isOk(i)) i];

  int get problems =>
      (wifiEnabled ? 0 : 1) +
      (nearby.ok ? 0 : 1) +
      (bluetoothSupported && !bluetoothEnabled ? 1 : 0) +
      (locationNeeded && !(location.ok && locationOn) ? 1 : 0);
}
