import 'dart:async';

import 'package:quickie_core/quickie_core.dart' as core;

import '../../../friends/domain/repositories/friends_repository.dart';
import '../../domain/entities/nearby_device.dart';
import '../../domain/repositories/transfer_repository.dart';
import '../datasources/ble_data_source.dart';
import '../datasources/network_data_source.dart';
import '../mappers/transfer_mappers.dart';

/// Merges phones found on the shared network (UDP beacons) with phones heard
/// over Bluetooth. A phone seen both ways is shown once, as same-network.
class DiscoveryRepositoryImpl implements DiscoveryRepository {
  DiscoveryRepositoryImpl(this._network, this._ble, this._friends) {
    _network.discovery.peers.listen((_) => _emit());
    _ble.peers.listen((_) => _emit());
  }

  final NetworkDataSource _network;
  final BleDataSource _ble;
  final FriendsRepository _friends;
  final _controller = StreamController<List<NearbyDevice>>.broadcast();

  void _emit() => _controller.add(current);

  @override
  List<NearbyDevice> get current {
    final byId = <String, NearbyDevice>{};
    for (final p in _network.discovery.current) {
      byId[p.id] = TransferMappers.device(p, isFriend: _friends.byId(p.id) != null);
    }
    for (final b in _ble.current) {
      final existing = byId[b.id];
      if (existing != null) {
        byId[b.id] = existing.copyWith(bleAddress: b.address);
      } else if (b.receiving) {
        byId[b.id] = NearbyDevice(
          id: b.id,
          name: b.name,
          model: '',
          colorIndex: b.color,
          port: b.port,
          mode: DeviceMode.receiving,
          isFriend: _friends.byId(b.id) != null,
          lastSeen: b.lastSeen,
          bleAddress: b.address,
        );
      }
    }
    return byId.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Stream<List<NearbyDevice>> watch() => _controller.stream;

  @override
  void refresh() => _network.discovery.query();

  @override
  Future<void> startScanning() => _ble.startScan();

  @override
  Future<void> stopScanning() => _ble.stopScan();

  @override
  Future<NearbyDevice?> findByCode(
    String code, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final tag = core.codeTagFor(code);
    NearbyDevice? match(List<NearbyDevice> list) {
      for (final d in list) {
        if (d.codeTag == tag) return d;
      }
      return null;
    }

    final now = match(current);
    if (now != null) return now;
    refresh();
    try {
      return await watch().map(match).firstWhere((d) => d != null).timeout(timeout);
    } on TimeoutException {
      return null;
    } on StateError {
      return null;
    }
  }

  @override
  Future<NearbyDevice?> findById(String id, {Duration timeout = const Duration(seconds: 6)}) async {
    NearbyDevice? match(List<NearbyDevice> list) {
      for (final d in list) {
        if (d.id == id) return d;
      }
      return null;
    }

    final now = match(current);
    if (now != null) return now;
    await startScanning();
    try {
      refresh();
      return await watch().map(match).firstWhere((d) => d != null).timeout(timeout);
    } on TimeoutException {
      return null;
    } on StateError {
      return null;
    } finally {
      await stopScanning();
    }
  }
}
