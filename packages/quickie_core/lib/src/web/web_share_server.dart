/// Browser transfer: lets any computer or iPhone exchange files with this
/// phone through a web page, with nothing installed on the other side.
///
/// The server only answers under a random session path (`/<token>/...`),
/// refuses everything else, and is stopped when the user leaves the screen.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../transfer/models.dart';
import 'web_page.dart';
import 'web_strings.dart';

class WebUpload {
  WebUpload({required this.name, required this.size, required this.client});
  final String name;
  final int size;
  final String client;
  int received = 0;
  bool done = false;
  bool failed = false;
  String? savedPath;
}

class WebShareEvent {
  const WebShareEvent({this.clients = const {}, this.uploads = const [], this.downloads = 0});
  final Set<String> clients;
  final List<WebUpload> uploads;
  final int downloads;
}

String newWebToken() {
  const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
  final r = Random.secure();
  return List.generate(4, (_) => chars[r.nextInt(chars.length)]).join();
}

class WebShareServer {
  WebShareServer({
    required this.saveRoot,
    required this.deviceName,
    String? token,
    this.subfolderFor,
    this.onFileSaved,
    this.language,
  }) : token = token ?? newWebToken();

  final String saveRoot;
  final String deviceName;
  final String token;

  /// The phone's language code, for browsers that ask for none Quickie has.
  final String? language;
  final String? Function(OfferedFile file)? subfolderFor;
  final void Function(String path, OfferedFile file)? onFileSaved;

  HttpServer? _server;
  List<FileSource> _offered = [];
  final Set<String> _clients = {};
  final List<WebUpload> _uploads = [];
  int _downloads = 0;
  final _events = StreamController<WebShareEvent>.broadcast();

  Stream<WebShareEvent> get events => _events.stream;
  int? get port => _server?.port;
  List<FileSource> get offered => List.unmodifiable(_offered);

  void offer(List<FileSource> files) {
    _offered = List.of(files);
    _emit();
  }

  Future<void> start({int preferredPort = 8080}) async {
    if (_server != null) return;
    HttpServer? server;
    for (final p in [preferredPort, 8090, 8888, 9090, 0]) {
      try {
        server = await HttpServer.bind(InternetAddress.anyIPv4, p);
        break;
      } catch (_) {}
    }
    if (server == null) throw const SocketException('No free port');
    server.autoCompress = false;
    server.idleTimeout = const Duration(seconds: 30);
    _server = server;
    server.listen(_handle, onError: (_) {});
  }

  Future<void> stop() async {
    final s = _server;
    _server = null;
    await s?.close(force: true);
    await _events.close();
  }

  void _emit() {
    if (_events.isClosed) return;
    _events.add(
      WebShareEvent(
        clients: Set.of(_clients),
        uploads: List.of(_uploads),
        downloads: _downloads,
      ),
    );
  }

  Future<void> _handle(HttpRequest req) async {
    final res = req.response;
    res.headers
      ..set('Cache-Control', 'no-store')
      ..set('X-Content-Type-Options', 'nosniff')
      ..set('Referrer-Policy', 'no-referrer');
    try {
      final segs = req.uri.pathSegments;
      if (segs.isEmpty || segs.first != token) {
        res.statusCode = HttpStatus.notFound;
        res.write('Not found');
        await res.close();
        return;
      }
      final client = req.connectionInfo?.remoteAddress.address ?? '?';
      if (_clients.add(client)) _emit();
      final rest = segs.sublist(1);
      if (rest.isEmpty && req.method == 'GET') {
        res.headers
          ..contentType = ContentType.html
          ..set(
            'Content-Security-Policy',
            "default-src 'self'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; img-src 'self' data:",
          );
        final lang = pickWebLanguage(
          requested: req.uri.queryParameters['lang'],
          acceptLanguage: req.headers.value(HttpHeaders.acceptLanguageHeader),
          fallback: language,
        );
        res.write(webPageHtml(deviceName: deviceName, token: token, lang: lang));
      } else if (rest.length == 1 && rest[0] == 'files' && req.method == 'GET') {
        res.headers.contentType = ContentType.json;
        res.write(
          jsonEncode([
            for (var i = 0; i < _offered.length; i++)
              {'i': i, 'name': _offered[i].relativePath, 'size': _offered[i].size},
          ]),
        );
      } else if (rest.length == 2 && rest[0] == 'file' && req.method == 'GET') {
        await _download(req, int.tryParse(rest[1]) ?? -1);
        return;
      } else if (rest.length == 1 && rest[0] == 'upload' && req.method == 'PUT') {
        await _upload(req, client);
        return;
      } else {
        res.statusCode = HttpStatus.notFound;
      }
      await res.close();
    } catch (_) {
      try {
        res.statusCode = HttpStatus.internalServerError;
        await res.close();
      } catch (_) {}
    }
  }

