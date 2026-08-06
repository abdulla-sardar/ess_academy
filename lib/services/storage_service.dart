import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> setLoggedIn(bool value) async => await _prefs.setBool(AppConstants.keyIsLoggedIn, value);
  static bool get isLoggedIn => _prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;

  static Future<void> setUserRole(String role) async => await _prefs.setString(AppConstants.keyUserRole, role);
  static String get userRole => _prefs.getString(AppConstants.keyUserRole) ?? '';

  static Future<void> setUserId(String id) async => await _prefs.setString(AppConstants.keyUserId, id);
  static String get userId => _prefs.getString(AppConstants.keyUserId) ?? '';

  static Future<void> setUserName(String name) async => await _prefs.setString(AppConstants.keyUserName, name);
  static String get userName => _prefs.getString(AppConstants.keyUserName) ?? '';

  static Future<void> setUserEmail(String email) async => await _prefs.setString(AppConstants.keyUserEmail, email);
  static String get userEmail => _prefs.getString(AppConstants.keyUserEmail) ?? '';

  static Future<void> setUserAvatar(String avatar) async => await _prefs.setString(AppConstants.keyUserAvatar, avatar);
  static String get userAvatar => _prefs.getString(AppConstants.keyUserAvatar) ?? '';

  static Future<void> clearAll() async => await _prefs.clear();

  // Generic helpers
  static Future<void> setString(String key, String value) async => await _prefs.setString(key, value);
  static String getString(String key) => _prefs.getString(key) ?? '';
  static Future<void> setBool2(String key, bool value) async => await _prefs.setBool(key, value);
  static bool getBool(String key, {bool def = false}) => _prefs.getBool(key) ?? def;
}
