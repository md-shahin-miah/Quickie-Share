import 'dart:async';
import 'dart:io';

import 'package:quickie_core/quickie_core.dart' as core;

import '../../../../core/entities/picked_file.dart';
import '../../../../core/platform/platform_bridge.dart';
import '../../../history/domain/entities/transfer_record.dart';
import '../../../history/domain/repositories/history_repository.dart';
import '../../../transfer/data/datasources/file_sources.dart';
import '../../../transfer/data/datasources/network_data_source.dart';
import '../../../transfer/data/datasources/save_location_data_source.dart';
import '../../../transfer/data/repositories/transfer_repository_impl.dart';
import '../../domain/entities/web_share_state.dart';
import '../../domain/repositories/web_share_repository.dart';
import '../../../../core/l10n/l10n.dart';

class WebShareRepositoryImpl implements WebShareRepository {
  WebShareRepositoryImpl({
    required TransferRepositoryImpl transfers,
    required SaveLocationDataSource saveLocation,
    required PlatformBridge bridge,
    required HistoryRepository history,
  }) : _transfers = transfers,
       _save = saveLocation,
       _bridge = bridge,
       _history = history;

  final TransferRepositoryImpl _transfers;
  final SaveLocationDataSource _save;
  final PlatformBridge _bridge;
  final HistoryRepository _history;

  core.WebShareServer? _server;
  StreamSubscription<core.WebShareEvent>? _sub;
  core.WebShareEvent _last = const core.WebShareEvent();
  final _controller = StreamController<WebShareState>.broadcast();
  List<String> _urls = [];
  HotspotInfo? _hotspot;
  List<PickedFile> _offered = [];

  @override
  Future<WebShareState> start() async {
    if (_server != null) return _state();
    final server = core.WebShareServer(
      saveRoot: await _save.root(),
      deviceName: _transfers.myInfo().name,
      subfolderFor: (f) => SaveLocationDataSource.subfolderFor(f.name),
      onFileSaved: (path, _) => _bridge.scanFile(path).catchError((_) {}),
      // The page follows the browser's language, else the phone's.
      language: tr.localeName,
    );
    await server.start();
    _server = server;
    _sub = server.events.listen((e) {
      _last = e;
      _controller.add(_state());
    });
    await _refreshUrls();
    return _state();
  }

  Future<void> _refreshUrls() async {
    final server = _server;
    if (server == null) return;
    final addrs = await NetworkDataSource.localAddresses();
    _urls = [for (final a in addrs) '$a:${server.port}/${server.token}'];
  }

  WebShareState _state() => WebShareState(
    urls: _urls,
    clients: _last.clients.length,
    uploads: [
      for (final u in _last.uploads)
        WebUploadView(
          name: u.name,
          size: u.size,
          received: u.received,
          done: u.done,
          failed: u.failed,
        ),
    ],
    offeredCount: _offered.length,
    offeredBytes: _offered.fold(0, (a, f) => a + f.size),
    downloads: _last.downloads,
    hotspotSsid: _hotspot?.ssid,
    hotspotPassphrase: _hotspot?.passphrase,
    hotspotSecurity: _hotspot?.security,
  );

  @override
  Stream<WebShareState> watch() => _controller.stream;

  @override
  void offer(List<PickedFile> files) {
    _offered = List.of(files);
    _server?.offer([for (final f in files) fileSourceFor(f, _bridge)]);
    _controller.add(_state());
  }

  @override
  Future<WebShareState> startDirectLink() async {
    if (_hotspot == null && await NetworkDataSource.phoneHotspotAddress() != null) {
      await _refreshUrls();
      throw SocketException(tr.phoneHotspotOnWeb);
    }
    _hotspot ??= await _bridge.startHotspot();
    if (_hotspot == null) {
      throw SocketException(tr.directLinkNotAvailable);
    }
    await Future<void>.delayed(const Duration(seconds: 1));
    await _refreshUrls();
    final s = _state();
    _controller.add(s);
    return s;
  }

  @override
  Future<void> stop() async {
    final server = _server;
    if (server == null) return;
    _server = null;
    await _sub?.cancel();
    await server.stop();
    await _record();
    _offered = [];
    _last = const core.WebShareEvent();
    if (_hotspot != null) {
      _hotspot = null;
      try {
        await _bridge.stopHotspot();
      } catch (_) {}
    }
  }

  /// One history entry per direction for the browser session.
  Future<void> _record() async {
    final done = _last.uploads.where((u) => u.done).toList();
    final now = DateTime.now();
    if (done.isNotEmpty) {
      await _history.add(
        TransferRecord(
          id: 'web-up-${now.millisecondsSinceEpoch}',
          direction: RecordDirection.received,
          peerId: null,
          peerName: tr.computerName,
          peerColor: 3,
          summary: summarizeCategories(done.map((u) => categoryForName(u.name))),
          fileCount: done.length,
          totalBytes: done.fold(0, (a, u) => a + u.received),
          outcome: RecordOutcome.completed,
          failedCount: _last.uploads.where((u) => u.failed).length,
          at: now,
          localPaths: [for (final u in done) ?u.savedPath],
          isComputer: true,
        ),
      );
    }
    if (_last.downloads > 0 && _offered.isNotEmpty) {
      await _history.add(
        TransferRecord(
          id: 'web-down-${now.millisecondsSinceEpoch}',
          direction: RecordDirection.sent,
          peerId: null,
          peerName: tr.computerName,
          peerColor: 3,
          summary: summarizeCategories(_offered.map((f) => f.category)),
          fileCount: _offered.length,
          totalBytes: _offered.fold(0, (a, f) => a + f.size),
          outcome: RecordOutcome.completed,
          failedCount: 0,
          at: now,
          localPaths: [for (final f in _offered) f.path],
          isComputer: true,
        ),
      );
    }
  }
}
