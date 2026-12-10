// Renders the Quickie logo (lib/core/widgets/quickie_logo.dart) at every
// launcher and store size:
//
//   flutter test tool/app_icon/make_icons_test.dart
//
// Writes android/app/src/main/res/mipmap-*/ic_launcher*.png and
// store/graphics/icon_512.png (the Play listing icon) and icon_1024.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickie_share/core/widgets/quickie_logo.dart';

enum _Kind { full, background, foreground, monochrome, legacy }

Future<void> _write(String path, int px, _Kind kind) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  const u = QuickieMark.units;
  switch (kind) {
    case _Kind.background:
      c.scale(px / u);
      QuickieMark.paintBackground(c);
    case _Kind.foreground:
      c.scale(px / u);
      QuickieMark.paintMark(c);
    case _Kind.monochrome:
      // Android 13+ themed icons: one colour, the launcher tints it.
      c.scale(px / u);
      QuickieMark.paintMark(c, mono: true);
    case _Kind.full:
      // Square and full-bleed (Play rounds it): the launcher's middle 72 units.
      c.scale(px / 72);
      c.translate(-18, -18);
      QuickieMark.paintBackground(c);
      QuickieMark.paintMark(c);
    case _Kind.legacy:
      // Android 7 launchers: a rounded square with a small margin.
      final s = px.toDouble();
      final inset = s / 24;
      final box = Rect.fromLTWH(inset, inset, s - 2 * inset, s - 2 * inset);
      c.clipRRect(RRect.fromRectAndRadius(box, Radius.circular(box.width * 0.22)));
      c.translate(box.left, box.top);
      c.scale(box.width / 72);
      c.translate(-18, -18);
      QuickieMark.paintBackground(c);
      QuickieMark.paintMark(c);
  }
  final img = await rec.endRecording().toImage(px, px);
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  testWidgets('make app icons', (tester) async {
    await tester.runAsync(() async {
      const res = 'android/app/src/main/res';
      const densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};
      for (final e in densities.entries) {
        final d = '$res/mipmap-${e.key}';
        await _write('$d/ic_launcher.png', (48 * e.value).round(), _Kind.legacy);
        final a = (108 * e.value).round();
        await _write('$d/ic_launcher_background.png', a, _Kind.background);
        await _write('$d/ic_launcher_foreground.png', a, _Kind.foreground);
        await _write('$d/ic_launcher_monochrome.png', a, _Kind.monochrome);
      }
      await _write('store/graphics/icon_512.png', 512, _Kind.full);
      await _write('store/graphics/icon_1024.png', 1024, _Kind.full);
    });
  });
}
