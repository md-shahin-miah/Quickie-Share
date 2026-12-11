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

      // Hotspot and Wi-Fi interfaces first; mobile data last. A phone's
      // address on its own hotspot ends in .1; many phones name that
      // interface wlan1, which ranks like ordinary Wi-Fi, so .1 goes first
      // within a rank: a device on the hotspot can only reach that one.
      final found = <(int, String)>[];
      for (final i in ifaces) {
        for (final a in i.addresses) {
          if (!a.isLoopback && !a.isLinkLocal) {
            found.add((_rank(i.name) * 2 + (a.address.endsWith('.1') ? 0 : 1), a.address));
          }
        }
      }
      found.sort((a, b) => a.$1.compareTo(b.$1));
      out.addAll(found.map((f) => f.$2));
    } catch (_) {}
    return out;
  }

  /// This phone's address on its own Wi-Fi hotspot (the one turned on in
  /// Settings), or null when that hotspot is off. Phones that join it reach
  /// Quickie here, like on any shared Wi-Fi. While Quickie's own direct link
  /// runs it shows up the same way, so callers check that first.
  static Future<String?> phoneHotspotAddress() async {
    try {
      for (final i in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
        final n = i.name.toLowerCase();
        final hotspot = n.startsWith('ap') || n.startsWith('swlan') || n.startsWith('softap');
        for (final a in i.addresses) {
          // Some phones name the hotspot wlan1; the hotspot side is always .1.
          if (a.isLoopback || a.isLinkLocal) continue;
          if (hotspot || (n == 'wlan1' && a.address.endsWith('.1'))) return a.address;
        }
      }
    } catch (_) {}
    return null;
  }

  static int _rank(String name) {
    final n = name.toLowerCase();
    if (n.startsWith('ap') || n.startsWith('swlan') || n.contains('p2p')) return 0;
    if (n.startsWith('wlan') || n.startsWith('wl') || n.startsWith('en') || n.startsWith('eth')) return 1;
    if (n.startsWith('rmnet') || n.startsWith('ccmni') || n.startsWith('pdp')) return 3;
    return 2;
  }
}
