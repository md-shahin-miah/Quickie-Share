import 'package:flutter_test/flutter_test.dart';
import 'package:quickie_share/core/l10n/l10n.dart';
import 'package:quickie_share/core/entities/picked_file.dart';
import 'package:quickie_share/core/utils/formatters.dart';
import 'package:quickie_share/features/history/domain/entities/transfer_record.dart';
import 'package:quickie_share/features/history/domain/usecases/history_usecases.dart';
import 'package:quickie_share/features/transfer/domain/entities/nearby_device.dart';
import 'package:quickie_share/features/transfer/domain/entities/pairing.dart';
import 'package:quickie_share/features/transfer/domain/entities/transfer_view.dart';
import 'package:quickie_share/features/transfer/domain/repositories/transfer_repository.dart';
import 'package:quickie_share/features/transfer/domain/usecases/transfer_usecases.dart';

class _FakeTransfers implements TransferRepository {
  @override
  PeerQr? parseQr(String raw) => raw == 'group'
      ? const PeerQr(
          kind: QrTargetKind.group,
          peerId: 'abc',
          name: 'Rafi',
          colorIndex: 0,
          addresses: ['10.0.0.2'],
          port: 1,
          code: 'GRP48K',
        )
      : null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDiscovery implements DiscoveryRepository {
  _FakeDiscovery(this.device);
  final NearbyDevice? device;

  @override
  Future<NearbyDevice?> findByCode(String code, {Duration timeout = const Duration(seconds: 5)}) async =>
      code == 'K7P4XN' ? device : null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

TransferRecord _record(RecordDirection d, RecordOutcome o, int bytes, {int files = 2, int failed = 0}) =>
    TransferRecord(
      id: '$d$o$bytes',
      direction: d,
      peerId: null,
      peerName: 'Nadia',
      peerColor: 1,
      summary: '',
      fileCount: files,
      totalBytes: bytes,
      outcome: o,
      failedCount: failed,
      at: DateTime(2026),
    );

void main() {
  group('formatters', () {
    test('bytes', () {
      expect(Fmt.bytes(512), '512 B');
      expect(Fmt.bytes(24.9 * 1024 * 1024), '24.9 MB');
      expect(Fmt.bytes(1.4 * 1024 * 1024 * 1024), '1.4 GB');
    });
    test('countdown and plural', () {
      expect(Fmt.countdown(const Duration(minutes: 9, seconds: 42)), '9:42');
      expect(tr.nFiles(1), '1 file');
      expect(tr.nPeople(3), '3 people');
      expect(tr.nFiles(1204), '1,204 files');
    });
  });

  test('summaries read like the design', () {
    expect(summarizeCategories(List.filled(6, FileCategory.photo)), '6 photos');
    expect(
      summarizeCategories([...List.filled(12, FileCategory.photo), FileCategory.video, FileCategory.video]),
      '12 photos, 2 videos',
    );
    expect(summarizeCategories([FileCategory.video]), '1 video');
    expect(categoryForName('IMG_2041.JPG'), FileCategory.photo);
    expect(categoryForName('report.pdf'), FileCategory.document);
  });

  test('history totals count only what arrived', () {
    final totals = const ComputeHistoryTotals()([
      _record(RecordDirection.sent, RecordOutcome.completed, 100),
      _record(RecordDirection.received, RecordOutcome.completed, 50),
      _record(RecordDirection.received, RecordOutcome.partial, 30, files: 3, failed: 1),
      _record(RecordDirection.sent, RecordOutcome.cancelled, 999),
    ]);
    expect(totals.sentBytes, 100);
    expect(totals.receivedBytes, 80);
    expect(totals.files, 2 + 2 + 2);
  });

  test('transfer view maths', () {
    final t = TransferView(
      id: 'x',
      direction: TDirection.send,
      status: TStatus.transferring,
      peerName: 'Nadia',
      peerModel: '',
      peerColor: 1,
      files: const [
        TransferFileView(name: 'a.jpg', relativePath: 'a.jpg', size: 100, transferred: 100, state: TFileState.done, category: FileCategory.photo),
        TransferFileView(name: 'b.jpg', relativePath: 'b.jpg', size: 100, transferred: 6, state: TFileState.transferring, category: FileCategory.photo),
      ],
      totalBytes: 200,
      transferredBytes: 106,
      speed: 0,
      startedAt: DateTime.now(),
    );
    expect(t.fraction, closeTo(0.53, 0.001));
    expect(t.doneCount, 1);
    expect(t.summary, '2 photos');
    expect(TStatus.declined.isFinished, isTrue);
  });

  group('resolving scans and codes', () {
    final device = NearbyDevice(
      id: 'dev1',
      name: 'Nadia',
      model: 'Redmi',
      colorIndex: 1,
      host: '192.168.1.9',
      port: 47820,
      mode: DeviceMode.receiving,
      isFriend: false,
      lastSeen: DateTime.now(),
    );
    final resolve = ResolveScan(_FakeTransfers(), _FakeDiscovery(device));

    test('a non-Quickie QR is rejected', () {
      expect(resolve.fromQr('https://example.com'), isA<ScanNotRecognised>());
    });

    test('a group QR becomes a join', () {
      final r = resolve.fromQr('group');
      expect(r, isA<ScannedGroup>());
      expect((r as ScannedGroup).qr!.code, 'GRP48K');
    });

    test('typed codes are normalised and found', () async {
      final r = await resolve.fromCode('k7p 4xn');
      expect(r, isA<ScannedReceiver>());
      final target = (r as ScannedReceiver).target as CodeTarget;
      expect(target.code, 'K7P4XN');
      expect(target.displayName, 'Nadia');
    });

    test('short or unknown codes explain themselves', () async {
      expect(await resolve.fromCode('ABC'), isA<ScanNotRecognised>());
      expect(await resolve.fromCode('ZZZZZZ'), isA<ScanNotRecognised>());
    });
  });
}
