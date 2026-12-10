enum DeviceMode { receiving, friendsOnly, group }

/// A Quickie device found on the same network, over Bluetooth, or both.
class NearbyDevice {
  const NearbyDevice({
    required this.id,
    required this.name,
    required this.model,
    required this.colorIndex,
    required this.port,
    required this.mode,
    required this.isFriend,
    required this.lastSeen,
    this.host,
    this.bleAddress,
    this.codeTag,
  });

  final String id;
  final String name;
  final String model;
  final int colorIndex;

  /// Address on a shared network; null when only heard over Bluetooth.
  final String? host;
  final int port;

  /// Bluetooth address, when heard over Bluetooth.
  final String? bleAddress;
  final DeviceMode mode;
  final bool isFriend;
  final DateTime lastSeen;
  final String? codeTag;

  /// On the same Wi-Fi: the fastest path.
  bool get sameNetwork => host != null;

  /// Reachable only by asking it over Bluetooth to open a direct link.
  bool get directLinkOnly => host == null && bleAddress != null;

  /// Whether this device would accept an offer from us right now.
  bool get canReceive => mode == DeviceMode.receiving || isFriend;

  NearbyDevice copyWith({String? bleAddress}) => NearbyDevice(
    id: id,
    name: name,
    model: model,
    colorIndex: colorIndex,
    port: port,
    mode: mode,
    isFriend: isFriend,
    lastSeen: lastSeen,
    host: host,
    bleAddress: bleAddress ?? this.bleAddress,
    codeTag: codeTag,
  );
}
