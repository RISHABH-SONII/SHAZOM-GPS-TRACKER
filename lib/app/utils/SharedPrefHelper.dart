import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shazomgps/app/data_models/latestDevice/get_device_latest_model.dart'
    as latestUpdate;
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart'
    as vehicle;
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

  static Future<void> savePassword(String password) async {
    await _prefs?.setString('password', password);
  }

  static String? getPassword() {
    return _prefs?.getString('password');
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
  static Future<bool> isCacheStale(int deviceId,
      {Duration maxAge = const Duration(days: 7)}) async {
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

  /// Convert vehicle.Items to latestUpdate.Items for caching
  static latestUpdate.Items convertVehicleToLatestUpdate(vehicle.Items vehicleItem) {
    return latestUpdate.Items(
      id: vehicleItem.id,
      alarm: vehicleItem.alarm,
      name: vehicleItem.name,
      online: vehicleItem.online,
      time: vehicleItem.time,
      timestamp: vehicleItem.timestamp,
      acktimestamp: vehicleItem.acktimestamp,
      lat: vehicleItem.lat,
      lng: vehicleItem.lng,
      course: vehicleItem.course,
      speed: vehicleItem.speed,
      altitude: vehicleItem.altitude,
      iconType: vehicleItem.iconType,
      iconColor: vehicleItem.iconColor,
      iconColors: vehicleItem.iconColors != null
          ? latestUpdate.IconColors(
              moving: vehicleItem.iconColors!.moving,
              stopped: vehicleItem.iconColors!.stopped,
              offline: vehicleItem.iconColors!.offline,
              engine: vehicleItem.iconColors!.engine,
              blocked: vehicleItem.iconColors!.blocked,
            )
          : null,
      icon: vehicleItem.icon != null
          ? latestUpdate.Icon(
              id: vehicleItem.icon!.id,
              userId: vehicleItem.icon!.userId,
              type: vehicleItem.icon!.type,
              order: vehicleItem.icon!.order,
              width: vehicleItem.icon!.width,
              height: vehicleItem.icon!.height,
              path: vehicleItem.icon!.path,
              byStatus: vehicleItem.icon!.byStatus,
            )
          : null,
      power: vehicleItem.power,
      address: vehicleItem.address,
      protocol: vehicleItem.protocol,
      driver: vehicleItem.driver,
      driverData: vehicleItem.driverData != null
          ? latestUpdate.DriverData(
              id: vehicleItem.driverData!.id,
              userId: vehicleItem.driverData!.userId,
              deviceId: vehicleItem.driverData!.deviceId,
              name: vehicleItem.driverData!.name,
              rfid: vehicleItem.driverData!.rfid,
              phone: vehicleItem.driverData!.phone,
              email: vehicleItem.driverData!.email,
              description: vehicleItem.driverData!.description,
              createdAt: vehicleItem.driverData!.createdAt,
              updatedAt: vehicleItem.driverData!.updatedAt,
            )
          : null,
      sensors: vehicleItem.sensors != null
          ? jsonEncode(vehicleItem.sensors!.map((s) => s.toJson()).toList())
          : null,
      services: vehicleItem.services != null
          ? jsonEncode(vehicleItem.services!.map((s) => s.toJson()).toList())
          : null,
      tail: vehicleItem.tail != null
          ? jsonEncode(vehicleItem.tail!.map((t) => t.toJson()).toList())
          : null,
      distanceUnitHour: vehicleItem.distanceUnitHour,
      unitOfDistance: vehicleItem.unitOfDistance,
      unitOfAltitude: vehicleItem.unitOfAltitude,
      unitOfCapacity: vehicleItem.unitOfCapacity,
      stopDuration: vehicleItem.stopDuration,
      stopDurationSec: vehicleItem.stopDurationSec,
      movedTimestamp: vehicleItem.movedTimestamp,
      engineStatus: vehicleItem.engineStatus,
      detectEngine: vehicleItem.detectEngine,
      engineHours: vehicleItem.engineHours,
      totalDistance: vehicleItem.totalDistance,
      inaccuracy: vehicleItem.inaccuracy,
      simExpirationDate: vehicleItem.simExpirationDate,
      deviceData: vehicleItem.deviceData != null
          ? latestUpdate.DeviceData(
              id: vehicleItem.deviceData!.id,
              userId: vehicleItem.deviceData!.userId,
              currentDriverId: vehicleItem.deviceData!.currentDriverId,
              currentDriverRfid: vehicleItem.deviceData!.currentDriverRfid,
              timezoneId: vehicleItem.deviceData!.timezoneId,
              traccarDeviceId: vehicleItem.deviceData!.traccarDeviceId,
              iconId: vehicleItem.deviceData!.iconId,
              modelId: vehicleItem.deviceData!.modelId,
              iconColors: vehicleItem.deviceData!.iconColors != null
                  ? latestUpdate.IconColors(
                      moving: vehicleItem.deviceData!.iconColors!.moving,
                      stopped: vehicleItem.deviceData!.iconColors!.stopped,
                      offline: vehicleItem.deviceData!.iconColors!.offline,
                      engine: vehicleItem.deviceData!.iconColors!.engine,
                      blocked: vehicleItem.deviceData!.iconColors!.blocked,
                    )
                  : null,
              active: vehicleItem.deviceData!.active,
              kind: vehicleItem.deviceData!.kind,
              deleted: vehicleItem.deviceData!.deleted,
              name: vehicleItem.deviceData!.name,
              imei: vehicleItem.deviceData!.imei,
              fuelMeasurementId: vehicleItem.deviceData!.fuelMeasurementId,
              fuelQuantity: vehicleItem.deviceData!.fuelQuantity,
              fuelPrice: vehicleItem.deviceData!.fuelPrice,
              fuelPerKm: vehicleItem.deviceData!.fuelPerKm,
              fuelPerH: vehicleItem.deviceData!.fuelPerH,
              simNumber: vehicleItem.deviceData!.simNumber,
              msisdn: vehicleItem.deviceData!.msisdn,
              deviceModel: vehicleItem.deviceData!.deviceModel,
              plateNumber: vehicleItem.deviceData!.plateNumber,
              vin: vehicleItem.deviceData!.vin,
              registrationNumber: vehicleItem.deviceData!.registrationNumber,
              objectOwner: vehicleItem.deviceData!.objectOwner,
              additionalNotes: vehicleItem.deviceData!.additionalNotes,
              authentication: vehicleItem.deviceData!.authentication,
              comment: vehicleItem.deviceData!.comment,
              expirationDate: vehicleItem.deviceData!.expirationDate,
              simExpirationDate: vehicleItem.deviceData!.simExpirationDate,
              simActivationDate: vehicleItem.deviceData!.simActivationDate,
              installationDate: vehicleItem.deviceData!.installationDate,
              tailColor: vehicleItem.deviceData!.tailColor,
              tailLength: vehicleItem.deviceData!.tailLength,
              engineHours: vehicleItem.deviceData!.engineHours,
              detectEngine: vehicleItem.deviceData!.detectEngine,
              detectSpeed: vehicleItem.deviceData!.detectSpeed,
              detectDistance: vehicleItem.deviceData!.detectDistance,
              minMovingSpeed: vehicleItem.deviceData!.minMovingSpeed,
              minFuelFillings: vehicleItem.deviceData!.minFuelFillings,
              minFuelThefts: vehicleItem.deviceData!.minFuelThefts,
              snapToRoad: vehicleItem.deviceData!.snapToRoad,
              gprsTemplatesOnly: vehicleItem.deviceData!.gprsTemplatesOnly,
              validByAvgSpeed: vehicleItem.deviceData!.validByAvgSpeed,
              maxSpeed: vehicleItem.deviceData!.maxSpeed,
              parameters: vehicleItem.deviceData!.parameters,
              currents: vehicleItem.deviceData!.currents,
              createdAt: vehicleItem.deviceData!.createdAt,
              updatedAt: vehicleItem.deviceData!.updatedAt,
              forward: vehicleItem.deviceData!.forward,
              deviceTypeId: vehicleItem.deviceData!.deviceTypeId,
              appTrackerLogin: vehicleItem.deviceData!.appTrackerLogin,
              fuelDetectSecAfterStop: vehicleItem.deviceData!.fuelDetectSecAfterStop,
              lbs: vehicleItem.deviceData!.lbs,
              fuelType: vehicleItem.deviceData!.fuelType,
              fuelEmissions: vehicleItem.deviceData!.fuelEmissions,
              pivot: vehicleItem.deviceData!.pivot != null
                  ? latestUpdate.Pivot(
                      userId: vehicleItem.deviceData!.pivot!.userId,
                      deviceId: vehicleItem.deviceData!.pivot!.deviceId,
                      groupId: vehicleItem.deviceData!.pivot!.groupId,
                      active: vehicleItem.deviceData!.pivot!.active,
                      currentDriverId: vehicleItem.deviceData!.pivot!.currentDriverId,
                      timezoneId: vehicleItem.deviceData!.pivot!.timezoneId,
                    )
                  : null,
              icon: vehicleItem.deviceData!.icon != null
                  ? latestUpdate.Icon(
                      id: vehicleItem.deviceData!.icon!.id,
                      userId: vehicleItem.deviceData!.icon!.userId,
                      type: vehicleItem.deviceData!.icon!.type,
                      order: vehicleItem.deviceData!.icon!.order,
                      width: vehicleItem.deviceData!.icon!.width,
                      height: vehicleItem.deviceData!.icon!.height,
                      path: vehicleItem.deviceData!.icon!.path,
                      byStatus: vehicleItem.deviceData!.icon!.byStatus,
                    )
                  : null,
              traccar: vehicleItem.deviceData!.traccar != null
                  ? latestUpdate.Traccar(
                      id: vehicleItem.deviceData!.traccar!.id,
                      name: vehicleItem.deviceData!.traccar!.name,
                      uniqueId: vehicleItem.deviceData!.traccar!.uniqueId,
                      latestPositionId: vehicleItem.deviceData!.traccar!.latestPositionId,
                      lastValidLatitude:
                          vehicleItem.deviceData!.traccar!.lastValidLatitude,
                      lastValidLongitude:
                          vehicleItem.deviceData!.traccar!.lastValidLongitude,
                      other: vehicleItem.deviceData!.traccar!.other,
                      speed: vehicleItem.deviceData!.traccar!.speed,
                      time: vehicleItem.deviceData!.traccar!.time,
                      deviceTime: vehicleItem.deviceData!.traccar!.deviceTime,
                      serverTime: vehicleItem.deviceData!.traccar!.serverTime,
                      ackTime: vehicleItem.deviceData!.traccar!.ackTime,
                      altitude: vehicleItem.deviceData!.traccar!.altitude,
                      course: vehicleItem.deviceData!.traccar!.course,
                      power: vehicleItem.deviceData!.traccar!.power,
                      address: vehicleItem.deviceData!.traccar!.address,
                      protocol: vehicleItem.deviceData!.traccar!.protocol,
                      latestPositions: vehicleItem.deviceData!.traccar!.latestPositions,
                      movedAt: vehicleItem.deviceData!.traccar!.movedAt,
                      stopedAt: vehicleItem.deviceData!.traccar!.stopedAt,
                      moveBeginAt: vehicleItem.deviceData!.traccar!.moveBeginAt,
                      stopBeginAt: vehicleItem.deviceData!.traccar!.stopBeginAt,
                      parkedEndAt: vehicleItem.deviceData!.traccar!.parkedEndAt,
                      engineOnAt: vehicleItem.deviceData!.traccar!.engineOnAt,
                      engineOffAt: vehicleItem.deviceData!.traccar!.engineOffAt,
                      engineChangedAt: vehicleItem.deviceData!.traccar!.engineChangedAt,
                      updatedAt: vehicleItem.deviceData!.traccar!.updatedAt,
                      databaseId: vehicleItem.deviceData!.traccar!.databaseId,
                    )
                  : null,
              lastValidLatitude: vehicleItem.deviceData!.lastValidLatitude,
              lastValidLongitude: vehicleItem.deviceData!.lastValidLongitude,
              latestPositions: vehicleItem.deviceData!.latestPositions,
              iconType: vehicleItem.deviceData!.iconType,
              enable: vehicleItem.deviceData!.enable,
              groupId: vehicleItem.deviceData!.groupId,
              userTimezoneId: vehicleItem.deviceData!.userTimezoneId,
              time: vehicleItem.deviceData!.time,
              course: vehicleItem.deviceData!.course,
              speed: vehicleItem.deviceData!.speed,
            )
          : null,
    );
  }

  // ── FCM token submission flag ──────────────────────────────────────────────
  // Persisted so we don't re-submit the FCM token on every cold restart.

  static Future<void> setFcmTokenSubmitted(bool value) async {
    await _prefs?.setBool('fcm_token_submitted', value);
  }

  static bool getFcmTokenSubmitted() {
    return _prefs?.getBool('fcm_token_submitted') ?? false;
  }

  // Call this on logout so the token gets re-registered on next login
  static Future<void> clearFcmTokenSubmitted() async {
    await _prefs?.remove('fcm_token_submitted');
  }

  /// Cache vehicle data from vehicle info page for trackVehicleScreen
  static Future<void> cacheVehicleDataForTracking(vehicle.Items vehicleItem) async {
    if (vehicleItem.id != null) {
      final convertedItem = convertVehicleToLatestUpdate(vehicleItem);
      await saveLatestItemForDevice(vehicleItem.id!, convertedItem);
      debugPrint('SharedPrefHelper: Cached vehicle data for device ${vehicleItem.id}');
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
