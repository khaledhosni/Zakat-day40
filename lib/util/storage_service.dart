import 'package:shared_preferences/shared_preferences.dart';

class StorageService {

  static final _prefs = SharedPreferencesAsync();

  static Future<void> saveString(
      String key,
      String value,
      ) async {
    await _prefs.setString(key, value);
  }

  static Future<String?> getString(String key) {
    return _prefs.getString(key);
  }

  static Future<void> saveBool(
      String key,
      bool value,
      ) async {
    await _prefs.setBool(key, value);
  }

  static Future<bool?> getBool(String key) {
    return _prefs.getBool(key);
  }

  static Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  static Future<void> clear() async {
    await _prefs.clear();
  }
}