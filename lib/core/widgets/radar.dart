import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Concentric pulsing rings behind an avatar, for "searching" and "waiting".
class Radar extends StatefulWidget {
  const Radar({
    super.key,
    required this.size,
    required this.child,
    this.color = Colors.white,
    this.animate = true,
    this.rings = 3,
    this.sweep = false,
  });

  final double size;
  final Widget child;
  final Color color;
  final bool animate;
  final int rings;

  /// Draws a soft rotating sweep, as on the Send to screen.
  final bool sweep;

  @override
  State<Radar> createState() => _RadarState();
}

class _RadarState extends State<Radar> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant Radar old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_c.isAnimating) _c.repeat();
    if (!widget.animate && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => CustomPaint(
          painter: _RadarPainter(
            t: _c.value,
            color: widget.color,
            rings: widget.rings,
            sweep: widget.sweep,
          ),
          child: child,
        ),
        child: Center(child: widget.child),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.t,
    required this.color,
    required this.rings,
    required this.sweep,
  });

  final double t;
  final Color color;
  final int rings;
  final bool sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    for (var i = 0; i < rings; i++) {
      final rr = r * (i + 1) / rings;
      canvas.drawCircle(
        c,
        rr,
        Paint()..color = color.withValues(alpha: 0.07 + 0.03 * (rings - i)),
      );
      canvas.drawCircle(
        c,
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color.withValues(alpha: 0.18),
      );
    }
    // Expanding pulse.
    final pr = r * (0.3 + 0.7 * t);
    canvas.drawCircle(
      c,
      pr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color.withValues(alpha: 0.35 * (1 - t)),
    );
    if (sweep) {
      final rect = Rect.fromCircle(center: c, radius: r);
      final angle = t * 2 * math.pi;
      final shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi / 2,
        colors: [color.withValues(alpha: 0), color.withValues(alpha: 0.22)],
        transform: GradientRotation(angle),
      ).createShader(rect);
      canvas.drawArc(rect, angle, math.pi / 2, true, Paint()..shader = shader);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) => old.t != t;
}
