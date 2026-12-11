import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickie_share/core/platform/platform_bridge.dart';
import 'package:quickie_share/features/transfer/data/datasources/save_location_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('quickie/platform');
  late Directory tmp;
  late Map<String, String?> dirs;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('quickie_save');
    dirs = {
      'download': '${tmp.path}/Download/Quickie',
      'documents': '${tmp.path}/Documents/Quickie',
      'sdcard': '${tmp.path}/sd/Android/data/q/files/Quickie',
    };
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      return switch (call.method) {
        'saveDirs' => dirs,
        'publicSaveDir' => dirs['download'],
        _ => null,
      };
    });
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() => tmp.delete(recursive: true));

  Future<SaveLocationDataSource> make() async =>
      SaveLocationDataSource(PlatformBridge(channel, true), await SharedPreferences.getInstance());

  test('Download/Quickie by default', () async {
    final s = await make();
    expect(s.choice, SaveLocation.download);
    expect(await s.root(), dirs['download']);
  });

  test('the chosen folder is used and remembered', () async {
    final s = await make();
    await s.setChoice(SaveLocation.documents);
    expect(await s.root(), dirs['documents']);
    final again = await make();
    expect(again.choice, SaveLocation.documents);
  });

  test('SD card offered only when one is in; falls back when it is gone', () async {
    final s = await make();
    expect((await s.options()).keys, containsAll([SaveLocation.download, SaveLocation.documents, SaveLocation.sdcard]));
    await s.setChoice(SaveLocation.sdcard);
    expect(await s.root(), dirs['sdcard']);
    dirs['sdcard'] = null; // card removed
    await s.setChoice(SaveLocation.sdcard);
    expect((await s.options()).containsKey(SaveLocation.sdcard), isFalse);
    expect(await s.root(), dirs['download']);
  });
}
