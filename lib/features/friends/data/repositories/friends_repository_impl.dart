import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/friend.dart';
import '../../domain/repositories/friends_repository.dart';

/// Friends are stored on this device only.
class FriendsRepositoryImpl implements FriendsRepository {
  FriendsRepositoryImpl(this._prefs) {
    _friends = _read();
  }

  static const _key = 'friends.v1';
  final SharedPreferences _prefs;
  late List<Friend> _friends;
  final _controller = StreamController<List<Friend>>.broadcast();

  @override
  List<Friend> get current => List.unmodifiable(_friends);

  @override
  Stream<List<Friend>> watch() => _controller.stream;

  @override
  Friend? byId(String id) {
    for (final f in _friends) {
      if (f.id == id) return f;
    }
    return null;
  }

  @override
  Future<void> upsert(Friend friend) async {
    _friends = [
      for (final f in _friends)
        if (f.id != friend.id) f,
      friend,
    ]..sort((a, b) => a.addedAt.compareTo(b.addedAt));
    await _persist();
  }

  @override
  Future<void> remove(String id) async {
    _friends = _friends.where((f) => f.id != id).toList();
    await _persist();
  }

  Future<void> _persist() async {
    _controller.add(current);
    await _prefs.setString(
      _key,
      jsonEncode([for (final f in _friends) _toJson(f)]),
    );
  }

  List<Friend> _read() {
    final raw = _prefs.getString(_key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => _fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Map<String, dynamic> _toJson(Friend f) => {
    'id': f.id,
    'name': f.name,
    'model': f.model,
    'color': f.colorIndex,
    'always': f.alwaysAccept,
    'host': f.lastHost,
    'port': f.lastPort,
    'added': f.addedAt.millisecondsSinceEpoch,
  };

  static Friend _fromJson(Map<String, dynamic> j) => Friend(
    id: j['id'] as String,
    name: j['name'] as String,
    model: j['model'] as String? ?? '',
    colorIndex: j['color'] as int? ?? 0,
    alwaysAccept: j['always'] as bool? ?? false,
    lastHost: j['host'] as String?,
    lastPort: j['port'] as int?,
    addedAt: DateTime.fromMillisecondsSinceEpoch(j['added'] as int? ?? 0),
  );
}
