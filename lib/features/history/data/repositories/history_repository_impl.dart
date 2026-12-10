import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/transfer_record.dart';
import '../../domain/repositories/history_repository.dart';

/// Transfer history, stored locally and capped at [maxRecords].
class HistoryRepositoryImpl implements HistoryRepository {
  HistoryRepositoryImpl(this._prefs) {
    _records = _read();
  }

  static const _key = 'history.v1';
  static const maxRecords = 300;
  final SharedPreferences _prefs;
  late List<TransferRecord> _records;
  final _controller = StreamController<List<TransferRecord>>.broadcast();

  @override
  List<TransferRecord> get current => List.unmodifiable(_records);

  @override
  Stream<List<TransferRecord>> watch() => _controller.stream;

  @override
  Future<void> add(TransferRecord record) async {
    _records = [record, ..._records.where((r) => r.id != record.id)];
    if (_records.length > maxRecords) {
      _records = _records.sublist(0, maxRecords);
    }
    await _persist();
  }

  @override
  Future<void> clear() async {
    _records = [];
    await _persist();
  }

  Future<void> _persist() async {
    _controller.add(current);
    await _prefs.setString(
      _key,
      jsonEncode([for (final r in _records) _toJson(r)]),
    );
  }

  List<TransferRecord> _read() {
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

  static Map<String, dynamic> _toJson(TransferRecord r) => {
    'id': r.id,
    'dir': r.direction.name,
    'peer': r.peerId,
    'name': r.peerName,
    'color': r.peerColor,
    'summary': r.summary,
    'count': r.fileCount,
    'bytes': r.totalBytes,
    'outcome': r.outcome.name,
    'failed': r.failedCount,
    'at': r.at.millisecondsSinceEpoch,
    'paths': r.localPaths.take(500).toList(),
    'pc': r.isComputer,
  };

  static TransferRecord _fromJson(Map<String, dynamic> j) => TransferRecord(
    id: j['id'] as String,
    direction: RecordDirection.values.byName(j['dir'] as String),
    peerId: j['peer'] as String?,
    peerName: j['name'] as String,
    peerColor: j['color'] as int? ?? 0,
    summary: j['summary'] as String,
    fileCount: j['count'] as int,
    totalBytes: j['bytes'] as int,
    outcome: RecordOutcome.values.byName(j['outcome'] as String),
    failedCount: j['failed'] as int? ?? 0,
    at: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
    localPaths: ((j['paths'] as List?) ?? const []).cast<String>(),
    isComputer: j['pc'] as bool? ?? false,
  );
}
