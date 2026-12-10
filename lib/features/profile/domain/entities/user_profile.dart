/// How this device presents itself to others, plus local preferences.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.colorIndex,
    required this.deviceModel,
    required this.onboarded,
    this.darkMode = false,
    this.language = 'en',
  });

  final String name;
  final int colorIndex;
  final String deviceModel;
  final bool onboarded;
  final bool darkMode;
  final String language;

  bool get hasName => name.trim().isNotEmpty;

  /// What other phones see: the chosen name, or the phone's model until one is set.
  String get displayName => hasName ? name.trim() : deviceModel;

  UserProfile copyWith({
    String? name,
    int? colorIndex,
    String? deviceModel,
    bool? onboarded,
    bool? darkMode,
    String? language,
  }) => UserProfile(
    name: name ?? this.name,
    colorIndex: colorIndex ?? this.colorIndex,
    deviceModel: deviceModel ?? this.deviceModel,
    onboarded: onboarded ?? this.onboarded,
    darkMode: darkMode ?? this.darkMode,
    language: language ?? this.language,
  );
}
