import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

import '../../../utils/SharedPrefHelper.dart';
import '../../../utils/get_current_location.dart';
import '../../../utils/snackBar.dart';

class GeofencesModuleController extends GetxController {
  var selectedPolygonColor = const Color(0xFFFF9800).obs; // Orange color
  var geofenceList = <Geofence>[].obs;
  final errorMessage = ''.obs;
  var isLoading = false.obs;
  var mapCenter = const gmaps.LatLng(23.2599, 77.4126).obs; // Bhopal coordinates
  var nameError = RxString('');

  String type = "polygon";
  // Google Maps controller
  gmaps.GoogleMapController? mapController;
  final RxList<gmaps.LatLng> polygonPoints = <gmaps.LatLng>[].obs;
  final RxSet<gmaps.Polygon> polygons = <gmaps.Polygon>{}.obs;
  final RxSet<gmaps.Marker> markers = <gmaps.Marker>{}.obs;
  final RxBool isPolygonMode = true.obs;
  final RxString selectedArea = "BBOX 2".obs;

  gmaps.LatLng initialPosition = gmaps.LatLng(20.5937, 78.9629);
  final nameController = TextEditingController();
  // Color picker values
  var redValue = 255.0.obs;
  var greenValue = 152.0.obs;
  var blueValue = 0.0.obs;

  @override
  void onInit() {
    getCurrentLocation();
    super.onInit();
    updateColorFromRGB();
  }

  getCurrentLocation() async {
    gmaps.LatLng? location = await LocationService.getCurrentLocation();
    initialPosition = location!;
  }

  bool validate() {
    bool isValid = true;

    if (nameController.text.trim().isEmpty) {
      nameError.value = "Name is required";
      isValid = false;
    } else {
      nameError.value = '';
    }
    return isValid;
  }

  void updateRedValue(double value) {
    redValue.value = value;
    updateColorFromRGB();
  }

  void updateGreenValue(double value) {
    greenValue.value = value;
    updateColorFromRGB();
  }

  void updateBlueValue(double value) {
    blueValue.value = value;
    updateColorFromRGB();
  }

  void updateColorFromRGB() {
    selectedPolygonColor.value = Color.fromRGBO(
      redValue.value.toInt(),
      greenValue.value.toInt(),
      blueValue.value.toInt(),
      1.0,
    );
    print("color >>>>>>>>>>>>>>>>>");
    print(colorToHex(selectedPolygonColor.value));
  }

  String colorToHex(Color color, {bool includeAlpha = false, bool leadingHashSign = true}) {
    String alpha = includeAlpha ? color.alpha.toRadixString(16).padLeft(2, '0') : '';
    String red = color.red.toRadixString(16).padLeft(2, '0');
    String green = color.green.toRadixString(16).padLeft(2, '0');
    String blue = color.blue.toRadixString(16).padLeft(2, '0');

    return '${leadingHashSign ? '#' : ''}${(alpha + red + green + blue).toUpperCase()}';
  }

  void updateColorFromHex(String hex) {
    try {
      String cleanHex = hex.replaceAll('#', '');
      if (cleanHex.length == 6) {
        int colorValue = int.parse(cleanHex, radix: 16);
        Color color = Color(0xFF000000 + colorValue);
        selectedPolygonColor.value = color;
        print("color >>>>>>>>>>>>>>>>>");
        print(colorToHex(color));
        // Update RGB sliders
        redValue.value = color.red.toDouble();
        greenValue.value = color.green.toDouble();
        blueValue.value = color.blue.toDouble();
      }
    } catch (_) {
      // Invalid hex format
    }
  }

