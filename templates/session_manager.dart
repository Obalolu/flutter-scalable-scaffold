import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../utils/app_logger.dart';

class SessionManager {
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _sharedPreferences;

  SessionManager({
    required FlutterSecureStorage secureStorage,
    required SharedPreferences sharedPreferences,
  }) : _secureStorage = secureStorage,
       _sharedPreferences = sharedPreferences;

  Future<void> saveAccessToken(String token) async {
    try {
      await _secureStorage.write(
        key: AppConstants.secureTokenKey,
        value: token,
      );
      appLogger.debug('Access token saved securely');
    } catch (e, stackTrace) {
      appLogger.error('Failed to save access token', e, stackTrace);
      rethrow;
    }
  }

  Future<String?> getAccessToken() async {
    try {
      final token = await _secureStorage.read(key: AppConstants.secureTokenKey);
      return token;
    } catch (e, stackTrace) {
      appLogger.error('Failed to get access token', e, stackTrace);
      return null;
    }
  }

  Future<void> saveRefreshToken(String token) async {
    try {
      await _secureStorage.write(
        key: AppConstants.secureRefreshTokenKey,
        value: token,
      );
      appLogger.debug('Refresh token saved securely');
    } catch (e, stackTrace) {
      appLogger.error('Failed to save refresh token', e, stackTrace);
      rethrow;
    }
  }

  Future<String?> getRefreshToken() async {
    try {
      final token = await _secureStorage.read(
        key: AppConstants.secureRefreshTokenKey,
      );
      return token;
    } catch (e, stackTrace) {
      appLogger.error('Failed to get refresh token', e, stackTrace);
      return null;
    }
  }

  Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> saveUserId(String userId) async {
    await _sharedPreferences.setString(AppConstants.userIdKey, userId);
  }

  String? getUserId() {
    return _sharedPreferences.getString(AppConstants.userIdKey);
  }

  Future<void> saveUserEmail(String email) async {
    await _sharedPreferences.setString(AppConstants.userEmailKey, email);
  }

  String? getUserEmail() {
    return _sharedPreferences.getString(AppConstants.userEmailKey);
  }

  Future<void> clearSession() async {
    await _secureStorage.delete(key: AppConstants.secureTokenKey);
    await _secureStorage.delete(key: AppConstants.secureRefreshTokenKey);
    await _sharedPreferences.remove(AppConstants.userIdKey);
    await _sharedPreferences.remove(AppConstants.userEmailKey);
    appLogger.info('Session cleared successfully');
  }

  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
    await _sharedPreferences.clear();
    appLogger.info('All data cleared successfully');
  }

  Future<void> saveThemeMode(String mode) async {
    await _sharedPreferences.setString(AppConstants.themeKey, mode);
  }

  String? getThemeMode() {
    return _sharedPreferences.getString(AppConstants.themeKey);
  }

  Future<void> saveLanguage(String languageCode) async {
    await _sharedPreferences.setString(AppConstants.languageKey, languageCode);
  }

  String? getLanguage() {
    return _sharedPreferences.getString(AppConstants.languageKey);
  }
}
