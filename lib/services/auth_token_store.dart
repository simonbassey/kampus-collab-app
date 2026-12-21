import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthTokenStore {
  static const String accessTokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static int _generation = 0;
  static int get generation => _generation;
  static Future<void>? _migration;

  static Future<void> _migrateLegacyTokens() {
    return _migration ??= _migrate();
  }

  static Future<void> _migrate() async {
    final prefs = await SharedPreferences.getInstance();
    final oldAccessToken = prefs.getString(accessTokenKey);
    final oldRefreshToken = prefs.getString(refreshTokenKey);
    if (oldAccessToken != null && oldAccessToken.isNotEmpty) {
      await _storage.write(key: accessTokenKey, value: oldAccessToken);
    }
    if (oldRefreshToken != null && oldRefreshToken.isNotEmpty) {
      await _storage.write(key: refreshTokenKey, value: oldRefreshToken);
    }
    await prefs.remove(accessTokenKey);
    await prefs.remove(refreshTokenKey);
    if (oldAccessToken != null || oldRefreshToken != null) _generation++;
  }

  static Future<String?> getAccessToken() async {
    await _migrateLegacyTokens();
    return _storage.read(key: accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    await _migrateLegacyTokens();
    return _storage.read(key: refreshTokenKey);
  }

  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _migrateLegacyTokens();
    await _storage.write(key: accessTokenKey, value: accessToken);
    await _storage.write(key: refreshTokenKey, value: refreshToken);
    _generation++;
  }

  static Future<void> clear() async {
    await _migrateLegacyTokens();
    await _storage.delete(key: accessTokenKey);
    await _storage.delete(key: refreshTokenKey);
    _generation++;
  }
}
