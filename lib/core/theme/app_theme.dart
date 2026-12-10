import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static const fontFamily = 'PlusJakartaSans';

  static ThemeData light() => _build(Brightness.light, QColors.light);
  static ThemeData dark() => _build(Brightness.dark, QColors.dark);

  static ThemeData _build(Brightness brightness, QColors q) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
      primary: AppColors.primary,
      surface: q.surface,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: q.background,
      splashFactory: InkSparkle.splashFactory,
      extensions: [q],
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: q.ink, displayColor: q.ink),
      dividerTheme: DividerThemeData(color: q.border, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: q.surfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: q.surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : q.border,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}

/// Text styles used across screens, matching the design's type scale.
abstract final class AppText {
  static const h1 = TextStyle(fontSize: 28, fontWeight: FontWeight.w800, height: 1.15);
  static const h2 = TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.2);
  static const h3 = TextStyle(fontSize: 17, fontWeight: FontWeight.w800);
  static const title = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
  static const body = TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.4);
  static const small = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500);
  static const tiny = TextStyle(fontSize: 11, fontWeight: FontWeight.w600);
}
