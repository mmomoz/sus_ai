import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../exceptions/app_exception.dart';
import '../../utils/app_logger.dart';

class LocalStorageService {
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ── Shared Preferences (non-sensitive) ────────────────────────────────────

  Future<void> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  // ── Secure Storage (sensitive data: tokens, CI hash) ───────────────────────

  Future<void> setSecure(String key, String value) async {
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (e) {
      AppLogger.e('SecureStorage write failed', e);
      throw StorageException(message: 'No se pudo guardar datos seguros', originalError: e);
    }
  }

  Future<String?> getSecure(String key) async {
    try {
      return await _secureStorage.read(key: key);
    } catch (e) {
      AppLogger.e('SecureStorage read failed', e);
      return null;
    }
  }

  Future<void> deleteSecure(String key) async {
    await _secureStorage.delete(key: key);
  }

  Future<void> deleteAllSecure() async {
    await _secureStorage.deleteAll();
  }
}

// Keys constants
class StorageKeys {
  StorageKeys._();

  static const String userId = 'user_id';
  static const String userRole = 'user_role';
  static const String userCiHash = 'user_ci_hash';
  static const String fcmToken = 'fcm_token';
  static const String preferredLanguage = 'preferred_language';
  static const String accessibilityMode = 'accessibility_mode';
  static const String textScale = 'text_scale';
  static const String voiceEnabled = 'voice_enabled';
  static const String onboardingComplete = 'onboarding_complete';
}
