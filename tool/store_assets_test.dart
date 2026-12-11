// Draws Quickie's Play Store graphics, in the same layout as the owner's other
// apps (caption above a framed phone; feature graphic with logo, name, tagline
// and feature pills).
//
//   flutter test test/design --update-goldens        renders the raw screens into build/design/
//   QUICKIE_STORE=1 flutter test test/design --update-goldens --plain-name store
//                                                    the same screens with room for a status bar, into build/store/
//   flutter test tool/store_assets_test.dart --update-goldens
//
// Writes:
//   store/graphics/feature_graphic.png    1024x500, Play's feature graphic
//   store/graphics/screenshots/01..05.png 1080x1920 (9:16, which Play requires) captioned phone screenshots
//
// Phone screenshots only: a landscape image in the phone gallery makes the
// listing look like a tablet app.
//
// Play rules (see store/PLAY_UPLOAD.md): no other company's product names or
// logos, and no rank or price words ("free", "best", "#1") in any graphic.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quickie_share/core/widgets/quickie_logo.dart';

const _shots = [
  ('01', '2.1_home', 'Send files in a flash', 'Phone to phone, no internet needed'),
  ('02', '2.3_send_to', 'Finds phones nearby', 'On the same Wi‑Fi or over a direct link'),
  ('03', '2.4_sending', 'Big files, full speed', 'Picks up where it stopped if the link drops'),
  ('04', '3.1_receive', 'Private by design', 'End-to-end encrypted, phone to phone'),
  ('05', '4.1_phone_clone', 'Move to a new phone', 'Photos, videos, music, contacts and more'),
];

const _screenAspect = 2532 / 1170;
const _font = 'PlusJakartaSans';

const _bg = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF2B7BFF), Color(0xFF0B4FE6), Color(0xFF3A2BD8)],
  stops: [0.0, 0.55, 1.0],
);

Future<void> _loadFonts() async {
  final jakarta = FontLoader(_font);
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    jakarta.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf'));
  }
  await jakarta.load();
  final root = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['USERPROFILE']}/flutter';
  final icons = File('$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  final loader = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
  await loader.load();
}

Future<ui.Image> _load(WidgetTester t, String name, {String dir = 'build/design'}) async {
  final file = File('$dir/$name.png');
  if (!file.existsSync()) {
    throw StateError('Missing ${file.path}: run the design test first (see the top of this file).');
  }
  final image = await t.runAsync(() async {
    final codec = await ui.instantiateImageCodec(file.readAsBytesSync());
    return (await codec.getNextFrame()).image;
  });
  return image!;
}

