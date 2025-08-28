import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/networking/dio_interceptor.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart'
as vehicleResponse;
import 'package:shazomgps/app/data_models/latestDevice/get_device_latest_model.dart'
as latestUpdate;

class TrackController extends GetxController {
  Timer? _timer;
  late final vehicleResponse.Items? vehicleResponseModel;
  latestUpdate.Items? latestUpdateModel;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final ApiClient _apiClient = ApiClient();

  GoogleMapController? mapController;

  // Vehicle & driver info
  final vehicleName = ''.obs;
  final odoMeterValue = 0.obs;
  final currentSpeed = 0.0.obs;
  final distanceTraveled = 0.0.obs;
  final mileage = 0.obs;
  final engineStatus = false.obs;

  // Location data
  final currentAddress = ''.obs;
  final deviceTime = ''.obs;
  final serverTime = ''.obs;

  // Status
  final vehicleStatus = <String, String>{}.obs;

  // Map markers & polylines
  final markers = <Marker>{}.obs;
  final polylines = <Polyline>{}.obs;

  // Bottom navigation & action buttons
  final actionButtons = <Map<String, dynamic>>[].obs;
  final bottomNavItems = <Map<String, dynamic>>[].obs;
  final statusIndicators = <Map<String, dynamic>>[].obs;
  final optionContainer = <Map<String, dynamic>>[].obs;

  static const CameraPosition initialPosition = CameraPosition(
    target: LatLng(11.1085, 77.3411),
    zoom: 14.0,
  );

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    vehicleResponseModel = args["vehicle"];
    print(
        "Vehicle data fetched in track screen ::: ${vehicleResponseModel?.toJson()}");

    if (vehicleResponseModel?.id != null) {
      int deviceId = vehicleResponseModel!.id!;
      getLatestUpdate(deviceId);

      _timer = Timer.periodic(const Duration(seconds: 2), (_) {
        getLatestUpdate(deviceId);
      });
    }
  }

  @override
  void onClose() {
    _timer?.cancel(); // Cancel timer to avoid memory leaks
    super.onClose();
  }

  Future<String> _getValidToken() async {
    final token = await SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }

  Future<void> getLatestUpdate(int vehicleId) async {
    try {
      print("vehicleId for fetching api data ::: $vehicleId");
      _setLoadingState(true);
      final token = await _getValidToken();
      print("Login token vehicle info ::: $token");

      final response =
          await _apiClient.getLatestDevices("en", token, vehicleId);

      if (response.items != null && response.items!.isNotEmpty) {
        await _updateVehicleData(response);
      } else {
        print("No items in API response. Loading from SharedPreferences...");
        final savedData = await SharedPrefHelper.getLatestResponse()
            as latestUpdate.GetDeviceLatest?;
        if (savedData != null) {
          await _updateVehicleData(savedData);
        }
      }
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(
        title: 'Timeout',
        message: 'Request took too long',
      );
    } catch (e) {
      _handleError(e);
    } finally {
      _setLoadingState(false);
    }
  }

  Future<void> _updateVehicleData(latestUpdate.GetDeviceLatest data) async {
    if (data.items == null || data.items!.isEmpty) return;
    final latestData = data.items!.first;
    latestUpdateModel = latestData;

    vehicleName.value = latestData.deviceData?.name ?? '';

    List<dynamic> sensorsList = [];
    if (latestData.sensors != null && latestData.sensors is String) {
      try {
        sensorsList = jsonDecode(latestData.sensors as String);
      } catch (_) {
        sensorsList = [];
      }
    }

    final odometerSensor = sensorsList.firstWhere(
      (sensor) => sensor['type'] == 'odometer',
      orElse: () => null,
    );
    odoMeterValue.value = (odometerSensor != null
            ? (odometerSensor['val'] as num?)?.toInt()
            : 0) ??
        0;

    currentSpeed.value = latestData.speed?.toDouble() ?? 0.0;
    distanceTraveled.value = latestData.totalDistance ?? 0.0;
    engineStatus.value = latestData.engineStatus ?? false;
    currentAddress.value = latestData.address ?? '';
    deviceTime.value = latestData.deviceData?.traccar?.deviceTime ?? '';
    serverTime.value = latestData.deviceData?.traccar?.serverTime ?? '';

    final mileageSensor = sensorsList.firstWhere(
      (sensor) => sensor['type'] == 'Mileage',
      orElse: () => null,
    );
    mileage.value =
        (mileageSensor != null ? (mileageSensor['val'] as num?)?.toInt() : 0) ??
            0;

    if (latestData.lat != null && latestData.lng != null) {
      currentAddress.value =
          await getAddressFromLatLng(latestData.lat!, latestData.lng!);
    }

    vehicleStatus.assignAll({
      'Running': latestData.engineStatus == true ? 'Active' : '00:00:00 Hrs',
      'Stop': '00:00:00 Hrs',
      'Idle': '00:00:00 Hrs',
      'Inactive': '00:00:00 Hrs',
    });

    markers.assignAll({
      Marker(
        markerId: const MarkerId('vehicle'),
        position: LatLng(latestData.lat ?? 11.1085, latestData.lng ?? 77.3411),
        infoWindow: InfoWindow(title: vehicleName.value),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ),
    });

    polylines.assignAll({
      Polyline(
        polylineId: const PolylineId('route'),
        points: [
          LatLng(latestData.lat ?? 11.1085, latestData.lng ?? 77.3411),
          LatLng((latestData.lat ?? 11.1085) + 0.001,
              (latestData.lng ?? 77.3411) + 0.001),
        ],
        color: Colors.blue,
        width: 4,
      ),
    });
  }

  Future<String> getAddressFromLatLng(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        return '${p.street}, ${p.subLocality}, ${p.locality}, ${p.administrativeArea}, ${p.country}';
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  void _handleError(dynamic error) {
    errorMessage.value = error.toString();
    SnackBarHelper.showSnackbar(title: 'Error', message: error.toString());
  }

  void _setLoadingState(bool loading) {
    isLoading.value = loading;
    if (loading) errorMessage.value = '';
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }
}