  Future<void> _download(HttpRequest req, int index) async {
    final res = req.response;
    if (index < 0 || index >= _offered.length) {
      res.statusCode = HttpStatus.notFound;
      await res.close();
      return;
    }
    final src = _offered[index];
    final name = src.relativePath.split('/').last;
    res.headers
      ..contentType = ContentType.binary
      ..contentLength = src.size
      ..set(
        'Content-Disposition',
        "attachment; filename*=UTF-8''${Uri.encodeComponent(name)}",
      );
    final raf = await src.open();
    try {
      var pos = 0;
      while (pos < src.size) {
        final chunk = await raf.read(min(256 * 1024, src.size - pos));
        if (chunk.isEmpty) break;
        res.add(chunk);
        await res.flush();
        pos += chunk.length;
      }
    } finally {
      await raf.close();
    }
    _downloads++;
    _emit();
    await res.close();
  }

  Future<void> _upload(HttpRequest req, String client) async {
    final res = req.response;
    final rawName = req.uri.queryParameters['name'] ?? 'file';
    final base = rawName.split(RegExp(r'[\\/]')).last;
    final name = safeRelativePath(base) ?? 'file';
    final size = req.contentLength;
    final upload = WebUpload(name: name, size: size < 0 ? 0 : size, client: client);
    _uploads.add(upload);
    _emit();

    final sep = Platform.pathSeparator;
    final partialDir = Directory('$saveRoot$sep.partial${sep}web');
    await partialDir.create(recursive: true);
    final part = File('${partialDir.path}$sep${newTransferId()}.part');
    final sink = part.openWrite();
    var lastEmit = DateTime.now();
    try {
      await for (final chunk in req) {
        sink.add(chunk);
        upload.received += chunk.length;
        if (DateTime.now().difference(lastEmit).inMilliseconds > 300) {
          lastEmit = DateTime.now();
          _emit();
        }
      }
      await sink.close();
      if (size >= 0 && upload.received != size) {
        throw const FileSystemException('Upload was cut short');
      }
      final offered = OfferedFile(path: name, size: upload.received, modifiedMs: 0);
      final sub = subfolderFor?.call(offered);
      final dir = sub == null || sub.isEmpty ? saveRoot : '$saveRoot$sep$sub';
      await Directory(dir).create(recursive: true);
      final dest = uniquePath(dir, name);
      try {
        await part.rename(dest);
      } on FileSystemException {
        await part.copy(dest);
        await part.delete();
      }
      upload.done = true;
      upload.savedPath = dest;
      onFileSaved?.call(dest, offered);
      res.headers.contentType = ContentType.json;
      res.write('{"ok":true}');
    } catch (_) {
      upload.failed = true;
      try {
        await sink.close();
      } catch (_) {}
      try {
        if (await part.exists()) await part.delete();
      } catch (_) {}
      res.statusCode = HttpStatus.badRequest;
    }
    _emit();
    await res.close();
  }
}
