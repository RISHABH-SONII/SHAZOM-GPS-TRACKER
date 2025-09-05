import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shazomgps/app/data_models/latestDevice/get_device_latest_model.dart' as latestUpdate;
import 'package:shazomgps/app/modules/vehicle_info_module/components/GroupedVehicleModel/grouped_vehicle_model.dart';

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

  static Future<void> saveGroupedVehicles(List<GroupedVehicles> groups) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = GroupedVehicles.encodeList(groups);
    await prefs.setString("groupedVehicles", encoded);
  }

  static Future<List<GroupedVehicles>> getGroupedVehicles() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString("groupedVehicles");
    if (cached != null && cached.isNotEmpty) {
      return GroupedVehicles.decodeList(cached);
    }
    return [];
  }

  static const _kDeviceCachePrefix = 'latest_item_device_'; // + <deviceId>

  static Future<void> saveLatestItemForDevice(
      int deviceId,
      latestUpdate.Items item,
      ) async {
    final prefs = await SharedPreferences.getInstance();
    // Put a small envelope so we can store timestamp if needed
    final payload = jsonEncode({
      'saved_at': DateTime.now().toIso8601String(),
      'item': item.toJson(), // ensure your model has toJson()
    });
    await prefs.setString('$_kDeviceCachePrefix$deviceId', payload);
  }

  static Future<latestUpdate.Items?> getLatestItemForDevice(int deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_kDeviceCachePrefix$deviceId');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final itemJson = decoded['item'] as Map<String, dynamic>;
      return latestUpdate.Items.fromJson(itemJson); // ensure fromJson exists
    } catch (_) {
      return null;
    }
  }

  // Optional: TTL check (e.g., ignore cache older than N hours)
  static Future<bool> isCacheStale(int deviceId, {Duration maxAge = const Duration(days: 7)}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_kDeviceCachePrefix$deviceId');
    if (raw == null) return true;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final savedAt = DateTime.tryParse(decoded['saved_at'] ?? '');
      if (savedAt == null) return true;
      return DateTime.now().difference(savedAt) > maxAge;
    } catch (_) {
      return true;
    }
  }


// // Save latest vehicle response
  // static Future<void> saveLatestResponse(GetDeviceLatest data) async {
  //   if (_prefs == null) await init();
  //   String jsonString = jsonEncode(data.toJson());
  //   await _prefs?.setString("latest_vehicle_data", jsonString);
  // }
  //
  // // Get latest vehicle response
  // static GetDeviceLatest? getLatestResponse() {
  //   if (_prefs == null) return null;
  //   final jsonString = _prefs?.getString("latest_vehicle_data");
  //   if (jsonString == null || jsonString.isEmpty) return null;
  //   final jsonMap = jsonDecode(jsonString);
  //   return GetDeviceLatest.fromJson(jsonMap);
  // }
}