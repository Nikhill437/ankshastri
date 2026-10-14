import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local persistence for the authenticated session.
///
/// Stores the **complete** login response as JSON and caches the JWT access
/// token in memory so interceptors can read it synchronously.
class TokenStorage {
  TokenStorage(this._prefs) {
    _accessToken = _prefs.getString(_kAccessToken);
  }

  static const _kSession = 'auth.session.json';
  static const _kAccessToken = 'auth.accessToken';
  static const _kRefreshToken = 'auth.refreshToken';

  final SharedPreferences _prefs;
  String? _accessToken;

  static Future<TokenStorage> create() async =>
      TokenStorage(await SharedPreferences.getInstance());

  /// The cached JWT, or `null` when signed out.
  String? get accessToken => _accessToken;

  String? get refreshToken => _prefs.getString(_kRefreshToken);

  bool get isAuthenticated => (_accessToken ?? '').isNotEmpty;

  /// Persists the whole login response plus the extracted tokens.
  Future<void> saveSession({
    required Map<String, dynamic> response,
    required String accessToken,
    String? refreshToken,
  }) async {
    _accessToken = accessToken;
    await _prefs.setString(_kSession, jsonEncode(response));
    await _prefs.setString(_kAccessToken, accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _prefs.setString(_kRefreshToken, refreshToken);
    }
  }

  /// The full login response that was stored, or `null`.
  Map<String, dynamic>? readSession() {
    final raw = _prefs.getString(_kSession);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  /// Wipes every key in local storage, not just the session ones — this is
  /// the app's only [SharedPreferences] user, so a logout should leave
  /// nothing behind.
  Future<void> clear() async {
    _accessToken = null;
    await _prefs.clear();
  }
}
