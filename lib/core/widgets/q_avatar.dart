import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/formatters.dart';

/// Round gradient avatar with the person's initial, as in the design.
class QAvatar extends StatelessWidget {
  const QAvatar({
    super.key,
    required this.name,
    required this.colorIndex,
    this.size = 44,
    this.ring = false,
    this.online = false,
    this.badge,
    this.label,
  });

  final String name;
  final int colorIndex;
  final double size;

  /// White ring around the avatar, used on coloured headers.
  final bool ring;

  /// Small green dot, bottom-right.
  final bool online;

  /// Small circular badge, bottom-right (e.g. an edit or download icon).
  final Widget? badge;

  /// Override the initial, e.g. "PC".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.avatar(colorIndex);
    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: ring ? Border.all(color: Colors.white, width: size * 0.06) : null,
        boxShadow: ring
            ? [
                BoxShadow(
                  color: colors.last.withValues(alpha: 0.35),
                  blurRadius: size * 0.3,
                  offset: Offset(0, size * 0.08),
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        label ?? Fmt.initial(name),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * (label != null && label!.length > 1 ? 0.32 : 0.42),
        ),
      ),
    );
    if (!online && badge == null) return circle;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          circle,
          if (online)
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: size * 0.32,
                height: size * 0.32,
                decoration: BoxDecoration(
                  color: AppColors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          if (badge != null) Positioned(right: -2, bottom: -2, child: badge!),
        ],
      ),
    );
  }
}
