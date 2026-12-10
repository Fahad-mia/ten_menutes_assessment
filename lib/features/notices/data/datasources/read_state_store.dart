import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ReadStateStore {
  Future<Map<String, bool>> load();
  Future<void> save(Map<String, bool> states);
}

/// One preference value for the complete read-state snapshot. A bulk operation
/// never writes one key per notice (which could create partial logical updates).
class PreferencesReadStateStore implements ReadStateStore {
  PreferencesReadStateStore(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const key = 'notice101.read_states.v1';

  @override
  Future<Map<String, bool>> load() async {
    final raw = await _preferences.getString(key);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((id, value) => MapEntry(id, value as bool));
  }

  @override
  Future<void> save(Map<String, bool> states) =>
      _preferences.setString(key, jsonEncode(states));
}
