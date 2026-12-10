import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// The Quickie logo: a glossy 3D "Q" (a white ring with two spheres riding on
/// it and a capsule tail laid over it), two soft swoosh arcs around it, on a
/// cyan-to-violet gradient. The launcher and store icons are rendered from
/// the same drawing by tool/app_icon/make_icons_test.dart.
class QuickieLogo extends StatelessWidget {
  const QuickieLogo({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.26),
    child: CustomPaint(size: Size.square(size), painter: const _LogoPainter()),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Show the middle 72 units, as a launcher does.
    canvas.scale(size.width / 72);
    canvas.translate(-18, -18);
    QuickieMark.paintBackground(canvas);
    QuickieMark.paintMark(canvas);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Draws the logo in adaptive-icon units: a 108 x 108 canvas whose middle
/// 72 units are what a launcher shows. The mark stays inside the 66-unit
/// safe circle, so no launcher mask cuts it.
abstract final class QuickieMark {
  static const units = 108.0;

  static const _bgCyan = Color(0xFF14B8FF);
  static const _bgBlue = Color(0xFF0655F6);
  static const _bgViolet = Color(0xFF5A2BF3);

  static const _shadow = Color(0xFF071C86);

  /// Ring centre and radii, in units.
  static const _c = Offset(51.4, 51.0);
  static const _rOuter = 23.4;
  static const _rInner = 15.9;

  /// The two spheres riding on the ring: angle (degrees) and radius.
  static const _spheres = [(-37.0, 6.9), (146.0, 6.8)];
  static const _sphereOrbit = 19.4;

  /// The capsule tail: from/to distance along 47 degrees, and half width.
  static const _tailAngle = 47.0;
  static const _tailFrom = 16.4;
  static const _tailTo = 30.6;
  static const _tailHalf = 4.2;

  static void paintBackground(Canvas c) {
    const r = Rect.fromLTWH(0, 0, units, units);
    c.drawRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.9, -1),
          end: Alignment(0.9, 1),
          colors: [_bgCyan, _bgBlue, _bgViolet],
          stops: [0.1, 0.5, 0.95],
        ).createShader(r),
    );
    // A cyan glow at the top left, as if lit from there.
    c.drawRect(
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.62, -0.68),
          radius: 0.42,
          colors: [
            const Color(0xFF3FD7FF).withValues(alpha: 0.55),
            const Color(0xFF3FD7FF).withValues(alpha: 0),
          ],
        ).createShader(r),
    );
  }

  static Offset _polar(double deg, double dist) {
    final a = deg * math.pi / 180;
    return _c + Offset(math.cos(a) * dist, math.sin(a) * dist);
  }

  static Path _ring() => Path()
    ..fillType = PathFillType.evenOdd
    ..addOval(Rect.fromCircle(center: _c, radius: _rOuter))
    ..addOval(Rect.fromCircle(center: _c, radius: _rInner));

  static Path _tail() {
    final len = _tailTo - _tailFrom;
    final capsule = Path()
      ..addRRect(
        RRect.fromLTRBR(
          -_tailHalf,
          -_tailHalf,
          len + _tailHalf,
          _tailHalf,
          const Radius.circular(_tailHalf),
        ),
      );
    final start = _polar(_tailAngle, _tailFrom);
    final m = Matrix4.identity()
      ..translateByDouble(start.dx, start.dy, 0, 1)
      ..rotateZ(_tailAngle * math.pi / 180);
    return capsule.transform(m.storage);
  }

  /// A soft arc around the Q that fades out at both ends.
  static void _swoosh(Canvas c, double radius, double fromDeg, double toDeg, double width, double alpha) {
    final start = fromDeg * math.pi / 180;
    final sweep = (toDeg - fromDeg) * math.pi / 180;
    final shader = ui.Gradient.sweep(
      _c,
      [
        Colors.white.withValues(alpha: 0),
        Colors.white.withValues(alpha: alpha),
        Colors.white.withValues(alpha: alpha),
        Colors.white.withValues(alpha: 0),
      ],
      const [0, 0.35, 0.7, 1],
      TileMode.clamp,
      start,
      start + sweep,
    );
    c.drawArc(
      Rect.fromCircle(center: _c, radius: radius),
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..shader = shader,
    );
  }

  static void _dropShadow(Canvas c, Path p, {Offset offset = const Offset(0.9, 2.0), double blur = 2.2, double alpha = 0.5}) {
    c.drawPath(
      p.shift(offset),
      Paint()
        ..color = _shadow.withValues(alpha: alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
  }

  /// A glossy, lit-from-top-left white solid: base gradient plus a darker
  /// lower rim, clipped to [p].
  static void _solid(Canvas c, Path p, {Alignment light = Alignment.topLeft}) {
    final b = p.getBounds();
    c.drawPath(
      p,
      Paint()
        ..shader = LinearGradient(
          begin: light,
          end: -light,
          colors: const [Color(0xFFFFFFFF), Color(0xFFF1F2FC), Color(0xFFD3D7F4)],
          stops: const [0, 0.55, 1],
        ).createShader(b),
    );
    c.save();
    c.clipPath(p);
    c.drawPath(
      p.shift(const Offset(-0.9, -1.3)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = const Color(0xFF8E97E3).withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.0),
    );
    c.restore();
  }

  static void _sphere(Canvas c, Offset centre, double r) {
    final circle = Path()..addOval(Rect.fromCircle(center: centre, radius: r));
    _dropShadow(c, circle, offset: const Offset(0.8, 1.9), blur: 1.8, alpha: 0.55);
    final rect = Rect.fromCircle(center: centre, radius: r);
    c.drawPath(
      circle,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.38, -0.45),
          radius: 1.05,
          colors: [Color(0xFFFFFFFF), Color(0xFFF0F1FB), Color(0xFFC9CEF1), Color(0xFFAEB5EC)],
          stops: [0, 0.38, 0.82, 1],
        ).createShader(rect),
    );
    // Specular highlight.
    c.drawCircle(
      centre + Offset(-r * 0.32, -r * 0.38),
      r * 0.28,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.14),
    );
  }

  /// The Q with its spheres and tail, and the swooshes. [mono] draws one
  /// flat colour, for Android's themed icons.
  static void paintMark(Canvas c, {bool mono = false}) {
    final ring = _ring();
    final tail = _tail();
    final spheres = [for (final (deg, r) in _spheres) (_polar(deg, _sphereOrbit), r)];

    if (mono) {
      final p = Paint()..color = Colors.white;
      c.drawPath(ring, p);
      c.drawPath(tail, p);
      for (final (o, r) in spheres) {
        c.drawCircle(o, r, p);
      }
      return;
    }

    _swoosh(c, 29.0, 256, 344, 2.6, 0.55);
    _swoosh(c, 30.2, 94, 170, 2.6, 0.42);

    // Ring: shadow, recessed inner rim, glossy face.
    _dropShadow(c, ring, offset: const Offset(1.0, 2.4), blur: 2.6, alpha: 0.5);
    _solid(c, ring);
    // Inner bevel: the top of the hole is shaded, as the ring has depth.
    c.save();
    c.clipPath(ring);
    c.drawCircle(
      _c.translate(0, 1.4),
      _rInner + 1.2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = const Color(0xFF8C95E2).withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8),
    );
    c.restore();

    // Tail laid over the ring.
    _dropShadow(c, tail, offset: const Offset(0.6, 1.6), blur: 1.6, alpha: 0.55);
    _solid(c, tail);

    // Spheres on top.
    for (final (o, r) in spheres) {
      _sphere(c, o, r);
    }
  }
}
