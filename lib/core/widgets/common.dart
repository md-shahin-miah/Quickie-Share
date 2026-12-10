import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// White rounded card.
class QCard extends StatelessWidget {
  const QCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? context.q.surface,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Rounded-square icon on a tinted background.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.color,
    this.tint,
    this.size = 44,
    this.solid = false,
  });

  final IconData icon;
  final Color color;
  final Color? tint;
  final double size;

  /// Solid colour with a white icon instead of tint with coloured icon.
  final bool solid;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: solid ? color : (tint ?? color.withValues(alpha: 0.12)),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: solid ? Colors.white : color, size: size * 0.48),
    );
  }
}

/// Small rounded label like "Sent", "FRIEND" or "1 failed".
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.text,
    required this.color,
    this.background,
    this.icon,
    this.dot = false,
  });

  final String text;
  final Color color;
  final Color? background;
  final IconData? icon;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(text, style: AppText.tiny.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Rounded progress bar.
class QProgressBar extends StatelessWidget {
  const QProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.primary,
    this.background,
    this.height = 6,
  });

  final double value;
  final Color color;
  final Color? background;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Container(color: background ?? context.q.border),
            FractionallySizedBox(
              widthFactor: value.clamp(0, 1),
              child: Container(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section header: bold title with an optional action on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
    this.trailing,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppText.title)),
        ?trailing,
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: AppText.small.copyWith(
                color: onAction == null ? context.q.muted : AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

/// Top bar for white screens: back button, title, optional trailing widget.
class QTopBar extends StatelessWidget {
  const QTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.onDark = false,
    this.backIcon = Icons.chevron_left_rounded,
    this.center = false,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool onDark;
  final IconData backIcon;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? Colors.white : context.q.ink;
    final back = onBack == null
        ? const SizedBox(width: 40)
        : Material(
            color: onDark
                ? Colors.white.withValues(alpha: 0.18)
                : context.q.surface,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onBack,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(backIcon, color: color, size: 26),
              ),
            ),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          back,
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              textAlign: center ? TextAlign.center : TextAlign.start,
              style: AppText.h3.copyWith(color: color, fontSize: 18),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          trailing ?? const SizedBox(width: 40),
        ],
      ),
    );
  }
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