/// A modern phone: thin dark bezel, punch-hole camera, side buttons, and a
/// status bar over the top of the screen, [width] wide. With [statusBar] the
/// screen image already leaves 24 dp at the top for it.
Widget _phone(ui.Image screen, double width, {bool statusBar = false}) {
  final bezel = width * 0.018;
  final inner = width - bezel * 2;
  final scale = inner / 390; // logical px of the 390 dp wide screen
  final light = statusBar && _topIsLight(screen);
  final ink = light ? const Color(0xFF111827) : Colors.white;
  return Stack(
    clipBehavior: Clip.none,
    children: [
      // Side buttons.
      Positioned(right: -width * 0.008, top: width * 0.42, child: _button(width * 0.012, width * 0.16)),
      Positioned(right: -width * 0.008, top: width * 0.64, child: _button(width * 0.012, width * 0.1)),
      Container(
        width: width,
        padding: EdgeInsets.all(bezel),
        decoration: BoxDecoration(
          color: const Color(0xFF0B1020),
          borderRadius: BorderRadius.circular(width * 0.1),
          border: Border.all(color: const Color(0xFF3A4256), width: width * 0.004),
          boxShadow: [
            BoxShadow(color: const Color(0xFF06163F).withValues(alpha: 0.45), blurRadius: width * 0.09, offset: Offset(0, width * 0.04)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(width * 0.085),
          child: Stack(
            children: [
              RawImage(image: screen, width: inner, height: inner * _screenAspect, fit: BoxFit.cover),
              if (statusBar)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 24 * scale,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18 * scale),
                    child: Row(
                      children: [
                        Text('2:14', style: TextStyle(color: ink, fontSize: 13 * scale, fontWeight: FontWeight.w700)),
                        const Spacer(),
                        Icon(Icons.signal_cellular_alt_rounded, color: ink, size: 14 * scale),
                        SizedBox(width: 4 * scale),
                        Icon(Icons.wifi_rounded, color: ink, size: 14 * scale),
                        SizedBox(width: 4 * scale),
                        Icon(Icons.battery_5_bar_rounded, color: ink, size: 14 * scale),
                      ],
                    ),
                  ),
                ),
              // Punch-hole camera.
              Positioned(
                top: 6 * scale,
                left: inner / 2 - 6 * scale,
                child: Container(
                  width: 12 * scale,
                  height: 12 * scale,
                  decoration: const BoxDecoration(color: Color(0xFF05070D), shape: BoxShape.circle),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

Widget _button(double w, double h) => Container(
  width: w,
  height: h,
  decoration: BoxDecoration(color: const Color(0xFF2A3142), borderRadius: BorderRadius.circular(w)),
);

/// Whether the screen's top strip is light (so the status bar needs dark ink).
final _lightTop = <ui.Image, bool>{};
bool _topIsLight(ui.Image screen) => _lightTop[screen] ?? false;

Future<void> _measureTop(WidgetTester t, ui.Image screen) async {
  final data = await t.runAsync(() => screen.toByteData());
  final b = data!;
  var sum = 0.0;
  var n = 0;
  for (var y = 10; y < 60; y += 10) {
    for (var x = 0; x < screen.width; x += 40) {
      final i = (y * screen.width + x) * 4;
      sum += 0.299 * b.getUint8(i) + 0.587 * b.getUint8(i + 1) + 0.114 * b.getUint8(i + 2);
      n++;
    }
  }
  _lightTop[screen] = sum / n > 150;
}

Widget _canvas(Size size, Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: DefaultTextStyle(
    style: const TextStyle(fontFamily: _font, color: Colors.white),
    child: SizedBox.fromSize(
      size: size,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: _bg),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Soft light circles, like the app's header.
            Positioned(
              right: -size.width * 0.18,
              top: -size.width * 0.22,
              child: _glow(size.width * 0.7),
            ),
            Positioned(
              left: -size.width * 0.25,
              bottom: -size.width * 0.3,
              child: _glow(size.width * 0.6),
            ),
            child,
          ],
        ),
      ),
    ),
  ),
);

Widget _glow(double d) => Container(
  width: d,
  height: d,
  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)),
);

Widget _screenshot(ui.Image screen, String title, String subtitle) {
  const size = Size(1080, 1920);
  const frameTop = 380.0;
  const frameBottomGap = 50.0;
  const frameHeight = 1920 - frameTop - frameBottomGap;
  // Bezel is 1.8% of the width on each side: solve width from the height.
  const width = frameHeight / (_screenAspect * (1 - 0.036) + 0.036);
  return _canvas(
    size,
    Stack(
      children: [
        Positioned(
          left: 60,
          right: 60,
          top: 100,
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w800, letterSpacing: -1.5, height: 1.1),
              ),
              const SizedBox(height: 22),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.82)),
              ),
            ],
          ),
        ),
        Positioned(
          top: frameTop,
          left: (size.width - width) / 2,
          child: _phone(screen, width, statusBar: true),
        ),
      ],
    ),
  );
}

Widget _pill(String text, double scale) => Container(
  padding: EdgeInsets.symmetric(horizontal: 18 * scale, vertical: 9 * scale),
  decoration: BoxDecoration(
    color: Colors.white.withValues(alpha: 0.16),
    borderRadius: BorderRadius.circular(40),
    border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
  ),
  child: Text(text, style: TextStyle(fontSize: 21 * scale, fontWeight: FontWeight.w600)),
);

Widget _feature(ui.Image home, Size size) {
  final s = size.height / 500;
  return _canvas(
    size,
    Stack(
      children: [
        Positioned(
          left: 60,
          top: 0,
          bottom: 0,
          width: 600,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26 * s)),
                child: QuickieLogo(size: 84 * s),
              ),
              SizedBox(height: 22 * s),
              Text('Quickie', style: TextStyle(fontSize: 72 * s, fontWeight: FontWeight.w800, letterSpacing: -1.5, height: 1)),
              SizedBox(height: 14 * s),
              Text(
                'Send files to phones nearby.\nNo internet or mobile data needed.',
                style: TextStyle(fontSize: 26 * s, fontWeight: FontWeight.w500, height: 1.35, color: Colors.white.withValues(alpha: 0.86)),
              ),
              SizedBox(height: 26 * s),
              Wrap(
                spacing: 12 * s,
                children: [for (final p in ['Photos', 'Videos', 'Apps', 'Files']) _pill(p, s)],
              ),
            ],
          ),
        ),
        // The phone runs off the bottom edge, like the other apps' graphics.
        Positioned(right: 80, top: 44 * s, child: _phone(home, 300)),
      ],
    ),
  );
}

Future<void> _shoot(WidgetTester t, Size size, Widget w, String path) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  debugDisableShadows = false;
  try {
    await t.pumpWidget(RepaintBoundary(child: w));
    await t.pump();
    await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile(path));
  } finally {
    debugDisableShadows = true;
  }
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('feature graphic', (t) async {
    final home = await _load(t, '2.1_home');
    await _shoot(t, const Size(1024, 500), _feature(home, const Size(1024, 500)), '../store/graphics/feature_graphic.png');
  });

  for (final (n, raw, title, sub) in _shots) {
    testWidgets('screenshot $n', (t) async {
      final screen = await _load(t, raw, dir: 'build/store');
      await _measureTop(t, screen);
      await _shoot(t, const Size(1080, 1920), _screenshot(screen, title, sub), '../store/graphics/screenshots/$n.png');
    });
  }
}
