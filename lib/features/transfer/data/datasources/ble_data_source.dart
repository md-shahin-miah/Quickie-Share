import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import '../../../../core/platform/platform_bridge.dart';

/// A Quickie phone heard over Bluetooth LE.
class BlePeer {
  BlePeer({
    required this.address,
    required this.id,
    required this.name,
    required this.color,
    required this.port,
    required this.receiving,
    required this.lastSeen,
  });

  final String address;
  final String id;
  final String name;
  final int color;
  final int port;
  final bool receiving;
  final DateTime lastSeen;
}

/// Hotspot details a receiving phone sends back over Bluetooth.
class LinkOffer {
  const LinkOffer({
    required this.ssid,
    required this.passphrase,
    required this.security,
    required this.port,
    this.phoneHotspot = false,
  });

  /// The other phone's own hotspot is on: join it in Wi-Fi settings.
  const LinkOffer.phoneHotspot(this.port) : ssid = '', passphrase = '', security = null, phoneHotspot = true;

  final bool phoneHotspot;
  final String ssid;
  final String passphrase;
  final String? security;
  final int port;

  Uint8List encode() => Uint8List.fromList(
    utf8.encode(phoneHotspot ? '2\n$port' : '1\n$ssid\n$passphrase\n${security ?? ''}\n$port'),
  );

  static LinkOffer? decode(Uint8List? bytes) {
    if (bytes == null) return null;
    final parts = utf8.decode(bytes, allowMalformed: true).split('\n');
    if (parts.length >= 2 && parts[0] == '2') {
      return LinkOffer.phoneHotspot(int.tryParse(parts[1]) ?? 0);
    }
    if (parts.length < 5 || parts[0] != '1') return null;
    return LinkOffer(
      ssid: parts[1],
      passphrase: parts[2],
      security: parts[3].isEmpty ? null : parts[3],
      port: int.tryParse(parts[4]) ?? 0,
    );
  }

  static Uint8List refusal() => Uint8List.fromList(utf8.encode('0'));
}

/// Bluetooth LE discovery: a 27-byte advertisement record and the link
/// handshake. Bluetooth never carries file data.
///
/// Record layout: version(1) mode(1) colour(1) device id(8) port(2) name(≤14).
class BleDataSource {
  BleDataSource(this._bridge) {
    _bridge.blePeers.listen(_onPeer);
  }

  final PlatformBridge _bridge;
  final Map<String, BlePeer> _peers = {};
  final _controller = StreamController<List<BlePeer>>.broadcast();
  Timer? _prune;
  int _scanners = 0;

  Stream<List<BlePeer>> get peers => _controller.stream;
  List<BlePeer> get current => _peers.values.toList();
  Stream<String> get linkRequests => _bridge.linkRequests;

  static Uint8List encodeRecord({
    required String deviceId,
    required String name,
    required int color,
    required int port,
    required bool receiving,
  }) {
    final b = BytesBuilder();
    b.addByte(1);
    b.addByte(receiving ? 1 : 0);
    b.addByte(color & 0xFF);
    for (var i = 0; i < 16 && i + 1 < deviceId.length; i += 2) {
      b.addByte(int.parse(deviceId.substring(i, i + 2), radix: 16));
    }
    b.addByte((port >> 8) & 0xFF);
    b.addByte(port & 0xFF);
    var nameBytes = utf8.encode(name);
    while (nameBytes.length > 14) {
      name = name.substring(0, name.length - 1);
      nameBytes = utf8.encode(name);
    }
    b.add(nameBytes);
    return b.toBytes();
  }

  static BlePeer? decodeRecord(String address, Uint8List d) {
    if (d.length < 13 || d[0] != 1) return null;
    final id = d.sublist(3, 11).map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return BlePeer(
      address: address,
      id: id,
      receiving: d[1] == 1,
      color: d[2],
      port: (d[11] << 8) | d[12],
      name: utf8.decode(d.sublist(13), allowMalformed: true),
      lastSeen: DateTime.now(),
    );
  }

  void _onPeer(BlePeerEvent e) {
    final peer = decodeRecord(e.address, e.data);
    if (peer == null) return;
    _peers[peer.id] = peer;
    _controller.add(current);
  }

  Future<bool> advertise({
    required String deviceId,
    required String name,
    required int color,
    required int port,
  }) async {
    try {
      final state = await _bridge.bleState();
      if (!state.supported || !state.enabled) return false;
      return await _bridge.bleStartAdvertising(
        encodeRecord(deviceId: deviceId, name: name, color: color, port: port, receiving: true),
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> stopAdvertising() async {
    try {
      await _bridge.bleStopAdvertising();
    } catch (_) {}
  }

  /// Scanning is reference-counted so several screens can share it.
  Future<void> startScan() async {
    _scanners++;
    if (_scanners > 1) return;
    _prune = Timer.periodic(const Duration(seconds: 3), (_) {
      final before = _peers.length;
      _peers.removeWhere((_, p) => DateTime.now().difference(p.lastSeen).inSeconds > 9);
      if (_peers.length != before) _controller.add(current);
    });
    try {
      final state = await _bridge.bleState();
      if (state.supported && state.enabled && state.canScan) await _bridge.bleStartScan();
    } catch (_) {}
  }

  Future<void> stopScan() async {
    if (_scanners == 0) return;
    _scanners--;
    if (_scanners > 0) return;
    _prune?.cancel();
    _peers.clear();
    _controller.add(const []);
    try {
      await _bridge.bleStopScan();
    } catch (_) {}
  }

  BlePeer? byId(String id) => _peers[id];

  Future<LinkOffer?> requestLink(String address) async {
    try {
      return LinkOffer.decode(await _bridge.bleRequestLink(address));
    } catch (_) {
      return null;
    }
  }

  Future<void> respondLink(String address, Uint8List payload) =>
      _bridge.bleRespondLink(address, payload).catchError((_) {});
}
