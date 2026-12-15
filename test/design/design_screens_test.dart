// Renders every designed screen with the real router, theme and fonts, and
// sample data taken from the design PDF, so the result can be compared with
// docs/Quickie UI Design.pdf.
//
// Run: flutter test test/design --update-goldens
// Images land in build/design/.
@Tags(['design'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quickie_share/core/di/injection.dart';
import 'package:quickie_share/core/l10n/l10n.dart';
import 'package:quickie_share/core/entities/hotspot_problem.dart';
import 'package:quickie_share/core/entities/picked_file.dart';
import 'package:quickie_share/core/router/app_router.dart';
import 'package:quickie_share/core/theme/app_theme.dart';
import 'package:quickie_share/features/connectivity/domain/entities/connection_status.dart';
import 'package:quickie_share/features/connectivity/presentation/providers/connectivity_provider.dart';
import 'package:quickie_share/features/connectivity/presentation/widgets/turn_on_sheet.dart';
import 'package:quickie_share/features/files/domain/entities/media_item.dart';
import 'package:quickie_share/features/files/presentation/providers/media_providers.dart';
import 'package:quickie_share/features/friends/domain/entities/friend.dart';
import 'package:quickie_share/features/friends/presentation/providers/friends_provider.dart';
import 'package:quickie_share/features/group_share/domain/entities/group_state.dart';
import 'package:quickie_share/features/group_share/presentation/providers/group_providers.dart';
import 'package:quickie_share/features/history/domain/entities/transfer_record.dart';
import 'package:quickie_share/features/onboarding/presentation/screens/permissions_screen.dart';
import 'package:quickie_share/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:quickie_share/features/history/presentation/providers/history_provider.dart';
import 'package:quickie_share/features/phone_clone/domain/entities/clone.dart';
import 'package:quickie_share/features/phone_clone/presentation/providers/phone_clone_provider.dart';
import 'package:quickie_share/features/profile/domain/entities/user_profile.dart';
import 'package:quickie_share/features/profile/presentation/providers/profile_provider.dart';
import 'package:quickie_share/features/transfer/domain/entities/nearby_device.dart';
import 'package:quickie_share/features/transfer/domain/entities/pairing.dart';
import 'package:quickie_share/features/transfer/domain/entities/transfer_view.dart';
import 'package:quickie_share/features/transfer/presentation/providers/transfer_providers.dart';
import 'package:quickie_share/features/transfer/presentation/widgets/incoming_offer_sheet.dart';
import 'package:quickie_share/features/web_share/domain/entities/web_share_state.dart';
import 'package:quickie_share/features/web_share/presentation/providers/web_share_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _mb = 1024 * 1024;

class _Profile extends ProfileNotifier {
  @override
  UserProfile build() => const UserProfile(
    name: 'Rafi',
    colorIndex: 0,
    deviceModel: "Rafi's phone",
    onboarded: true,
  );
}

final _now = DateTime.now();

class _Friends extends FriendsNotifier {
  @override
  List<Friend> build() => [
    Friend(id: 'nadia', name: 'Nadia', model: 'Android 14', colorIndex: 1, addedAt: _now),
    Friend(id: 'arif', name: 'Arif', model: 'Android 15', colorIndex: 5, addedAt: _now),
    Friend(id: 'sumi', name: 'Sumi', model: 'Android 16', colorIndex: 3, addedAt: _now),
  ];
}

TransferRecord _rec(String id, RecordDirection d, String name, int color, String summary, int bytes,
        DateTime at, {RecordOutcome o = RecordOutcome.completed, int failed = 0, bool pc = false}) =>
    TransferRecord(
      id: id,
      direction: d,
      peerId: name.toLowerCase(),
      peerName: name,
      peerColor: color,
      summary: summary,
      fileCount: 6,
      totalBytes: bytes,
      outcome: o,
      failedCount: failed,
      at: at,
      isComputer: pc,
    );

class _History extends HistoryNotifier {
  @override
  List<TransferRecord> build() {
    final today = DateTime(_now.year, _now.month, _now.day, 14, 13);
    final y = _now.subtract(const Duration(days: 1));
    return [
      _rec('1', RecordDirection.sent, 'Nadia', 1, '6 photos', (24.9 * _mb).round(), today),
      _rec('2', RecordDirection.received, 'Arif', 5, '12 photos, 2 videos', (1.4 * 1024 * _mb).round(),
          today.subtract(const Duration(minutes: 21))),
      _rec('3', RecordDirection.sent, 'Nadia', 1, '42 photos', 318 * _mb, y),
      _rec('4', RecordDirection.received, 'Arif', 5, '1 video', (1.2 * 1024 * _mb).round(), y),
      _rec('5', RecordDirection.sent, 'Office PC', 3, '12 files', 86 * _mb,
          _now.subtract(const Duration(days: 3)), o: RecordOutcome.partial, failed: 1, pc: true),
    ];
  }
}

NearbyDevice _dev(String id, String name, String model, int color, {bool sameWifi = true, bool friend = false}) =>
    NearbyDevice(
      id: id,
      name: name,
      model: model,
      colorIndex: color,
      port: 47820,
      mode: DeviceMode.receiving,
      isFriend: friend,
      lastSeen: _now,
      host: sameWifi ? '192.168.1.9' : null,
      bleAddress: sameWifi ? null : 'AA:BB',
    );

class _Nearby extends NearbyNotifier {
  @override
  List<NearbyDevice> build() => [
    _dev('nadia', 'Nadia', 'Android 14', 1, friend: true),
    _dev('arif', 'Arif', 'Android 15', 5, sameWifi: false),
  ];
}

TransferFileView _f(String name, double mb, TFileState s, [double frac = 1]) => TransferFileView(
  name: name,
  relativePath: name,
  size: (mb * _mb).round(),
  transferred: s == TFileState.done ? (mb * _mb).round() : (mb * _mb * frac).round(),
  state: s,
  category: categoryForName(name),
);

final _sending = TransferView(
  id: 'send1',
  direction: TDirection.send,
  status: TStatus.transferring,
  peerId: 'nadia',
  peerName: 'Nadia',
  peerModel: 'Android 14',
  peerColor: 1,
  files: [
    _f('IMG_2041.jpg', 4.2, TFileState.done),
    _f('IMG_2042.jpg', 3.9, TFileState.done),
    _f('IMG_2044.jpg', 4.1, TFileState.done),
    _f('IMG_2046.jpg', 4.3, TFileState.transferring, 0.29),
    _f('IMG_2047.jpg', 4.4, TFileState.waiting, 0),
    _f('IMG_2048.jpg', 4.0, TFileState.waiting, 0),
  ],
  totalBytes: (24.9 * _mb).round(),
  transferredBytes: (13.3 * _mb).round(),
  speed: 31.4 * _mb,
  remaining: const Duration(seconds: 1),
  startedAt: _now.subtract(const Duration(seconds: 1)),
);

final _done = TransferView(
  id: 'done1',
  direction: TDirection.send,
  status: TStatus.completed,
  peerId: 'nadia',
  peerName: 'Nadia',
  peerModel: 'Android 14',
  peerColor: 1,
  files: [for (final n in ['IMG_2041.jpg', 'IMG_2042.jpg', 'IMG_2044.jpg', 'IMG_2046.jpg', 'IMG_2047.jpg', 'IMG_2048.jpg']) _f(n, 4.15, TFileState.done)],
  totalBytes: (24.9 * _mb).round(),
  transferredBytes: (24.9 * _mb).round(),
  speed: 0,
  startedAt: _now.subtract(const Duration(milliseconds: 800)),
  finishedAt: _now,
);

final _reconnecting = TransferView(
  id: 'recv1',
  direction: TDirection.receive,
  status: TStatus.reconnecting,
  peerId: 'arif',
  peerName: 'Arif',
  peerModel: 'Android 15',
  peerColor: 5,
  files: [
    _f('IMG_8830.jpg', 5.1, TFileState.done),
    _f('VID_0193.mp4', 980, TFileState.waiting, 0.61),
    _f('IMG_8834.jpg', 4.8, TFileState.waiting, 0),
  ],
  totalBytes: (1.4 * 1024 * _mb).round(),
  transferredBytes: 668 * _mb,
  speed: 0,
  startedAt: _now,
  lostAt: _now,
);

class _Transfers extends TransfersNotifier {
  @override
  List<TransferView> build() => _videoTransfers ?? [_sending, _done, _reconnecting, _textReceived];
}

const _wifiNote = 'Home Wi-Fi: Rafi_Home_5G\nPassword: mango42x\n\nThe recipe is here: https://example.com/recipes/biryani';

final _textReceived = TransferView(
  id: 'txt1',
  direction: TDirection.receive,
  status: TStatus.completed,
  peerId: 'arif',
  peerName: 'Arif',
  peerModel: 'Android 15',
  peerColor: 5,
  files: const [],
  totalBytes: 0,
  transferredBytes: 0,
  speed: 0,
  startedAt: _now,
  finishedAt: _now,
  text: _wifiNote,
);

// Foreground service video (QUICKIE_VIDEO=1): a 2.5 GB video send at a given
// progress, drawn by the real transfer screens.
List<TransferView>? _videoTransfers;
Map<String, PickedFile>? _videoSelection;

const _videoFiles = [('VID_20261204_1832.mp4', 1240.0), ('VID_20261206_0915.mp4', 860.0), ('VID_20261208_2047.mp4', 410.0)];

TransferView _videoSend(double p) {
  final total = _videoFiles.fold<double>(0, (a, f) => a + f.$2);
  var left = total * p;
  final files = <TransferFileView>[];
  for (final (name, mb) in _videoFiles) {
    if (left >= mb) {
      files.add(_f(name, mb, p >= 1 ? TFileState.done : TFileState.done));
      left -= mb;
    } else if (left > 0) {
      files.add(_f(name, mb, TFileState.transferring, left / mb));
      left = 0;
    } else {
      files.add(_f(name, mb, TFileState.waiting, 0));
    }
  }
  const speed = 38.6 * _mb;
  final done = p >= 1;
  return TransferView(
    id: 'vid',
    direction: TDirection.send,
    status: done ? TStatus.completed : TStatus.transferring,
    peerId: 'nadia',
    peerName: 'Nadia',
    peerModel: 'Android 14',
    peerColor: 1,
    files: files,
    totalBytes: (total * _mb).round(),
    transferredBytes: (total * p * _mb).round(),
    speed: done ? 0 : speed,
    remaining: done ? null : Duration(seconds: ((total * (1 - p) * _mb) / speed).round()),
    startedAt: _now.subtract(Duration(seconds: (total * p / 38.6).round())),
    finishedAt: done ? _now : null,
  );
}

class _Receive extends ReceiveModeNotifier {
  @override
  Future<ReceiveInfo> build() async => ReceiveInfo(
    code: 'K7P4XN',
    qrData: 'quickie://receive?v=1&k=AAAA&n=Rafi&c=0&a=192.168.1.5&p=47820&code=K7P4XN',
    addresses: const ['192.168.1.5'],
    port: 47820,
    // From when the screen is built (not the test start), so the countdown
    // reads 9:42 however long the run takes.
    visibleUntil: DateTime.now().add(const Duration(minutes: 9, seconds: 42, milliseconds: 600)),
    phoneHotspotOn: _phoneHotspotOn,
    // Receive always opens its hotspot (unless it cannot: 3.6).
    hotspotSsid: _hotspotProblem == null ? 'AndroidShare_4821' : null,
    hotspotPassphrase: _hotspotProblem == null ? 'mango42x' : null,
    hotspotProblem: _hotspotProblem,
  );
}

/// Receive with the phone's own hotspot already on (3.5).
var _phoneHotspotOn = false;

/// Receive whose hotspot could not open (3.6).
HotspotProblem? _hotspotProblem;

/// An Android 10 phone with Location off and Bluetooth off (3.7).
var _oldPhoneOff = false;

class _Selection extends SelectionNotifier {
  @override
  SelectionState build() => SelectionState(
    files: _videoSelection ?? {
      for (var i = 0; i < 6; i++)
        'k$i': PickedFile(
          key: 'k$i',
          name: 'IMG_20${41 + i}.jpg',
          path: '/x',
          size: (4.15 * _mb).round(),
          category: FileCategory.photo,
        ),
    },
  );
}

class _MediaList extends MediaListNotifier {
  _MediaList(super.category);
  @override
  MediaListState build() {
    final today = _now;
    final yesterday = _now.subtract(const Duration(days: 1));
    return MediaListState(
      done: true,
      items: [
        for (var i = 0; i < 6; i++)
          MediaItem(id: 't$i', category: i == 4 ? MediaCategory.videos : MediaCategory.photos, createdAt: today, durationSec: 42),
        for (var i = 0; i < 3; i++)
          MediaItem(id: 'y$i', category: i == 2 ? MediaCategory.videos : MediaCategory.photos, createdAt: yesterday, durationSec: 18),
      ],
    );
  }
}

class _Clone extends PhoneCloneNotifier {
  @override
  CloneState build() => CloneState(
    loading: false,
    inventory: const CloneInventory(
      photos: MediaTotals(3812, 12100 * _mb),
      videos: MediaTotals(214, 2100 * _mb),
      music: MediaTotals(306, 1900 * _mb),
      contacts: 418,
      apps: 47,
    ),
    documents: [
      for (var i = 0; i < 88; i++)
        PickedFile(key: 'd$i', name: 'doc$i.pdf', path: '/x', size: (320 / 88 * _mb).round(), category: FileCategory.document),
    ],
    target: NearbyTarget(_dev('a35', 'My new phone', '', 3)),
  );
}

class _Group extends GroupHostNotifier {
  @override
  Future<GroupHostState> build() async => const GroupHostState(
    code: 'GRP48K',
    qrData: 'quickie://group?v=1&k=AAAA&n=Rafi&c=0&a=192.168.1.5&p=47830&code=GRP48K',
    joining: 1,
    members: [
      GroupMemberView(id: '1', name: 'Nadia', colorIndex: 1),
      GroupMemberView(id: '2', name: 'Arif', colorIndex: 5),
      GroupMemberView(id: '3', name: 'Sumi', colorIndex: 3),
      GroupMemberView(id: '4', name: 'Tanvir', colorIndex: 2),
      GroupMemberView(id: '5', name: 'Mitu', colorIndex: 0),
    ],
  );
}

class _Web extends WebShareNotifier {
  @override
  Future<WebShareState> build() async => const WebShareState(
    urls: ['192.168.49.1:8080/k7p2'],
    clients: 0,
    uploads: [],
    offeredCount: 0,
    offeredBytes: 0,
    downloads: 0,
    hotspotSsid: 'AndroidShare_4821',
    hotspotPassphrase: 'mango42x',
  );
}

class _Connection extends ConnectionCheckNotifier {
  @override
  Future<ConnectionStatus> build() async => _status();

  @override
  Future<ConnectionStatus> refresh() async => _status();

  ConnectionStatus _status() => _oldPhoneOff
      ? const ConnectionStatus(
          wifiEnabled: true,
          onWifi: true,
          nearby: PermissionStatusX.notNeeded,
          media: PermissionStatusX.granted,
          bluetoothSupported: true,
          bluetoothEnabled: false,
          location: PermissionStatusX.granted,
          locationOn: false,
          locationForHotspot: true,
          locationForScan: true,
        )
      : const ConnectionStatus(
          wifiEnabled: true,
          onWifi: true,
          nearby: PermissionStatusX.granted,
          media: PermissionStatusX.granted,
          bluetoothSupported: true,
          bluetoothEnabled: false,
        );
}

/// The app theme plus test-only fallbacks for scripts the app font lacks.
ThemeData _withScriptFonts(ThemeData t) => t.copyWith(
  textTheme: t.textTheme.apply(fontFamilyFallback: const ['ScriptIndic', 'ScriptArabic']),
);

Future<void> _loadFonts() async {
  for (final (family, file) in [('ScriptIndic', 'C:/Windows/Fonts/Nirmala.ttc'), ('ScriptArabic', 'C:/Windows/Fonts/arial.ttf')]) {
    final f = File(file);
    if (f.existsSync()) {
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  }
  final jakarta = FontLoader('PlusJakartaSans');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    jakarta.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf'));
  }
  await jakarta.load();
  final root = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['USERPROFILE']}/flutter';
  final icons = File('$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
  await loader.load();
}

void main() {
  late ProviderContainer container;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({
      'profile.name': 'Rafi',
      'profile.onboarded': true,
    });
    await configureDependencies();
    await _loadFonts();
  });

  Future<void> shoot(WidgetTester tester, String name, String location,
      {Widget? overlay, String dir = '../../build/design', double topInset = 0, String? lang,
      Size physical = const Size(1170, 2532), double dpr = 3}) async {
    tester.view.physicalSize = physical;
    tester.view.devicePixelRatio = dpr;
    if (topInset > 0) {
      tester.view.padding = FakeViewPadding(top: topInset);
      tester.view.viewPadding = FakeViewPadding(top: topInset);
    }
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        profileProvider.overrideWith(_Profile.new),
        friendsProvider.overrideWith(_Friends.new),
        historyProvider.overrideWith(_History.new),
        nearbyProvider.overrideWith(_Nearby.new),
        transfersProvider.overrideWith(_Transfers.new),
        receiveModeProvider.overrideWith(_Receive.new),
        selectionProvider.overrideWith(_Selection.new),
        for (final c in MediaCategory.values)
          mediaListProvider(c).overrideWith(() => _MediaList(c)),
        mediaCountsProvider.overrideWith(
          (ref) async => const MediaCounts({
            MediaCategory.photos: 1204,
            MediaCategory.videos: 86,
            MediaCategory.music: 312,
          }, hasAccess: true),
        ),
        phoneCloneProvider.overrideWith(_Clone.new),
        groupHostProvider.overrideWith(_Group.new),
        webShareProvider.overrideWith(_Web.new),
        connectionCheckProvider.overrideWith(_Connection.new),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    router.go(location);
    // Draw real, blurred shadows like the phone does (tests draw them solid by
    // default, which hides how cards actually look).
    debugDisableShadows = false;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: lang == null ? AppTheme.light() : _withScriptFonts(AppTheme.light()),
          locale: lang == null ? null : Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          routerConfig: router,
          builder: (c, child) {
            if (lang != null) setStrings(AppLocalizations.of(c));
            return Stack(children: [child!, ?overlay]);
          },
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    try {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$dir/$name.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  }

  final screens = <(String, String)>[
    ('1.2_profile', Routes.editProfile),
    ('2.1_home', Routes.home),
    ('2.2_select_files', Routes.select),
    ('2.3_send_to', Routes.sendTo),
    ('2.4_sending', Routes.transfer('send1')),
    ('2.5_complete', Routes.transferDone('done1')),
    ('3.1_receive', Routes.receive),
    ('3.3_reconnecting', Routes.transfer('recv1')),
    ('3.4_connection_help', Routes.help),
    ('4.1_phone_clone', Routes.phoneClone),
    ('4.2_share_to_pc', Routes.sharePc),
    ('4.3_group_share', Routes.group),
    ('4.4_history', Routes.history),
    ('4.5_settings', Routes.settings),
    ('5.2_text_received', Routes.transferDone('txt1')),
  ];
  for (final (name, loc) in screens) {
    testWidgets(name, (t) => shoot(t, name, loc));
  }

  // Frames for the foreground service video (tool/fgs_video.py):
  //   QUICKIE_VIDEO=1 flutter test test/design --update-goldens --plain-name video
  final video = Platform.environment.containsKey('QUICKIE_VIDEO');
  final videoScreens = <(String, String, double?)>[
    ('v_home', Routes.home, null),
    ('v_select', Routes.select, null),
    ('v_send_to', Routes.sendTo, null),
    for (final p in [0.02, 0.08, 0.14, 0.20, 0.26, 0.84, 0.90, 0.96]) ('v_send_${(p * 100).round()}', Routes.transfer('vid'), p),
    ('v_done', Routes.transferDone('vid'), 1.0),
  ];
  for (final (name, loc, p) in videoScreens) {
    testWidgets('video $name', skip: !video, (t) async {
      _videoSelection = {
        for (final (n, mb) in _videoFiles)
          n: PickedFile(key: n, name: n, path: '/x', size: (mb * _mb).round(), category: FileCategory.video),
      };
      _videoTransfers = p == null ? null : [_videoSend(p)];
      addTearDown(() {
        _videoSelection = null;
        _videoTransfers = null;
      });
      await shoot(t, name, loc, dir: '../../build/video', topInset: 72);
    });
  }

  // Store screenshots (tool/store_assets_test.dart) leave room for a status bar:
  //   QUICKIE_STORE=1 flutter test test/design --update-goldens --plain-name store
  final store = Platform.environment.containsKey('QUICKIE_STORE');
  for (final (name, loc) in [
    ('2.1_home', Routes.home),
    ('2.3_send_to', Routes.sendTo),
    ('2.4_sending', Routes.transfer('send1')),
    ('3.1_receive', Routes.receive),
    ('4.1_phone_clone', Routes.phoneClone),
  ]) {
    testWidgets('store $name', skip: !store, (t) => shoot(t, name, loc, dir: '../../build/store', topInset: 72));
  }

  // Key screens in every language (Bengali, Hindi and Urdu use the Windows
  // fonts Nirmala UI and Arial, standing in for the phone's own fonts):
  //   QUICKIE_LANG=1 flutter test test/design --update-goldens --plain-name lang
  final langs = Platform.environment.containsKey('QUICKIE_LANG');
  for (final (code, _) in kLanguages) {
    for (final (name, loc, p) in <(String, String, double?)>[
      ('home', Routes.home, null),
      ('select', Routes.select, null),
      ('send_to', Routes.sendTo, null),
      ('sending', Routes.transfer('vid'), 0.42),
      ('complete', Routes.transferDone('vid'), 1.0),
      ('history', Routes.history, null),
      ('settings', Routes.settings, null),
      ('phone_clone', Routes.phoneClone, null),
      ('receive_hotspot', Routes.receive, null),
    ]) {
      testWidgets('lang $code $name', skip: !langs, (t) async {
        _videoTransfers = p == null ? null : [_videoSend(p)];
        _phoneHotspotOn = name == 'receive_hotspot';
        addTearDown(() {
          _phoneHotspotOn = false;
          _videoTransfers = null;
          setStrings(lookupAppLocalizations(const Locale('en')));
        });
        await shoot(t, name, loc, dir: '../../build/lang/$code', lang: code);
      });
    }
  }

  testWidgets('3.5_receive_phone_hotspot', (t) async {
    _phoneHotspotOn = true;
    addTearDown(() => _phoneHotspotOn = false);
    await shoot(t, '3.5_receive_phone_hotspot', Routes.receive);
  });

  // Android 8 to 12 with Location off: the hotspot cannot open; Receive says
  // why and offers the fix instead of quietly working on shared Wi-Fi only.
  testWidgets('3.6_receive_hotspot_off', (t) async {
    _hotspotProblem = HotspotProblem.locationOff;
    addTearDown(() => _hotspotProblem = null);
    await shoot(t, '3.6_receive_hotspot_off', Routes.receive);
  });

  // A short phone (360 x 640, like 720 x 1280 budget phones): the compact
  // header instead of a radar shrunk to a dot.
  testWidgets('3.8_receive_short_phone', (t) async {
    await shoot(t, '3.8_receive_short_phone', Routes.receive, physical: const Size(720, 1280), dpr: 2);
  });

  // Tablet, landscape (1280 x 800): side rail, Home at phone width with
  // History beside it.
  testWidgets('6.1_tablet_home', (t) async {
    await shoot(t, '6.1_tablet_home', Routes.home, physical: const Size(2560, 1600), dpr: 2);
  });

  // Tablet: a full-screen page stays phone-width and centred.
  testWidgets('6.2_tablet_receive', (t) async {
    await shoot(t, '6.2_tablet_receive', Routes.receive, physical: const Size(2560, 1600), dpr: 2);
  });

  // The turn-on sheet before Receive, on an Android 10 phone with Location
  // and Bluetooth off.
  testWidgets('3.7_turn_on_sheet', (t) async {
    _oldPhoneOff = true;
    addTearDown(() => _oldPhoneOff = false);
    await shoot(
      t,
      '3.7_turn_on_sheet',
      Routes.home,
      overlay: Positioned.fill(
        child: Container(
          color: const Color(0x99000000),
          alignment: Alignment.bottomCenter,
          child: const Material(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            child: Padding(
              padding: EdgeInsets.only(top: 28),
              child: TurnOnSheet(purpose: ConnectPurpose.receive),
            ),
          ),
        ),
      ),
    );
  });

  testWidgets('3.2_incoming', (t) async {
    await shoot(
      t,
      '3.2_incoming',
      Routes.receive,
      overlay: Positioned.fill(
        child: Container(
          color: const Color(0xCC0B2A7A),
          alignment: Alignment.bottomCenter,
          child: Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: IncomingOfferSheet(
                withdrawn: ValueNotifier(false),
                offer: IncomingOffer(
                  id: 'o',
                  transferId: 't',
                  peerId: 'arif',
                  peerName: 'Arif',
                  peerModel: 'Android 15',
                  peerColor: 5,
                  fileCount: 14,
                  totalBytes: (1.4 * 1024 * _mb).round(),
                  photoCount: 12,
                  videoCount: 2,
                  otherCount: 0,
                  fileNames: [for (var i = 0; i < 14; i++) i < 12 ? 'IMG_$i.jpg' : 'VID_$i.mp4'],
                  verificationCode: '4827',
                  isFriend: false,
                  freeBytes: 31 * 1024 * _mb,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  });

  testWidgets('5.1_text_incoming', (t) async {
    await shoot(
      t,
      '5.1_text_incoming',
      Routes.receive,
      overlay: Positioned.fill(
        child: Container(
          color: const Color(0xCC0B2A7A),
          alignment: Alignment.bottomCenter,
          child: Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: IncomingOfferSheet(
                withdrawn: ValueNotifier(false),
                offer: IncomingOffer(
                  id: 'o',
                  transferId: 't',
                  peerId: 'arif',
                  peerName: 'Arif',
                  peerModel: 'Android 15',
                  peerColor: 5,
                  fileCount: 0,
                  totalBytes: 0,
                  photoCount: 0,
                  videoCount: 0,
                  otherCount: 0,
                  fileNames: const [],
                  text: _wifiNote,
                  verificationCode: '4827',
                  isFriend: false,
                  freeBytes: 31 * 1024 * _mb,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  });

  for (final (name, screen) in [
    ('1.1_welcome', const WelcomeScreen()),
    ('1.3_permissions', const PermissionsScreen()),
  ]) {
    testWidgets(name, (t) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ProviderScope(
          overrides: [profileProvider.overrideWith(_Profile.new)],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: screen,
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 300));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../build/design/$name.png'));
    });
  }
}
