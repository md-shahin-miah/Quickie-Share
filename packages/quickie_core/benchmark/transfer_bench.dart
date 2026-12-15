// Transfer speed over loopback, sender and receiver on separate isolates
// (each phone has its own CPU, so they must not share one thread here).
//
//   dart compile exe benchmark/transfer_bench.dart -o build/bench.exe
//   build/bench.exe            # all scenarios
//   build/bench.exe small      # one of: small, photos, large
//
// Desktop numbers are not phone numbers (encryption here is pure Dart; on a
// phone it is native), but before/after comparisons on one machine show what
// a change to the engine is worth.
import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:quickie_core/quickie_core.dart';

const _mb = 1024 * 1024;

const _scenarios = {
  'small': (500, 32 * 1024), // 500 x 32 KB: per-file overhead
  'photos': (60, 3 * _mb), // 60 x 3 MB: a photo folder
  'large': (1, 300 * _mb), // one 300 MB video: raw throughput
};

Future<void> main(List<String> args) async {
  final pick = args.isEmpty ? _scenarios.keys.toList() : args;
  for (final name in pick) {
    final s = _scenarios[name];
    if (s == null) {
      stderr.writeln('Unknown scenario $name');
      exit(2);
    }
    await _run(name, s.$1, s.$2);
  }
}

Future<void> _run(String name, int count, int size) async {
  final tmp = await Directory.systemTemp.createTemp('qbench');
  try {
    final src = Directory('${tmp.path}/src')..createSync();
    final block = Uint8List(min(size, 4 * _mb));
    final r = Random(7);
    for (var i = 0; i < block.length; i++) {
      block[i] = r.nextInt(256);
    }
    final sources = <FileSource>[];
    for (var i = 0; i < count; i++) {
      final f = File('${src.path}/f$i.bin');
      final sink = f.openSync(mode: FileMode.write);
      var left = size;
      while (left > 0) {
        final n = min(left, block.length);
        block[0] = i & 0xFF; // files differ
        sink.writeFromSync(block, 0, n);
        left -= n;
      }
      sink.closeSync();
      sources.add(LocalFileSource(f, relativePath: 'f$i.bin'));
    }

    final ready = ReceivePort();
    final iso = await Isolate.spawn(_receiver, (ready.sendPort, '${tmp.path}/dst'));
    final port = await ready.first as int;

    final me = await DeviceIdentity.generate();
    final session = SendSession(
      identity: me,
      myInfo: const PeerInfo(name: 'Bench', model: 'PC', color: 0),
      sources: sources,
      endpoints: [Endpoint('127.0.0.1', port)],
    );
    final sw = Stopwatch()..start();
    await session.run();
    sw.stop();
    iso.kill(priority: Isolate.immediate);

    final total = count * size;
    final secs = sw.elapsedMicroseconds / 1e6;
    final status = session.job.status.name;
    stdout.writeln(
      '${name.padRight(7)} ${'$count x ${_human(size)}'.padRight(14)} '
      '${secs.toStringAsFixed(2).padLeft(7)} s  '
      '${(total / _mb / secs).toStringAsFixed(1).padLeft(6)} MB/s  '
      '${(count / secs).toStringAsFixed(0).padLeft(5)} files/s  $status',
    );
  } finally {
    await tmp.delete(recursive: true);
  }
}

String _human(int n) => n >= _mb ? '${n ~/ _mb} MB' : '${n ~/ 1024} KB';

Future<void> _receiver((SendPort, String) args) async {
  final (reply, saveRoot) = args;
  final server = ReceiveServer(
    identity: await DeviceIdentity.generate(),
    info: () => const PeerInfo(name: 'Sink', model: 'PC', color: 1),
    currentCode: () => null,
    allowNewFrom: (_) => true,
    decide: (_) async => const IncomingDecision(accept: true),
    config: () => ReceiveConfig(saveRoot: saveRoot),
    onJob: (_) {},
    preferredPort: 0,
  );
  await server.start();
  reply.send(server.port);
}
