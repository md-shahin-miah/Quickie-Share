import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum PillStyle { primary, white, outline, danger, soft, grey, purple }

/// Pill-shaped button used throughout the design.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = PillStyle.primary,
    this.icon,
    this.trailingIcon,
    this.expand = true,
    this.height = 54,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final PillStyle style;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool expand;
  final double height;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final (Color bg, Color fg, BorderSide? side, bool shadow) = switch (style) {
      PillStyle.primary => (AppColors.primary, Colors.white, null, true),
      PillStyle.white => (Colors.white, AppColors.primary, null, false),
      PillStyle.outline => (
        q.surface,
        AppColors.primary,
        const BorderSide(color: AppColors.primary, width: 1.6),
        false,
      ),
      PillStyle.danger => (AppColors.redTint, AppColors.red, null, false),
      PillStyle.soft => (AppColors.blueTint, AppColors.primary, null, false),
      PillStyle.grey => (q.surfaceAlt, q.ink, null, false),
      PillStyle.purple => (AppColors.purple, Colors.white, null, true),
    };
    final disabled = onPressed == null || loading;
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
          )
        else if (icon != null)
          Icon(icon, size: 19, color: fg),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: height < 44 ? 13.5 : 15.5,
            ),
          ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(trailingIcon, size: 19, color: fg),
        ],
      ],
    );
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: disabled && !loading ? 0.5 : 1,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height),
          boxShadow: shadow && !disabled
              ? [
                  BoxShadow(
                    color: bg.withValues(alpha: 0.28),
                    blurRadius: height < 44 ? 10 : 18,
                    spreadRadius: -4,
                    offset: Offset(0, height < 44 ? 4 : 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: bg,
          shape: StadiumBorder(side: side ?? BorderSide.none),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: disabled ? null : onPressed,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: height < 44 ? 16 : 22),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Small circular icon button: back arrows, pause, help.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.onDark = false,
    this.size = 40,
    this.color,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool onDark;
  final double size;
  final Color? color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final button = Material(
      color: onDark ? Colors.white.withValues(alpha: 0.18) : q.surface,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * 0.5,
            color: color ?? (onDark ? Colors.white : q.ink),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