  String get hexColor {
    return '#${selectedPolygonColor.value.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  void addGeofence(String name, List<gmaps.LatLng> coordinates) {
    if (polygonPoints.isEmpty) {
      Get.snackbar(
        'Error',
        'No polygon points selected',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    } else if (nameController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'No name selected',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    print(">>>>>>>Save data");
    print(nameController.text);
    print(colorToHex(selectedPolygonColor.value));
    print(coordinates);
    // final geofence = Geofence(id: DateTime.now().millisecondsSinceEpoch.toString(), name: name, coordinates: coordinates, color: selectedPolygonColor.value, date: DateTime.now());
    // geofenceList.add(geofence);
    var latlng = [];
    coordinates.forEach(
      (element) => latlng.add({"lat": element.latitude, "lng": element.longitude}),
    );
    final requestBody = {
      {
        "name": nameController.text.trim(),
        "active": true,
        "device_id": 0,
        "group_id": 0,
        "type": type,
        "polygon": latlng,
        "radius": 0,
        "center": {"lat": 0, "lng": 0},
        "polygon_color": colorToHex(selectedPolygonColor.value),
        "speed_limit": 0
      }
    };

    print(">>>>>>>>>>>>>>>>>>>>>>>>");
    print(requestBody);
    // final response = await _apiClient.sendGPRSCommand("en", token, requestBody);

    polygonPoints.value.clear();
    nameController.text = '';
    Get.snackbar(
      'Success',
      'Geofence "$name" added successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
    Get.back();
  }

  void removeGeofence(String id) {
    geofenceList.removeWhere((geofence) => geofence.id == id);
  }

  void updateSelectedColor(Color color) {
    selectedPolygonColor.value = color;
    redValue.value = color.red.toDouble();
    greenValue.value = color.green.toDouble();
    blueValue.value = color.blue.toDouble();
  }

  void clearAllGeofences() {
    geofenceList.clear();
  }

  // Google Map events
  void onMapCreated(gmaps.GoogleMapController controller) {
    mapController = controller;
  }

  void onMapTapped(gmaps.LatLng position) {
    if (isPolygonMode.value) {
      addPolygonPoint(position);
    }
  }

  void addPolygonPoint(gmaps.LatLng point) {
    polygonPoints.add(point);
    // Add marker for the point
    String markerId = 'marker_${polygonPoints.length}';
    markers.add(
      gmaps.Marker(
        markerId: gmaps.MarkerId(markerId),
        position: point,
        icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
          gmaps.BitmapDescriptor.hueGreen,
        ),
        infoWindow: gmaps.InfoWindow(
          title: 'Point ${polygonPoints.length}',
          snippet: '${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}',
        ),
      ),
    );

    if (polygonPoints.length >= 3) {
      updatePolygon();
    }
  }

  void updatePolygon() {
    polygons.clear();
    if (polygonPoints.length >= 3) {
      polygons.add(
        gmaps.Polygon(
          polygonId: const gmaps.PolygonId('selected_area'),
          points: polygonPoints.toList(),
          strokeColor: selectedPolygonColor.value,
          strokeWidth: 3,
          fillColor: selectedPolygonColor.value.withOpacity(0.3),
        ),
      );
    }
  }

  void clearPolygon() {
    polygonPoints.clear();
    polygons.clear();
    markers.clear();
  }

  void togglePolygonMode(bool value) {
    isPolygonMode.value = value;
    isPolygonMode.value = !isPolygonMode.value;
    if (!isPolygonMode.value) {
      // Optionally clear polygon when exiting mode
      // clearPolygon();
    }
  }

  double calculateArea() {
    if (polygonPoints.length < 3) return 0.0;

    double area = 0.0;
    int n = polygonPoints.length;
    List<gmaps.LatLng> points = polygonPoints.toList();

    for (int i = 0; i < n; i++) {
      int j = (i + 1) % n;
      area += points[i].latitude * points[j].longitude;
      area -= points[j].latitude * points[i].longitude;
    }

    return (area.abs() / 2.0) * 111000 * 111000; // rough sqm conversion
  }

  void savePolygon() {
    if (polygonPoints.isEmpty) {
      Get.snackbar(
        'Error',
        'No polygon points selected',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    Get.back();
    Get.snackbar(
      'Success',
      'Polygon saved with ${polygonPoints.length} points',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void saveAlert() {
    if (validate()) {
      Get.snackbar("Success", "Alert saved successfully!", snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<String> _getValidToken() async {
    final token = await SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }

  void _handleError(dynamic error) {
    errorMessage.value = error.toString();
    SnackBarHelper.showSnackbar(title: 'Error', message: error.toString());
  }
}

// Model for geofence
class Geofence {
  final String id;
  final String name;
  final List<gmaps.LatLng> coordinates;
  final Color color;
  final date;

  Geofence({
    required this.id,
    required this.name,
    required this.coordinates,
    required this.color,
    this.date,
  });
}
