import 'dart:async';
import 'dart:io';

import 'package:quickie_core/quickie_core.dart';

import '../../../../core/platform/platform_bridge.dart';

/// Owns the device identity and the discovery beacon, shared by every
/// feature that talks to other phones.
class NetworkDataSource {
  NetworkDataSource({required this.identity, required this.bridge})
    : discovery = Discovery(myId: identity.id);

  final DeviceIdentity identity;
  final PlatformBridge bridge;
  final Discovery discovery;

  Announcement? _base;
  Announcement? _override;
  bool _started = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      await bridge.setMulticastLock(true);
    } catch (_) {}
    try {
      await discovery.start();
    } catch (_) {}
  }

  Future<void> stop() async {
    _started = false;
    await discovery.stop();
    try {
      await bridge.setMulticastLock(false);
    } catch (_) {}
  }

  /// The everyday announcement (friends-only or receiving).
  void setBase(Announcement? a) {
    _base = a;
    discovery.setAnnouncement(_override ?? _base);
  }

  /// Temporarily replaces the announcement, e.g. while hosting a group.
  void setOverride(Announcement? a) {
    _override = a;
    discovery.setAnnouncement(_override ?? _base);
  }

  /// This phone's IPv4 addresses that other devices could reach.
  static Future<List<String>> localAddresses() async {
    final out = <String>[];
    try {
      final ifaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
      // Hotspot and Wi-Fi interfaces first; mobile data last.
      ifaces.sort((a, b) => _rank(a.name).compareTo(_rank(b.name)));
      for (final i in ifaces) {
        for (final a in i.addresses) {
          if (!a.isLoopback && !a.isLinkLocal) out.add(a.address);
        }
      }
    } catch (_) {}
    return out;
  }

  static int _rank(String name) {
    final n = name.toLowerCase();
    if (n.startsWith('ap') || n.startsWith('swlan') || n.contains('p2p')) return 0;
    if (n.startsWith('wlan') || n.startsWith('wl') || n.startsWith('en') || n.startsWith('eth')) return 1;
    if (n.startsWith('rmnet') || n.startsWith('ccmni') || n.startsWith('pdp')) return 3;
    return 2;
  }
}
