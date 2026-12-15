import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:quickie_core/quickie_core.dart';
import 'package:quickie_core/src/transfer/hashing.dart' show Sha256Stream;
import 'package:test/test.dart';

const _info = PeerInfo(name: 'Rafi', model: 'Galaxy A15', color: 0);
const _info2 = PeerInfo(name: 'Nadia', model: 'Redmi Note 13', color: 1);

Uint8List _random(int n, [int seed = 1]) {
  final r = Random(seed);
  return Uint8List.fromList(List.generate(n, (_) => r.nextInt(256)));
}

/// Forwards TCP traffic and can cut or corrupt the first connection.
class _Proxy {
  _Proxy(this.targetPort, {this.cutAfterBytes, this.flipByteAt});
  final int targetPort;
  final int? cutAfterBytes;
  final int? flipByteAt;
  late ServerSocket server;
  int connections = 0;
  int forwardedToTarget = 0;

  Future<void> start() async {
    server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((client) async {
      final n = connections++;
      final upstream = await Socket.connect(InternetAddress.loopbackIPv4, targetPort);
      var seen = 0;
      client.listen(
        (data) {
          var out = data;
          if (n == 0 && flipByteAt != null && seen <= flipByteAt! && flipByteAt! < seen + data.length) {
            out = Uint8List.fromList(data);
            out[flipByteAt! - seen] ^= 0xFF;
          }
          seen += data.length;
          forwardedToTarget += data.length;
          upstream.add(out);
          if (n == 0 && cutAfterBytes != null && seen > cutAfterBytes!) {
            client.destroy();
            upstream.destroy();
          }
        },
        onDone: () => upstream.destroy(),
        onError: (_) => upstream.destroy(),
      );
      upstream.listen(
        client.add,
        onDone: () => client.destroy(),
        onError: (_) => client.destroy(),
      );
    });
  }

  int get port => server.port;
  Future<void> close() => server.close();
}

