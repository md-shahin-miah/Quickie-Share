import 'dart:ui' show PlatformDispatcher;

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/user_profile.dart';
import '../../../../core/l10n/l10n.dart' show kLanguages;

class ProfileLocalDataSource {
  ProfileLocalDataSource(this._prefs);
  final SharedPreferences _prefs;

  static const _name = 'profile.name';
  static const _color = 'profile.color';
  static const _onboarded = 'profile.onboarded';
  static const _dark = 'settings.dark';
  static const _lang = 'settings.language';

  UserProfile read({required String deviceModel}) => UserProfile(
    name: _prefs.getString(_name) ?? '',
    colorIndex: _prefs.getInt(_color) ?? 0,
    deviceModel: deviceModel,
    onboarded: _prefs.getBool(_onboarded) ?? false,
    darkMode: _prefs.getBool(_dark) ?? false,
    language: _prefs.getString(_lang) ?? _phoneLanguage(),
  );

  Future<void> write(UserProfile p) async {
    await _prefs.setString(_name, p.name);
    await _prefs.setInt(_color, p.colorIndex);
    await _prefs.setBool(_onboarded, p.onboarded);
    await _prefs.setBool(_dark, p.darkMode);
    await _prefs.setString(_lang, p.language);
  }
}

/// The phone's language when Quickie speaks it, else English: the first run
/// starts in the user's language before they pick one.
String _phoneLanguage() {
  final code = PlatformDispatcher.instance.locale.languageCode;
  return kLanguages.any((l) => l.$1 == code) ? code : 'en';
}
