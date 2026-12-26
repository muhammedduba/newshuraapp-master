import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Small typed wrapper over SharedPreferences: session values plus a JSON
/// cache used when the network is not there (this replaces ObjectBox).
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStore> open() async => LocalStore(await SharedPreferences.getInstance());

  // Keys kept from the old app so a signed-in device stays signed in for
  // token / workspace / language / font size.
  static const kToken = 'token';
  static const kWorkspace = 'work_space_id';
  static const kUserId = 'user_id';
  static const kLanguage = 'language';
  static const kFontSize = 'font_size';
  static const kUser = 'shura.user';
  static const kServer = 'shura.server';
  static const kTheme = 'shura.theme';

  String? read(String key) {
    final v = _prefs.get(key);
    if (v == null) return null;
    final s = v.toString();
    return s.isEmpty || s == 'null' ? null : s;
  }

  Future<void> write(String key, String? value) async {
    if (value == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, value);
    }
  }

  String? get token => read(kToken);
  String? get workspaceId => read(kWorkspace);
  String? get userId => read(kUserId);

  Map<String, dynamic>? readJson(String key) {
    final raw = read(key);
    if (raw == null) return null;
    try {
      final v = jsonDecode(raw);
      return v is Map<String, dynamic> ? v : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeJson(String key, Object? value) => write(key, value == null ? null : jsonEncode(value));

  /// Cached API payloads, per workspace so switching never mixes data.
  String _cacheKey(String name) => 'shura.cache.${workspaceId ?? '-'}.$name';

  Object? cached(String name) {
    final raw = read(_cacheKey(name));
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> cache(String name, Object? payload) => write(_cacheKey(name), jsonEncode(payload));

  Future<void> clearSession() async {
    final keep = {kLanguage, kFontSize, kServer, kTheme};
    for (final k in _prefs.getKeys().toList()) {
      if (!keep.contains(k)) await _prefs.remove(k);
    }
  }
}
