import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import '../theme/app_colors.dart';

/// Draws a QR code with a small bolt badge in the middle.
class QrView extends StatelessWidget {
  const QrView({
    super.key,
    required this.data,
    this.size = 180,
    this.color = AppColors.ink,
    this.badgeColor = AppColors.primary,
  });

  final String data;
  final double size;
  final Color color;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    final image = QrImage(
      QrCode(
        payload: QrPayload.fromString(data),
        errorCorrectLevel: QrErrorCorrectLevel.quartile,
      ),
    );
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _QrPainter(image, color),
          ),
          Container(
            width: size * 0.17,
            height: size * 0.17,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(size * 0.04),
            ),
            padding: EdgeInsets.all(size * 0.015),
            child: Container(
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(size * 0.035),
              ),
              child: Icon(
                Icons.bolt_rounded,
                color: Colors.white,
                size: size * 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.image, this.color);
  final QrImage image;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final n = image.moduleCount;
    final cell = size.width / n;
    final paint = Paint()..color = color;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (image.isDark(y, x)) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x * cell, y * cell, cell + 0.4, cell + 0.4),
              Radius.circular(cell * 0.18),
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter old) => old.image != image;
}
