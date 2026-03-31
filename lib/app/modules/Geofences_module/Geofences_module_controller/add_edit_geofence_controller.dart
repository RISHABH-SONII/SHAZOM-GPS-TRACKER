import 'dart:async';
import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../data_models/get_geofence_list_model/get_geofence_list_model.dart';
import '../../../networking/api_client.dart';
import '../../../utils/SharedPrefHelper.dart';

class AddEditGeofenceController extends GetxController {
  // ── Mode ──────────────────────────────────────────────────────────────────
  final RxBool isEditMode = false.obs;
  Geofence? existingGeofence;

  // ── Form ──────────────────────────────────────────────────────────────────
  final nameController = TextEditingController();
  final radiusTextController = TextEditingController();
  final nameError = ''.obs;
  final RxBool isSaving = false.obs;

  // ── Shape toggle (false = circle, true = polygon) ─────────────────────────
  final RxBool isPolygonMode = false.obs;

  // ── Color ─────────────────────────────────────────────────────────────────
  final Rx<Color> selectedColor = const Color(0xFFFF9800).obs;
  final RxDouble redValue = 255.0.obs;
  final RxDouble greenValue = 152.0.obs;
  final RxDouble blueValue = 0.0.obs;
  final hexController = TextEditingController();

  // ── Map ───────────────────────────────────────────────────────────────────
  GoogleMapController? mapController;
  final Rx<CameraPosition> cameraPosition = const CameraPosition(
    target: LatLng(20.5937, 78.9629),
    zoom: 15,
  ).obs;

  // ── Circle ────────────────────────────────────────────────────────────────
  final RxDouble circleRadius = 150.0.obs;
  final Rx<LatLng?> circleCenter = Rx<LatLng?>(null);
  final RxSet<Circle> circles = <Circle>{}.obs;

  // ── Polygon ───────────────────────────────────────────────────────────────
  final polygonPoints = <LatLng>[].obs;
  final RxSet<Polygon> polygons = <Polygon>{}.obs;
  final RxSet<Marker> markers = <Marker>{}.obs;

  // ── Initial position (from args or existing geofence) ────────────────────
  double _initLat = 20.5937;
  double _initLng = 78.6569;

  final ApiClient _apiClient = ApiClient();

  // ── Lifecycle ─────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>;
    isEditMode.value = args['isEdit'] == true;

    if (isEditMode.value) {
      existingGeofence = args['geofence'] as Geofence;
      _populateFromExisting();
    } else {
      _initLat = (args['lat'] as double?) ?? 20.5937;
      _initLng = (args['lng'] as double?) ?? 78.6569;
      _setInitialCamera(_initLat, _initLng);
      _placeCircle(LatLng(_initLat, _initLng));
    }

