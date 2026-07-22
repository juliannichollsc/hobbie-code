import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the session token lives.
///
/// The interceptor reads from this and the auth repository writes to it, so
/// neither has to know about the other. Swapping `SharedPreferences` for the
/// platform keychain later is a change confined to this file.
class AuthTokenStore {
  static const String _accessTokenKey = 'auth.access_token';
  static const String _refreshTokenKey = 'auth.refresh_token';

  final SharedPreferences _prefs;

  /// Notifies listeners when the user signs in or out, which is what the router
  /// watches to redirect.
  final ValueNotifier<bool> isAuthenticated;

  AuthTokenStore(this._prefs)
      : isAuthenticated = ValueNotifier<bool>(
          _prefs.getString(_accessTokenKey) != null,
        );

  String? get accessToken => _prefs.getString(_accessTokenKey);

  String? get refreshToken => _prefs.getString(_refreshTokenKey);

  Future<void> save({required String accessToken, String? refreshToken}) async {
    await _prefs.setString(_accessTokenKey, accessToken);
    if (refreshToken != null) {
      await _prefs.setString(_refreshTokenKey, refreshToken);
    }
    isAuthenticated.value = true;
  }

  Future<void> clear() async {
    await _prefs.remove(_accessTokenKey);
    await _prefs.remove(_refreshTokenKey);
    isAuthenticated.value = false;
  }
}
