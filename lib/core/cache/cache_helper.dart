import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin JSON wrapper over [SharedPreferences]. Keys live in `cache_keys.dart`.
class CacheHelper {
  CacheHelper(this._prefs);

  final SharedPreferences _prefs;

  bool has(String key) => _prefs.containsKey(key);

  /// Returns the decoded JSON value, or null when the key is missing or corrupted.
  dynamic get(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<bool> put(String key, Object? value) => _prefs.setString(key, jsonEncode(value));

  Future<bool> clear(String key) => _prefs.remove(key);
}