    radiusTextController.text = circleRadius.value.toInt().toString();
    hexController.text = _colorToHex(selectedColor.value);
  }

  @override
  void onClose() {
    nameController.dispose();
    radiusTextController.dispose();
    hexController.dispose();
    mapController = null;
    super.onClose();
  }

  // ── Populate fields when editing ──────────────────────────────────────────
  void _populateFromExisting() {
    final g = existingGeofence!;
    nameController.text = g.name ?? '';
    isPolygonMode.value = (g.type ?? 'polygon') == 'polygon';

    if (g.polygonColor != null && g.polygonColor!.isNotEmpty) {
      updateColorFromHex(g.polygonColor!.replaceAll('#', ''));
    }

    if (!isPolygonMode.value) {
      // circle
      final lat = (g.center?.lat ?? 0).toDouble();
      final lng = (g.center?.lng ?? 0).toDouble();
      final center = (lat == 0 && lng == 0)
          ? const LatLng(20.5937, 78.9629)
          : LatLng(lat, lng);
      circleRadius.value = (g.radius ?? 150).toDouble();
      radiusTextController.text = circleRadius.value.toInt().toString();
      _initLat = center.latitude;
      _initLng = center.longitude;
      _setInitialCamera(_initLat, _initLng);
      _placeCircle(center);
    } else {
      // polygon
      try {
        final decoded = jsonDecode(g.coordinates ?? '[]') as List;
        for (final pt in decoded) {
          _addPolygonPoint(LatLng(
            double.parse(pt['lat'].toString()),
            double.parse(pt['lng'].toString()),
          ));
        }
        if (decoded.isNotEmpty) {
          _initLat = double.parse(decoded[0]['lat'].toString());
          _initLng = double.parse(decoded[0]['lng'].toString());
          _setInitialCamera(_initLat, _initLng);
        }
      } catch (_) {}
    }
  }

  // ── Camera helpers ────────────────────────────────────────────────────────
  void _setInitialCamera(double lat, double lng) {
    cameraPosition.value = CameraPosition(
      target: LatLng(lat, lng),
      zoom: 15,
    );
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  // ── Map tap ───────────────────────────────────────────────────────────────
  void onMapTapped(LatLng pos) {
    if (isPolygonMode.value) {
      _addPolygonPoint(pos);
    } else {
      // move circle center to tapped location
      _placeCircle(pos);
    }
  }

  // ── Circle ────────────────────────────────────────────────────────────────
  void _placeCircle(LatLng center) {
    circleCenter.value = center;
    _rebuildCircle();
  }

  void _rebuildCircle() {
    if (circleCenter.value == null) return;
    circles
      ..clear()
      ..add(Circle(
        circleId: const CircleId('geofence_circle'),
        center: circleCenter.value!,
        radius: circleRadius.value,
        strokeColor: selectedColor.value,
        strokeWidth: 2,
        fillColor: selectedColor.value.withValues(alpha: 0.2),
      ));
  }

  void updateRadiusFromSlider(double value) {
    circleRadius.value = value;
    radiusTextController.text = value.toInt().toString();
    _rebuildCircle();
  }

  void updateRadiusFromText(String text) {
    final parsed = double.tryParse(text);
    if (parsed != null && parsed >= 50 && parsed <= 50000) {
      circleRadius.value = parsed;
      _rebuildCircle();
    }
  }

  // ── Polygon ───────────────────────────────────────────────────────────────
  void _addPolygonPoint(LatLng point) {
    polygonPoints.add(point);
    markers.add(Marker(
      markerId: MarkerId('poly_pt_${polygonPoints.length}'),
      position: point,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: InfoWindow(title: 'Point ${polygonPoints.length}'),
    ));
    _rebuildPolygon();
  }

  void undoLastPoint() {
    if (polygonPoints.isEmpty) return;
    final removedIndex = polygonPoints.length;
    polygonPoints.removeLast();
    markers.removeWhere(
        (m) => m.markerId.value == 'poly_pt_$removedIndex');
    _rebuildPolygon();
  }

  void clearPolygon() {
    polygonPoints.clear();
    polygons.clear();
    markers.clear();
  }

  void _rebuildPolygon() {
    if (polygonPoints.length < 3) {
      polygons.clear();
      return;
    }
    polygons
      ..clear()
      ..add(Polygon(
        polygonId: const PolygonId('geofence_polygon'),
        points: polygonPoints.toList(),
        strokeColor: selectedColor.value,
        strokeWidth: 3,
        fillColor: selectedColor.value.withValues(alpha: 0.2),
      ));
  }

  // ── Mode toggle ───────────────────────────────────────────────────────────
  void toggleMode(bool polygonMode) {
    isPolygonMode.value = polygonMode;
    if (!polygonMode) {
      // switched to circle: clear polygon, restore/init circle
      clearPolygon();
      final center = circleCenter.value ?? LatLng(_initLat, _initLng);
      _placeCircle(center);
    } else {
      // switched to polygon: clear circle
      circles.clear();
    }
  }

  // ── Color ─────────────────────────────────────────────────────────────────
  void updateRedValue(double v) {
    redValue.value = v;
    _syncColorFromRGB();
  }

  void updateGreenValue(double v) {
    greenValue.value = v;
    _syncColorFromRGB();
  }

  void updateBlueValue(double v) {
    blueValue.value = v;
    _syncColorFromRGB();
  }

  void _syncColorFromRGB() {
    selectedColor.value = Color.fromRGBO(
      redValue.value.toInt(),
      greenValue.value.toInt(),
      blueValue.value.toInt(),
      1.0,
    );
    hexController.text = _colorToHex(selectedColor.value);
    _rebuildCircle();
    _rebuildPolygon();
  }

  void updateColorFromHex(String hex) {
    try {
      final clean = hex.replaceAll('#', '');
      if (clean.length == 6) {
        final color = Color(int.parse('FF$clean', radix: 16));
        selectedColor.value = color;
        redValue.value = (color.r * 255.0).round().clamp(0, 255).toDouble();
        greenValue.value = (color.g * 255.0).round().clamp(0, 255).toDouble();
        blueValue.value = (color.b * 255.0).round().clamp(0, 255).toDouble();
        _rebuildCircle();
        _rebuildPolygon();
      }
    } catch (_) {}
  }

  String _colorToHex(Color color) {
    final r = (color.r * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    return '#${(r + g + b).toUpperCase()}';
  }

  // ── Save ──────────────────────────────────────────────────────────────────
  Future<void> save() async {
    // Validate name
    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Name is required';
      return;
    }
    nameError.value = '';

    // Validate shape
    if (isPolygonMode.value && polygonPoints.length < 3) {
      _showToast('Draw at least 3 points for a polygon', isError: true);
      return;
    }
    if (!isPolygonMode.value && circleCenter.value == null) {
      _showToast('Tap the map to place the circle center', isError: true);
      return;
    }

    final token = SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      _showToast('Session expired. Please login again.', isError: true);
      return;
    }

    final body = <String, dynamic>{
      'name': nameController.text.trim(),
      'active': true,
      'type': isPolygonMode.value ? 'polygon' : 'circle',
      'polygon_color': _colorToHex(selectedColor.value),
      'speed_limit': 0,
      'group_id': 0,
    };

    if (isPolygonMode.value) {
      body['polygon'] = polygonPoints
          .map((e) => {'lat': e.latitude, 'lng': e.longitude})
          .toList();
      body['radius'] = 0;
      body['center'] = {'lat': 0, 'lng': 0};
    } else {
      body['polygon'] = [];
      body['radius'] = circleRadius.value.toInt();
      body['center'] = {
        'lat': circleCenter.value!.latitude,
        'lng': circleCenter.value!.longitude,
      };
    }

    try {
      isSaving.value = true;
      if (isEditMode.value && existingGeofence?.id != null) {
        body['id'] = existingGeofence!.id;
        await _apiClient.editGeofence('en', token, body);
        _showToast('Geofence updated successfully');
      } else {
        await _apiClient.addGeofence('en', token, body);
        _showToast('Geofence added successfully');
      }
      Get.back(result: true);
    } catch (e) {
      _showToast('Failed to save geofence. Please try again.', isError: true);
    } finally {
      isSaving.value = false;
    }
  }

  // ── Toast helper ──────────────────────────────────────────────────────────
  void _showToast(String message, {bool isError = false}) {
    BotToast.showText(
      text: message,
      contentColor: isError ? Colors.red : Colors.green,
      textStyle: const TextStyle(color: Colors.white, fontSize: 14),
      duration: const Duration(seconds: 2),
    );
  }
}
