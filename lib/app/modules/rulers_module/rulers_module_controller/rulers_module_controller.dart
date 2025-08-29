import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

import '../../../utils/get_current_location.dart';

class RulersModuleController extends GetxController {
  var selectedPolygonColor = const Color(0xFFFF9800).obs; // Orange color
  var isLoading = false.obs;
  var mapCenter = const gmaps.LatLng(23.2599, 77.4126).obs; // Bhopal coordinates
  var nameError = RxString('');

  gmaps.GoogleMapController? mapController;
  final RxList<gmaps.LatLng> selectPoints = <gmaps.LatLng>[].obs;
  final RxSet<gmaps.Marker> markers = <gmaps.Marker>{}.obs;
  final RxString selectedArea = "BBOX 2".obs;

  gmaps.LatLng initialPosition = gmaps.LatLng(20.5937, 78.9629);

  @override
  void onInit() {
    getCurrentLocation();
    selectPoints.clear();
    markers.clear();

    super.onInit();
  }

  getCurrentLocation() async {
    gmaps.LatLng? location = await LocationService.getCurrentLocation();
    initialPosition = location!;
  }

  // Google Map events
  void onMapCreated(gmaps.GoogleMapController controller) {
    mapController = controller;
  }

  void onMapTapped(gmaps.LatLng position) {
    addPoint(position);
  }

  void addPoint(gmaps.LatLng point) {
    selectPoints.add(point);
    // Add marker for the point
    String markerId = 'marker_${selectPoints.length}';
    markers.add(
      gmaps.Marker(
        markerId: gmaps.MarkerId(markerId),
        position: point,
        icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
          gmaps.BitmapDescriptor.hueGreen,
        ),
        infoWindow: gmaps.InfoWindow(
          title: 'Point ${selectPoints.length}',
          snippet: '${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}',
        ),
      ),
    );

    if (selectPoints.length >= 2) {}
  }

  void close() {
    selectPoints.clear();
    markers.clear();
    Get.back();
  }

  double calculateDistance(gmaps.LatLng point1, gmaps.LatLng point2) {
    const double earthRadius = 6371000; // Earth's radius in meters

    double lat1Rad = point1.latitude * math.pi / 180;
    double lat2Rad = point2.latitude * math.pi / 180;
    double deltaLatRad = (point2.latitude - point1.latitude) * math.pi / 180;
    double deltaLngRad = (point2.longitude - point1.longitude) * math.pi / 180;

    double a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) + math.cos(lat1Rad) * math.cos(lat2Rad) * math.sin(deltaLngRad / 2) * math.sin(deltaLngRad / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  /// Returns formatted string with distance
  String calculateTotalDistance() {
    if (selectPoints.length < 2) return "Select at least 2 points";
    double totalDistance = 0.0;
    for (int i = 0; i < selectPoints.length - 1; i++) {
      totalDistance += calculateDistance(selectPoints[i], selectPoints[i + 1]);
    }
    return "${totalDistance.toStringAsFixed(2)} meters";
    // if (totalDistance < 1000) {
    //   return "${totalDistance.toStringAsFixed(2)} meters";
    // } else {
    //   return "${(totalDistance / 1000).toStringAsFixed(2)} km";
    // }
  }
}
