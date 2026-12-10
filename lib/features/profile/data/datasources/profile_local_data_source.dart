import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/user_profile.dart';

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
    language: _prefs.getString(_lang) ?? 'en',
  );

  Future<void> write(UserProfile p) async {
    await _prefs.setString(_name, p.name);
    await _prefs.setInt(_color, p.colorIndex);
    await _prefs.setBool(_onboarded, p.onboarded);
    await _prefs.setBool(_dark, p.darkMode);
    await _prefs.setString(_lang, p.language);
  }
}
