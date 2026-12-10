import 'dart:convert';

import 'package:quickie_core/quickie_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps this device's identity key on the device. Nothing else ever sees
/// the private half.
class IdentityDataSource {
  IdentityDataSource(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'identity.seed.v1';

  Future<DeviceIdentity> load() async {
    final saved = _prefs.getString(_key);
    if (saved != null) {
      try {
        return await DeviceIdentity.fromSeed(base64Decode(saved));
      } catch (_) {}
    }
    final fresh = await DeviceIdentity.generate();
    await _prefs.setString(_key, fresh.seedBase64);
    return fresh;
  }

  /// Creates a new identity; friends will see this phone as a new device.
  Future<DeviceIdentity> reset() async {
    final fresh = await DeviceIdentity.generate();
    await _prefs.setString(_key, fresh.seedBase64);
    return fresh;
  }
}
