import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefHelper {
  static SharedPreferences? _prefs;

  // Initialize SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> saveUsername(String username) async {
    await _prefs?.setString('username', username);
  }

  static String? getUsername() {
    return _prefs?.getString('username');
  }

  static Future<void> savePassword(String username) async {
    await _prefs?.setString('username', username);
  }

  static String? getPassword() {
    return _prefs?.getString('username');
  }

  // Save login token
  static Future<void> saveToken(String token) async {
    await _prefs?.setString('user_api_hash', token);
  }

  // Get saved token
  static String? getToken() {
    return _prefs?.getString('user_api_hash');
  }

  // Save login status
  static Future<void> saveLoginStatus(bool isLoggedIn) async {
    await _prefs?.setBool('is_logged_in', isLoggedIn);
  }

  // Check if user is logged in
  static bool? isLoggedIn() {
    return _prefs?.getBool('is_logged_in');
  }

  // Clear all saved data (for logout)
  static Future<void> clearData() async {
    await _prefs?.clear();
  }
}