import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Saves read flags on the device so they survive a restart.
///
/// Only the mock API writes here, and only after a save succeeded.
class ReadStateStore {
  ReadStateStore(this._prefs);

  static const _key = 'notice_read_flags';

  final SharedPreferences _prefs;

  /// Saved flags by notice id. Empty when nothing is saved or it is corrupt.
  Map<String, bool> load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          if (entry.value is bool) entry.key: entry.value as bool,
      };
    } on FormatException {
      return {};
    } on TypeError {
      return {};
    }
  }

  Future<void> save(Map<String, bool> flags) =>
      _prefs.setString(_key, jsonEncode(flags));
}
