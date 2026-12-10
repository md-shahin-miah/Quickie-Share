/// Finds other Quickie devices on the same network or hotspot.
///
/// Each device that wants to be found sends a small UDP announcement every
/// 1.5 s to a multicast group, the limited broadcast address and each
/// interface's directed broadcast. A device that is looking sends a query,
/// and every announcing device answers it straight away, so a peer usually
/// appears in well under two seconds.
///
/// Announcements carry no secrets: a name, a model, an avatar colour, a TCP
/// port, a mode and an 8-hex tag of the pairing code (not the code itself).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as hash;

enum AnnounceMode {
  /// Receive screen is open: anyone nearby may send.
  receive,

  /// App is open but not receiving: only saved friends see this device.
  friends,

  /// Hosting a group send.
  group,
}

class Announcement {
  const Announcement({
    required this.id,
    required this.name,
    required this.model,
    required this.color,
    required this.port,
    required this.mode,
    this.codeTag,
  });

  final String id;
  final String name;
  final String model;
  final int color;
  final int port;
  final AnnounceMode mode;
  final String? codeTag;

  Map<String, dynamic> toJson() => {
    'quickie': 1,
    't': 'a',
    'id': id,
    'name': name,
    'model': model,
    'color': color,
    'port': port,
    'mode': mode.name,
    if (codeTag != null) 'tag': codeTag,
  };
}

class DiscoveredPeer {
  DiscoveredPeer({
    required this.id,
    required this.name,
    required this.model,
    required this.color,
    required this.port,
    required this.mode,
    required this.address,
    required this.lastSeen,
    this.codeTag,
  });

  final String id;
  final String name;
  final String model;
  final int color;
  final int port;
  final AnnounceMode mode;
  final InternetAddress address;
  final DateTime lastSeen;
  final String? codeTag;
}

/// The tag a beacon carries for [code]. Matching tags lets a typed code find
/// its device without the code ever being broadcast.
String codeTagFor(String code) => hash.sha256
    .convert(utf8.encode('quickie-code:${code.toUpperCase()}'))
    .toString()
    .substring(0, 8);

class Discovery {
  Discovery({required this.myId});

  static const int port = 47821;
  static final InternetAddress group = InternetAddress('239.255.77.81');
  static const Duration _interval = Duration(milliseconds: 1500);
  static const Duration _expiry = Duration(seconds: 7);

  final String myId;
  RawDatagramSocket? _socket;
  Timer? _timer;
  bool _running = false;
  bool _binding = false;
  String _ifaceKey = '';
  Announcement? _announcement;
  List<InternetAddress> _broadcasts = [];
  final Map<String, DiscoveredPeer> _peers = {};
  final _controller = StreamController<List<DiscoveredPeer>>.broadcast();

  Stream<List<DiscoveredPeer>> get peers => _controller.stream;
  List<DiscoveredPeer> get current => _peers.values.toList();
  bool get isRunning => _running;

  Future<void> start() async {
    if (_running) return;
    _running = true;
    await _refreshInterfaces();
    await _bind();
    _timer = Timer.periodic(_interval, (_) => _tick());
    query();
  }

  Future<void> stop() async {
    _running = false;
    _timer?.cancel();
    _timer = null;
    final socket = _socket;
    _socket = null;
    socket?.close();
    _peers.clear();
    _emit();
  }

  /// Opens the socket. Dart closes a datagram socket after any error (a send
  /// while Wi-Fi drops fails with "network unreachable"), and multicast
  /// membership is lost when the network changes, so this runs again whenever
  /// the socket dies or the interfaces change.
  Future<void> _bind() async {
    if (!_running || _binding) return;
    _binding = true;
    try {
      RawDatagramSocket socket;
      try {
        socket = await RawDatagramSocket.bind(
          InternetAddress.anyIPv4,
          port,
          reuseAddress: true,
        );
      } catch (_) {
        // Another app holds the port: we can still query and hear replies.
        socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      }
      if (!_running) {
        socket.close();
        return;
      }
      socket.broadcastEnabled = true;
      try {
        socket.joinMulticast(group);
      } catch (_) {}
      socket.listen(
        (event) {
          if (event != RawSocketEvent.read) return;
          Datagram? d;
          while ((d = socket.receive()) != null) {
            _onPacket(d!);
          }
        },
        onError: (Object _) => _lost(socket),
        onDone: () => _lost(socket),
      );
      final old = _socket;
      _socket = socket;
      old?.close();
    } catch (_) {
      // No network right now: the next tick tries again.
    } finally {
      _binding = false;
    }
  }

