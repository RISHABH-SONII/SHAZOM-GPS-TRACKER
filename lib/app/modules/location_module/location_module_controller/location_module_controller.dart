import 'dart:async';

import 'package:flutter/foundation.dart'; // debugPrint
import 'package:custom_info_window/custom_info_window.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../networking/api_client.dart';
import '../../../networking/dio_interceptor.dart';
import '../../../utils/SharedPrefHelper.dart';
import '../../../utils/snackBar.dart';
import '../../vehicle_info_module/vehicle_info_controller.dart';

// Model for Map Points
class VehicleMarker {
  final String id;
  final double lat;
  final double lng;
  final String number;
  final String type;
  final String? status;
  final String? dateTime;
  final String? address;
  final String? engine;
  final String? voltage;

  VehicleMarker({
    required this.id,
    required this.lat,
    required this.lng,
    required this.number,
    required this.type,
    this.status,
    this.dateTime,
    this.address,
    this.engine,
    this.voltage,
  });
}

class LocationModuleController extends GetxController {
  var markers = <Marker>{}.obs;
  var vehicles = <VehicleMarker>[].obs;
  var currentIndex = 0.obs;
  var mapZoom = 8.0.obs;
  var mapType = MapType.normal.obs;
  var currentInfoWindowsIndex = (-1).obs; // -1 = none selecte
  var trafficEnabled = false.obs;
  final ApiClient _apiClient = ApiClient();
  final errorMessage = RxString('');
  GoogleMapController? mapController;
  final customInfoWindowController = CustomInfoWindowController();
  final VehicleInfoController controller = Get.find<VehicleInfoController>();

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
  }

  @override
  void onClose() {
    customInfoWindowController.dispose();
    super.onClose();
  }

  Future<void> loadVehicles() async {
    try {
      debugPrint(">>>111 All Device");
      debugPrint(controller.allVehicles.length.toString());
      vehicles.clear();
      controller.allVehicles.forEach(
        (element) {
          debugPrint(element.name.toString());
          vehicles.add(
            VehicleMarker(
              id: element.id.toString(),
              lat: element.lat ?? 00.00,
              lng: element.lng ?? 00.00,
              number: element.name ?? '',
              type: element.name ?? '',
              status: element.detectEngine ?? '',
              dateTime: element.time ?? '',
              address: element.address,
              engine: element.detectEngine ?? '',
              voltage: element.power ?? '',
            ),
          );
        },
      );
      debugPrint(">>> All Device");
      vehicles.forEach(
        (element) {
          debugPrint("${element.lat}-${element.lng}");
        },
      );

      // vehicles.assignAll([
      //   VehicleMarker(
      //     id: "1",
      //     lat: 28.6139,
      //     lng: 77.2090,
      //     number: "UP66V2733",
      //     type: "Truck",
      //     status: "Running",
      //     dateTime: "03 Sep 2025 06:44 PM",
      //     address: "Delhi, India",
      //     engine: "ON",
      //     voltage: "12.4 V",
      //   ),
      //   VehicleMarker(
      //     id: "2",
      //     lat: 19.0760,
      //     lng: 72.8777,
      //     number: "MH12RK8741",
      //     type: "Car",
      //     status: "Stopped",
      //     dateTime: "03 Sep 2025 06:40 PM",
      //     address: "Mumbai, Maharashtra",
      //     engine: "OFF",
      //     voltage: "11.9 V",
      //   ),
      //   VehicleMarker(
      //     id: "3",
      //     lat: 12.9716,
      //     lng: 77.5946,
      //     number: "KL4598460",
      //     type: "Bus",
      //     status: "Idle",
      //     dateTime: "03 Sep 2025 06:30 PM",
      //     address: "Bengaluru, Karnataka",
      //     engine: "OFF",
      //     voltage: "12.2 V",
      //   ),
      // ]);
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      debugPrint(e.toString());
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(title: 'Timeout', message: 'Request took too long');
    } catch (e) {
      debugPrint(e.toString());
      _handleError(e);
    } finally {}

    markers.value = vehicles.map((v) {
      return Marker(
        markerId: MarkerId(v.id),
        position: LatLng(v.lat, v.lng),
        infoWindow: InfoWindow(title: v.number, snippet: v.type),
      );
    }).toSet();
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    customInfoWindowController.googleMapController = controller;
    focusMarker(currentIndex.value, mapZoom.value);
  }

  void focusMarker(int index, double zoom) {
    if (vehicles.isEmpty || mapController == null) return;
    final v = vehicles[index];
    mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(v.lat, v.lng), zoom),
    );
  }

  void nextMarker() {
    if (vehicles.isEmpty) return;
    currentIndex.value = (currentIndex.value + 1) % vehicles.length;
    focusMarker(currentIndex.value, 16);
    mapZoom.value = 16;
  }

  void prevMarker() {
    if (vehicles.isEmpty) return;
    currentIndex.value = (currentIndex.value - 1 + vehicles.length) % vehicles.length;
    focusMarker(currentIndex.value, 16);
    mapZoom.value = 16;
  }

  void onLocationPressed() async {
    final pos = await _getCurrentPosition();
    if (pos != null && mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(pos.latitude, pos.longitude),
            zoom: 16, // Good zoom for street-level
          ),
        ),
      );
    }
  }

  void toggleMapType() {
    switch (mapType.value) {
      case MapType.normal:
        mapType.value = MapType.satellite;
      case MapType.terrain:
        mapType.value = MapType.normal;
        break;
      default:
        mapType.value = MapType.normal;
    }
  }

  void toggleTraffic() {
    trafficEnabled.value = !trafficEnabled.value;
  }

  // void onMapCreated(GoogleMapController controller) {
  //   mapController = controller;
  //
  //   focusMarker(currentIndex.value);
  // }
  //
  // void focusMarker(int index) {
  //   if (vehicles.isEmpty || mapController == null) return;
  //   final v = vehicles[index];
  //   mapController!.animateCamera(CameraUpdate.newLatLngZoom(LatLng(v.lat, v.lng), 6));
  // }
  //
  // void nextMarker() {
  //   if (vehicles.isEmpty) return;
  //   currentIndex.value = (currentIndex.value + 1) % vehicles.length;
  //   focusMarker(currentIndex.value);
  // }
  //
  // void prevMarker() {
  //   if (vehicles.isEmpty) return;
  //   currentIndex.value = (currentIndex.value - 1 + vehicles.length) % vehicles.length;
  //   focusMarker(currentIndex.value);
  // }

  void selectMarker(int index) {
    currentInfoWindowsIndex.value = index;
  }

  void clearSelection() {
    currentInfoWindowsIndex.value = -1;
  }

  void _handleError(dynamic error) {
    errorMessage.value = error.toString();
    SnackBarHelper.showSnackbar(title: 'Error', message: error.toString());
  }

  // Helper methods
  Future<String> _getValidToken() async {
    final token = SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }

  Future<Position?> _getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null; // Location services are off
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null; // User denied
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null; // Cannot request again
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}
