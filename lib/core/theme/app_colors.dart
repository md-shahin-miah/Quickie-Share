import 'package:material_ui/material_ui.dart';

/// Brand colours from the Quickie design system.
abstract final class AppColors {
  static const primary = Color(0xFF1F6BFF);
  static const deep = Color(0xFF1552D8);
  static const orange = Color(0xFFFF7A1A);
  static const green = Color(0xFF22C55E);
  static const purple = Color(0xFF7C3AED);
  static const background = Color(0xFFF3F5FA);
  static const ink = Color(0xFF111827);
  static const muted = Color(0xFF6B7280);
  static const border = Color(0xFFE5E7EB);
  static const red = Color(0xFFDC2626);
  static const redTint = Color(0xFFFDECEC);
  static const blueTint = Color(0xFFEAF1FF);
  static const greenTint = Color(0xFFE8F7EE);
  static const orangeTint = Color(0xFFFFF1E6);
  static const purpleTint = Color(0xFFF1EAFE);
  static const amberTint = Color(0xFFFFF7E6);
  static const amberBorder = Color(0xFFFDE3B0);
  static const amberText = Color(0xFF92400E);

  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, deep],
  );

  static const purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), purple],
  );

  /// Avatar colours a user can pick, as gradients.
  static const avatarGradients = <List<Color>>[
    [Color(0xFFFFA53A), Color(0xFFFF7A1A)], // orange
    [Color(0xFFF472B6), Color(0xFFE8457C)], // pink
    [Color(0xFF34D399), Color(0xFF0F9F6E)], // green
    [Color(0xFF60A5FA), Color(0xFF3B82F6)], // blue
    [Color(0xFFA78BFA), Color(0xFF7C3AED)], // purple
    [Color(0xFF2DD4BF), Color(0xFF0D9488)], // teal
  ];

  static List<Color> avatar(int index) =>
      avatarGradients[index.abs() % avatarGradients.length];

  /// Soft colours for file placeholders, as in the design's thumbnails.
  static const thumbColors = <Color>[
    Color(0xFF7FB1E3),
    Color(0xFFE3A982),
    Color(0xFFC79CE0),
    Color(0xFFE58FA3),
    Color(0xFFE5C76B),
    Color(0xFF6EC3CB),
    Color(0xFF8FCBA2),
    Color(0xFFA5A9E6),
  ];
}

/// Colours that change between light and dark mode.
@immutable
class QColors extends ThemeExtension<QColors> {
  const QColors({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.muted,
    required this.border,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color muted;
  final Color border;

  static const light = QColors(
    background: AppColors.background,
    surface: Colors.white,
    surfaceAlt: Color(0xFFF1F3F7),
    ink: AppColors.ink,
    muted: AppColors.muted,
    border: AppColors.border,
  );

  static const dark = QColors(
    background: Color(0xFF0B1220),
    surface: Color(0xFF131C30),
    surfaceAlt: Color(0xFF1C2740),
    ink: Color(0xFFF3F4F6),
    muted: Color(0xFF9CA3AF),
    border: Color(0xFF243150),
  );

  @override
  QColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? ink,
    Color? muted,
    Color? border,
  }) => QColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceAlt: surfaceAlt ?? this.surfaceAlt,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    border: border ?? this.border,
  );

  @override
  QColors lerp(QColors? other, double t) {
    if (other == null) return this;
    return QColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

extension QColorsContext on BuildContext {
  QColors get q => Theme.of(this).extension<QColors>() ?? QColors.light;
}