  void _lost(RawDatagramSocket socket) {
    if (!identical(_socket, socket)) return;
    _socket = null;
  }

  /// What this device says about itself, or null to stay silent.
  void setAnnouncement(Announcement? a) {
    _announcement = a;
    if (a != null) _send(a.toJson());
  }

  /// Asks every announcing device to answer now.
  void query() => _send({'quickie': 1, 't': 'q', 'id': myId});

  /// Re-reads the interfaces; true when they changed since the last read.
  Future<bool> _refreshInterfaces() async {
    final list = <InternetAddress>[InternetAddress('255.255.255.255')];
    final seen = <String>[];
    try {
      final ifaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
      for (final iface in ifaces) {
        for (final addr in iface.addresses) {
          if (addr.isLoopback) continue;
          seen.add('${iface.name}=${addr.address}');
          final b = addr.rawAddress;
          list.add(InternetAddress('${b[0]}.${b[1]}.${b[2]}.255'));
        }
      }
    } catch (_) {}
    _broadcasts = list;
    final key = (seen..sort()).join(',');
    final changed = key != _ifaceKey;
    _ifaceKey = key;
    return changed;
  }

  /// Network changed: open a fresh socket so multicast is joined on the new
  /// interface, then say hello straight away.
  Future<void> _rebind() async {
    await _bind();
    query();
    final a = _announcement;
    if (a != null) _send(a.toJson());
  }

  var _ticks = 0;
  void _tick() {
    _ticks++;
    if (_socket == null) {
      unawaited(_refreshInterfaces().then((_) => _rebind()));
    } else if (_ticks % 4 == 0) {
      unawaited(
        _refreshInterfaces().then((changed) {
          if (changed) return _rebind();
        }),
      );
    }
    final a = _announcement;
    if (a != null) _send(a.toJson());
    final now = DateTime.now();
    final before = _peers.length;
    _peers.removeWhere((_, p) => now.difference(p.lastSeen) > _expiry);
    if (_peers.length != before) _emit();
  }

  void _send(Map<String, dynamic> json, {InternetAddress? to}) {
    final socket = _socket;
    if (socket == null) return;
    final bytes = utf8.encode(jsonEncode(json));
    final targets = to != null ? [to] : [group, ..._broadcasts];
    for (final t in targets) {
      try {
        socket.send(bytes, t, port);
      } catch (_) {}
    }
  }

  void _onPacket(Datagram d) {
    if (d.data.length > 2048) return;
    Map<String, dynamic> j;
    try {
      j = jsonDecode(utf8.decode(d.data)) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (j['quickie'] != 1 || j['id'] == myId) return;
    if (j['t'] == 'q') {
      final a = _announcement;
      if (a != null) _send(a.toJson(), to: d.address);
      return;
    }
    if (j['t'] != 'a') return;
    try {
      final id = j['id'] as String;
      final peer = DiscoveredPeer(
        id: id,
        name: (j['name'] as String? ?? 'Phone').trim(),
        model: (j['model'] as String? ?? '').trim(),
        color: (j['color'] as int? ?? 0).clamp(0, 31),
        port: j['port'] as int,
        mode: AnnounceMode.values.firstWhere(
          (m) => m.name == j['mode'],
          orElse: () => AnnounceMode.friends,
        ),
        codeTag: j['tag'] as String?,
        address: d.address,
        lastSeen: DateTime.now(),
      );
      _peers[id] = peer;
      _emit();
    } catch (_) {}
  }

  void _emit() {
    if (!_controller.isClosed) _controller.add(current);
  }
}
