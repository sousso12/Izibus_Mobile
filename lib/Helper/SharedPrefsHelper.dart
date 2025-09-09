import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsHelper {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static Future<void> setRegistered(bool value) async {
    await _prefs?.setBool('is_registered', value);
  }

  static bool get isRegistered => _prefs?.getBool('is_registered') ?? false;

  static Future<void> setPhone(String phone) async {
    await _prefs?.setString('user_phone', phone);
  }

  static String get phone => _prefs?.getString('user_phone') ?? '';

  static Future<void> setUserId(String id) async {
    await _prefs?.setString('user_id', id);
  }

  static String get userId => _prefs?.getString('user_id') ?? '';

  static Future<void> clearAll() async {
    await _prefs?.clear();
  }

  static Future<String> getUserIdAsync() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_id') ?? '';
  }

}