void main() {
  late Directory tmp;
  late DeviceIdentity alice;
  late DeviceIdentity bob;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('quickie_test');
    alice = await DeviceIdentity.generate();
    bob = await DeviceIdentity.generate();
  });

  tearDown(() async {
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  Future<List<LocalFileSource>> makeFiles(Map<String, int> sizes) async {
    final src = Directory('${tmp.path}/src')..createSync(recursive: true);
    var seed = 1;
    return [
      for (final e in sizes.entries)
        () {
          final f = File('${src.path}/${e.key.replaceAll('/', '_')}');
          f.writeAsBytesSync(_random(e.value, seed++));
          f.setLastModifiedSync(DateTime(2024, 5, 6, 7, 8, 9));
          return LocalFileSource(f, relativePath: e.key);
        }(),
    ];
  }

  ReceiveServer makeServer({
    required String saveRoot,
    bool allow = true,
    bool accept = true,
    String? code,
    List<TransferJob>? jobs,
  }) => ReceiveServer(
    identity: bob,
    info: () => _info2,
    currentCode: () => code,
    allowNewFrom: (_) => allow,
    decide: (_) async => IncomingDecision(accept: accept),
    config: () => ReceiveConfig(
      saveRoot: saveRoot,
      subfolderFor: (f) => f.kind == FileKind.photo ? 'Photos' : 'Files',
    ),
    onJob: (j) => jobs?.add(j),
    preferredPort: 0,
  );

  test('pairing code helpers and QR payload round-trip', () {
    final code = newPairingCode();
    expect(code.length, 6);
    expect(code.split('').every(kCodeAlphabet.contains), isTrue);
    expect(formatCode('K7P4XN'), 'K7P 4XN');
    expect(codeTagFor('k7p4xn'), codeTagFor('K7P4XN'));
    final qr = QrPayload(
      kind: QrKind.receive,
      identityKey: List.generate(32, (i) => i),
      name: 'Rafi & co',
      color: 3,
      addresses: ['192.168.1.5', '10.0.0.2'],
      port: 47820,
      code: 'K7P4XN',
      ssid: 'DIRECT-ab',
      passphrase: 'mango42!',
    );
    final back = QrPayload.tryParse(qr.encode())!;
    expect(back.identityKey, qr.identityKey);
    expect(back.name, 'Rafi & co');
    expect(back.addresses, qr.addresses);
    expect(back.passphrase, 'mango42!');
    expect(QrPayload.tryParse('https://example.com'), isNull);
  });

  test('relative paths from peers are sanitised', () {
    expect(safeRelativePath('../../etc/passwd'), isNull);
    expect(safeRelativePath('/abs/file.txt'), 'abs/file.txt');
    expect(safeRelativePath(r'Holiday\IMG 1.jpg'), 'Holiday/IMG 1.jpg');
    expect(safeRelativePath('a/./b/c?.txt'), 'a/b/c_.txt');
    expect(safeRelativePath(''), isNull);
  });

  test('handshake: both sides derive the same verification code', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final responder = server.first.then(
      (s) => SecureChannel.respond(s, identity: bob, info: _info2),
    );
    final sock = await Socket.connect(InternetAddress.loopbackIPv4, server.port);
    final a = await SecureChannel.initiate(
      sock,
      identity: alice,
      info: _info,
      expectedPeerId: bob.id,
    );
    final b = await responder;
    expect(a.verificationCode, b.verificationCode);
    expect(a.peer.id, bob.id);
    expect(b.peer.id, alice.id);
    expect(b.peer.info.name, 'Rafi');
    await a.close();
    await b.close();
    await server.close();
  });

  test('handshake fails when the pinned identity does not match', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((s) {
      SecureChannel.respond(s, identity: bob, info: _info2).then((c) => c.close(), onError: (_) {});
    });
    final sock = await Socket.connect(InternetAddress.loopbackIPv4, server.port);
    await expectLater(
      SecureChannel.initiate(sock, identity: alice, info: _info, expectedPeerId: 'deadbeefdeadbeef'),
      throwsA(isA<HandshakeException>()),
    );
    await server.close();
  });

  test('handshake fails with a wrong pairing code', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((s) {
      SecureChannel.respond(s, identity: bob, info: _info2, pairingCode: 'K7P4XN').then((c) => c.close(), onError: (_) {});
    });
    final sock = await Socket.connect(InternetAddress.loopbackIPv4, server.port);
    await expectLater(
      SecureChannel.initiate(sock, identity: alice, info: _info, pairingCode: 'AAAAAA'),
      throwsA(isA<HandshakeException>()),
    );
    final sock2 = await Socket.connect(InternetAddress.loopbackIPv4, server.port);
    final ok = await SecureChannel.initiate(sock2, identity: alice, info: _info, pairingCode: 'k7p 4xn');
    expect(ok.peer.id, bob.id);
    await ok.close();
    await server.close();
  });

  test('sends files end to end, byte-identical, structure and dates kept', () async {
    final saveRoot = '${tmp.path}/recv';
    final jobs = <TransferJob>[];
    final server = makeServer(saveRoot: saveRoot, jobs: jobs);
    await server.start();
    final sources = await makeFiles({
      'IMG_2041.jpg': 3 * 1024 * 1024 + 123,
      'empty.txt': 0,
      'Holiday/notes.pdf': 70000,
    });
    final session = SendSession(
      identity: alice,
      myInfo: _info,
      sources: sources,
      endpoints: [Endpoint('127.0.0.1', server.port!)],
      expectedPeerId: bob.id,
    );
    await session.run();
    expect(session.job.status, TransferStatus.completed, reason: session.job.error);
    expect(session.job.doneCount, 3);

    final photo = File('$saveRoot/Photos/IMG_2041.jpg');
    expect(photo.readAsBytesSync(), sources[0].file.readAsBytesSync());
    expect(File('$saveRoot/Files/empty.txt').lengthSync(), 0);
    expect(File('$saveRoot/Holiday/notes.pdf').readAsBytesSync(), sources[2].file.readAsBytesSync());
    expect(photo.lastModifiedSync(), DateTime(2024, 5, 6, 7, 8, 9));
    expect(Directory('$saveRoot/.partial/${session.job.id}').existsSync(), isFalse);

    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(jobs.single.status, TransferStatus.completed);
    expect(jobs.single.verificationCode, session.job.verificationCode);
    await server.stop();
  });

  test('sends text alone, and text together with files', () async {
    final saveRoot = '${tmp.path}/recv';
    final jobs = <TransferJob>[];
    final offered = <String?>[];
    final server = ReceiveServer(
      identity: bob,
      info: () => _info2,
      currentCode: () => null,
      allowNewFrom: (_) => true,
      decide: (req) async {
        offered.add(req.offer.text);
        return const IncomingDecision(accept: true);
      },
      config: () => ReceiveConfig(saveRoot: saveRoot, subfolderFor: (_) => 'Files'),
      onJob: jobs.add,
      preferredPort: 0,
    );
    await server.start();
    const wifi = 'Wi-Fi: Home_5G\nPassword: mango42x \u{1F96D} https://example.com/a?b=c';
    final textOnly = SendSession(
      identity: alice,
      myInfo: _info,
      sources: const [],
      text: wifi,
      endpoints: [Endpoint('127.0.0.1', server.port!)],
      expectedPeerId: bob.id,
    );
    await textOnly.run();
    expect(textOnly.job.status, TransferStatus.completed, reason: textOnly.job.error);

    final sources = await makeFiles({'notes.pdf': 5000});
    final both = SendSession(
      identity: alice,
      myInfo: _info,
      sources: sources,
      text: 'Here are the notes',
      endpoints: [Endpoint('127.0.0.1', server.port!)],
      expectedPeerId: bob.id,
    );
    await both.run();
    expect(both.job.status, TransferStatus.completed, reason: both.job.error);
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(offered, [wifi, 'Here are the notes']);
    expect(jobs.map((j) => j.offer.text), [wifi, 'Here are the notes']);
    expect(jobs.every((j) => j.status == TransferStatus.completed), isTrue);
    expect(File('$saveRoot/Files/notes.pdf').readAsBytesSync(), sources[0].file.readAsBytesSync());
    await server.stop();
  });

  test('an offer with oversized or non-string text is rejected', () {
    final ok = TransferOffer(transferId: 'a1b2c3d4', files: const [], text: 'hi');
    expect(TransferOffer.fromJson(ok.toJson()).text, 'hi');
    expect(TransferOffer.fromJson(const TransferOffer(transferId: 'a1b2c3d4', files: []).toJson()).text, isNull);
    expect(
      () => TransferOffer.fromJson({'id': 'a1b2c3d4', 'files': const [], 't': 'x' * (TransferOffer.maxText + 1)}),
      throwsFormatException,
    );
    expect(() => TransferOffer.fromJson({'id': 'a1b2c3d4', 'files': const [], 't': 42}), throwsFormatException);
  });

  test('a file that shrinks or vanishes after the offer fails instead of hanging', () async {
    final saveRoot = '${tmp.path}/recv';
    final jobs = <TransferJob>[];
    final server = makeServer(saveRoot: saveRoot, jobs: jobs);
    await server.start();
    final made = await makeFiles({'shrunk.png': 120538, 'gone.jpg': 5000, 'ok.txt': 70000});
    // Offered at a bigger size than the file now has, like a photo that was
    // overwritten after it was picked; and one deleted after picking.
    final shrunk = LocalFileSource(made[0].file, relativePath: 'shrunk.png', size: 147447);
    final gone = LocalFileSource(made[1].file, relativePath: 'gone.jpg', size: 5000);
    made[1].file.deleteSync();
    final session = SendSession(
      identity: alice,
      myInfo: _info,
      sources: [shrunk, gone, made[2]],
      endpoints: [Endpoint('127.0.0.1', server.port!)],
    );
    var sawReconnecting = false;
    session.job.changes.listen((j) {
      if (j.status == TransferStatus.reconnecting) sawReconnecting = true;
    });
    await session.run().timeout(const Duration(seconds: 20));
    expect(sawReconnecting, isFalse);
    expect(session.job.status, TransferStatus.failed);
    expect(session.job.failedCount, 2);
    expect(session.job.doneCount, 1);
    expect(File('$saveRoot/Files/ok.txt').readAsBytesSync(), made[2].file.readAsBytesSync());
    expect(File('$saveRoot/Photos/shrunk.png').existsSync(), isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(jobs.single.status, TransferStatus.failed);
    expect(jobs.single.failedCount, 2);
    await server.stop();
  });

  test('a declined transfer reports declined', () async {
    final server = makeServer(saveRoot: '${tmp.path}/recv', accept: false);
    await server.start();
    final session = SendSession(
      identity: alice,
      myInfo: _info,
      sources: await makeFiles({'a.jpg': 10}),
      endpoints: [Endpoint('127.0.0.1', server.port!)],
    );
    await session.run();
    expect(session.job.status, TransferStatus.declined);
    await server.stop();
  });

  test('a device that is not visible refuses strangers', () async {
    final server = makeServer(saveRoot: '${tmp.path}/recv', allow: false);
    await server.start();
    final session = SendSession(
      identity: alice,
      myInfo: _info,
      sources: await makeFiles({'a.jpg': 10}),
      endpoints: [Endpoint('127.0.0.1', server.port!)],
    );
    await session.run();
    expect(session.job.status, TransferStatus.declined);
    expect(session.job.error, contains('not visible'));
    await server.stop();
  });

  test('resumes after the connection drops instead of starting again', () async {
    final saveRoot = '${tmp.path}/recv';
    final server = makeServer(saveRoot: saveRoot);
    await server.start();
    const size = 6 * 1024 * 1024;
    final proxy = _Proxy(server.port!, cutAfterBytes: 3 * 1024 * 1024);
    await proxy.start();
    final sources = await makeFiles({'VID_0193.mp4': size});
    final session = SendSession(
      identity: alice,
      myInfo: _info,
      sources: sources,
      endpoints: [Endpoint('127.0.0.1', proxy.port)],
    );
    var sawReconnecting = false;
    session.job.changes.listen((j) {
      if (j.status == TransferStatus.reconnecting) sawReconnecting = true;
    });
    await session.run().timeout(const Duration(seconds: 40));
    expect(session.job.status, TransferStatus.completed, reason: session.job.error);
    expect(sawReconnecting, isTrue);
    expect(proxy.connections, greaterThanOrEqualTo(2));
    // Resumed, not restarted: far less than two full copies went through.
    expect(proxy.forwardedToTarget, lessThan(size * 1.6));
    expect(File('$saveRoot/Files/VID_0193.mp4').readAsBytesSync(), sources[0].file.readAsBytesSync());
    await proxy.close();
    await server.stop();
  });

  test('a tampered frame is rejected and the file still arrives intact', () async {
    final saveRoot = '${tmp.path}/recv';
    final server = makeServer(saveRoot: saveRoot);
    await server.start();
    final proxy = _Proxy(server.port!, flipByteAt: 2 * 1024 * 1024);
    await proxy.start();
    final sources = await makeFiles({'doc.pdf': 4 * 1024 * 1024});
    final session = SendSession(
      identity: alice,
      myInfo: _info,
      sources: sources,
      endpoints: [Endpoint('127.0.0.1', proxy.port)],
    );
    await session.run().timeout(const Duration(seconds: 40));
    expect(session.job.status, TransferStatus.completed, reason: session.job.error);
    expect(File('$saveRoot/Files/doc.pdf').readAsBytesSync(), sources[0].file.readAsBytesSync());
    await proxy.close();
    await server.stop();
  });

  test('group send delivers to every member at once', () async {
    final host = GroupHost(identity: alice, info: _info, code: 'GRP48K');
    await host.start(preferredPort: 0);
    final carol = await DeviceIdentity.generate();
    final joins = [
      GroupJoin(
        identity: bob,
        info: _info2,
        endpoints: [Endpoint('127.0.0.1', host.port!)],
        expectedHostId: alice.id,
        config: ReceiveConfig(saveRoot: '${tmp.path}/bob'),
      ),
      GroupJoin(
        identity: carol,
        info: const PeerInfo(name: 'Sumi', model: 'Pixel', color: 2),
        endpoints: [Endpoint('127.0.0.1', host.port!)],
        code: 'grp48k',
        config: ReceiveConfig(saveRoot: '${tmp.path}/carol'),
      ),
    ];
    for (final j in joins) {
      await j.connect();
    }
    for (var i = 0; i < 50 && host.members.length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(host.members.length, 2);
    final waits = joins.map((j) => j.waitForTransfer()).toList();
    final sources = await makeFiles({'clip.mp4': 2 * 1024 * 1024 + 5});
    final sessions = host.sendToAll(sources);
    final recvJobs = await Future.wait(waits);
    for (final s in sessions) {
      if (!s.job.status.isFinished) {
        await s.job.changes.firstWhere((j) => j.status.isFinished).timeout(const Duration(seconds: 20));
      }
      expect(s.job.status, TransferStatus.completed, reason: s.job.error);
    }
    for (final job in recvJobs) {
      if (!job!.status.isFinished) {
        await job.changes.firstWhere((j) => j.status.isFinished);
      }
    }
    for (final who in ['bob', 'carol']) {
      expect(File('${tmp.path}/$who/clip.mp4').readAsBytesSync(), sources[0].file.readAsBytesSync());
    }
    await host.close();
  });

  test('browser transfer: download offered files and upload new ones', () async {
    final saveRoot = '${tmp.path}/web';
    final server = WebShareServer(saveRoot: saveRoot, deviceName: 'Rafi <phone>');
    await server.start(preferredPort: 0);
    final sources = await makeFiles({'photo.jpg': 300000});
    server.offer(sources);
    final client = HttpClient();
    final base = 'http://127.0.0.1:${server.port}/${server.token}';

    Future<HttpClientResponse> get(String url) async => (await client.getUrl(Uri.parse(url))).close();

    expect((await get('http://127.0.0.1:${server.port}/wrong')).statusCode, 404);
    final page = await get(base);
    final html = await utf8.decodeStream(page);
    expect(html, contains('Rafi &lt;phone&gt;'));
    final list = jsonDecode(await utf8.decodeStream(await get('$base/files'))) as List;
    expect(list.single['name'], 'photo.jpg');
    final dl = await get('$base/file/0');
    final bytes = await dl.fold<List<int>>([], (a, b) => a..addAll(b));
    expect(bytes, sources[0].file.readAsBytesSync());

    final payload = _random(123456, 9);
    final put = await client.putUrl(Uri.parse('$base/upload?name=${Uri.encodeQueryComponent('../report.pdf')}'));
    put.contentLength = payload.length;
    put.add(payload);
    final putRes = await put.close();
    expect(putRes.statusCode, 200);
    expect(File('$saveRoot/report.pdf').readAsBytesSync(), payload);
    client.close();
    await server.stop();
  });

  test('background hashing matches SHA-256, in order, across parallel streams', () async {
    final a = _random(20 * 1024 * 1024 + 123, 3); // past the 8 MiB catch-up point
    final b = _random(70000, 4);
    final ha = Sha256Stream();
    final hb = Sha256Stream();
    for (var i = 0; i < a.length; i += 1 << 20) {
      await ha.add(Uint8List.sublistView(a, i, min(i + (1 << 20), a.length)));
      if (i == 0) await hb.add(b);
    }
    expect(await ha.close(), crypto.sha256.convert(a).bytes);
    expect(await ha.close(), crypto.sha256.convert(a).bytes); // closing again is harmless
    expect(await hb.close(), crypto.sha256.convert(b).bytes);
    expect(await Sha256Stream().close(), crypto.sha256.convert(const []).bytes);
  });

  test('browser page language: menu choice, then browser, then phone', () async {
    expect(pickWebLanguage(acceptLanguage: 'bn-BD,bn;q=0.9,en;q=0.8'), 'bn');
    expect(pickWebLanguage(acceptLanguage: 'fr-FR,hi;q=0.5,en;q=0.7'), 'en');
    expect(pickWebLanguage(acceptLanguage: 'fr-FR', fallback: 'pt'), 'pt');
    expect(pickWebLanguage(requested: 'UR', acceptLanguage: 'bn'), 'ur');
    expect(pickWebLanguage(requested: 'xx', acceptLanguage: 'zz', fallback: 'qq'), 'en');

    final server = WebShareServer(saveRoot: '${tmp.path}/web', deviceName: 'Rafi', language: 'hi');
    await server.start(preferredPort: 0);
    final client = HttpClient();
    final base = 'http://127.0.0.1:${server.port}/${server.token}';
    Future<String> page(String url, [String? accept]) async {
      final req = await client.getUrl(Uri.parse(url));
      if (accept != null) req.headers.set(HttpHeaders.acceptLanguageHeader, accept);
      return utf8.decodeStream(await req.close());
    }

    final bengali = await page(base, 'bn-BD,bn;q=0.9');
    expect(bengali, contains('lang="bn" dir="ltr"'));
    expect(bengali, contains('Rafi-এর সাথে যুক্ত'));
    // A browser asking for a language Quickie lacks gets the phone's.
    expect(await page(base, 'fr-FR'), contains('lang="hi"'));
    // The menu's choice wins; Urdu reads right to left.
    expect(await page('$base?lang=ur', 'bn'), contains('lang="ur" dir="rtl"'));
    client.close();
    await server.stop();
  });
}
