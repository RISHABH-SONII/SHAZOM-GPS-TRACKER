import 'dart:async';
import 'dart:convert';
import 'package:bot_toast/bot_toast.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import '../../../data_models/get_geofence_list_model/get_geofence_list_model.dart'
    as geolist;
import '../../../data_models/vehicleList/vehicle_response_model.dart';
import '../../../networking/api_client.dart';
import '../../../networking/dio_interceptor.dart';
import '../../../utils/SharedPrefHelper.dart';
import '../../track_vehicle_module/components/fromAssetImage.dart';


class GeofencesModuleController extends GetxController {
// --- Vehicle info ---
  var vehicle;
  late double lat;
  late double lng;
  late int vehicleId;
  String? groupName;

  // ---------- map ----------
  gmaps.GoogleMapController? mapController;
  bool _programmaticMove = false;
  final Rx<gmaps.MapType> mapType = gmaps.MapType.normal.obs;
  final RxBool trafficEnabled = false.obs;
  gmaps.LatLng initialPosition = const gmaps.LatLng(20.5937, 78.9629);

  // --- Map overlays ---
  final RxSet<gmaps.Marker> markers = <gmaps.Marker>{}.obs;
  final RxSet<gmaps.Circle> vehicleGeofence = <gmaps.Circle>{}.obs;
  final polygonPoints = <gmaps.LatLng>[].obs;
  final polygons = <gmaps.Polygon>{}.obs;

  // late final Rx<CameraPosition> cameraPosition;
  final Rx<gmaps.CameraPosition> cameraPosition = const gmaps.CameraPosition(
    target: gmaps.LatLng(20.5937, 78.9629),
    // India centroid as a harmless default
    zoom: 17,
  ).obs;


  // --- State & flags ---
  final isLoading = false.obs;
  var isLoadingMap = false.obs;
  final errorMessage = ''.obs;
  final engineStatus = false.obs;
  final isFollowing = true.obs;
  final isPolygonMode = false.obs;

  // follow mode

  void stopFollowing() => isFollowing.value = false;


// --- Geofence / UI ---
  var geofenceList = <geolist.Geofence>[].obs;
  final vehicleIconColor = ''.obs;
  final nameError = ''.obs;
  String type = "polygon";

// --- Color / Hex ---
  var selectedPolygonColor = const Color(0xFFFF9800).obs;
  var redValue = 255.0.obs;
  var greenValue = 152.0.obs;
  var blueValue = 0.0.obs;
  final nameController = TextEditingController();
  final hexController = TextEditingController();

  // --- Timer / API ---
  Timer? _timer;
  final ApiClient _apiClient = ApiClient();
  var selectedDevice = Rxn<Items>();





// ------------------- Lifecycle -------------------
  @override
  void onInit() {
    super.onInit();


    //  Get arguments from More Page

    final args = Get.arguments;
    vehicleId = args['id'];
    lat = args['lat'] ?? 22.9734; // fallback if lat not passed
    lng = args['lng'] ?? 78.6569;
    vehicle = args['vehicle']; // this is the device passed via arguments
    groupName = args?['groupName'];
    debugPrint('GEOFENCE → groupName: $groupName');
    debugPrint('VehicleId: $vehicleId');
    debugPrint('Vehicle name: ${vehicle.name}');
    debugPrint('Latitude from args: $lat');
    debugPrint('Longitude from args: $lng');
    debugPrint('Vehicle from args: $vehicle'); // ✅ check vehicle argument

    // 2️⃣ Set initial position to last known location
    initialPosition = gmaps.LatLng(lat, lng);

    // 3️⃣ Start loading map
    isLoadingMap.value = true;
    // Live location fetch
    fetchLiveVehicleLocation();

    // Agar chaho timer se update bhi kar sakte ho
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      fetchLiveVehicleLocation();
    });

    // 4️⃣ Fetch geofence lis
    getGeofenceList();


    // 6️⃣ Initialize color pickers
    updateColorFromRGB();
  }
  @override
  void onClose() {
    _timer?.cancel();
    mapController = null; // release reference
    super.onClose();
  }
// ------------------- Map / Camera -------------------
  void onMapCreated(gmaps.GoogleMapController controller) {
    mapController = controller;
  }


  void onCameraMoveStartedHandler() {
    // stop following only for USER gestures, not for our zoom/recenter
    if (!_programmaticMove) {
      stopFollowing();
    }
  }


  Future<void> _animate(gmaps.CameraUpdate update) async {
    if (mapController == null) return;
    _programmaticMove = true;
    try {
      await mapController!.animateCamera(update);
    } catch (_) {
      // ignore
    } finally {
      // let the map finish its internal "move started" callbacks
      await Future.delayed(const Duration(milliseconds: 200));
      _programmaticMove = false;
    }
  }

  Future<void> zoomIn() async => _animate(gmaps.CameraUpdate.zoomIn());

  Future<void> zoomOut() async => _animate(gmaps.CameraUpdate.zoomOut());


// ------------------- Live Vehicle -------------------

  Future<void> fetchLiveVehicleLocation() async {
    try {
      final token = await _getValidToken();

      // API call to get latest vehicle data
      final response = await _apiClient.getLatestDevices("en", token, vehicleId);

      dynamic vehicleData;

      if (response.items != null && response.items!.isNotEmpty) {
        // Find the vehicle from response
        vehicleData = response.items!.firstWhere(
              (it) => it.id == vehicleId,
          orElse: () => response.items!.first,
        );


        // ✅ ENGINE STATUS FROM API
        final bool engineOn = vehicleData.engineStatus == true;
        engineStatus.value = engineOn;

        debugPrint(
          'ENGINE STATUS : ${engineOn ? "ON" : "OFF"}',
        );

        // ✅ ICON COLOR FROM API (MOST IMPORTANT)
        vehicleIconColor.value = vehicleData.iconColor ?? 'red';


      }

      // ---------- Fallback to last known location if API doesn't return live data ----------
      if (vehicleData == null) {
        // 1️⃣ Try loading from SharedPref
        final cached = await SharedPrefHelper.getLatestItemForDevice(vehicleId);
        if (cached != null) {
          vehicleData = cached;
        } else {
          // 2️⃣ Fallback to initial args
          vehicleData = {
            "lat": lat,
            "lng": lng,
            "name": vehicle?.name ?? "Vehicle",
          };
        }
      }

      _updateMapWithVehicle(vehicleData);
    } catch (e) {
      debugPrint("Error fetching live vehicle: $e");

      // fallback: last known location from SharedPref
      final cached = await SharedPrefHelper.getLatestItemForDevice(vehicleId);
      dynamic fallbackVehicle;
      if (cached != null) {
        fallbackVehicle = cached;
      } else {
        fallbackVehicle = {
          "lat": lat,
          "lng": lng,
          "name": vehicle?.name ?? "Vehicle",
        };
      }
      _updateMapWithVehicle(fallbackVehicle);
    }
  }
  Future<void> _updateMapWithVehicle(dynamic device) async {
    if (device == null) return;

    final lat = device.deviceData?.traccar?.lastValidLatitude ??
        device.deviceData?.lastValidLatitude ??
        device['lat'] ??
        device.lat ??
        initialPosition.latitude;

    final lng = device.deviceData?.traccar?.lastValidLongitude ??
        device.deviceData?.lastValidLongitude ??
        device['lng'] ??
        device.lng ??
        initialPosition.longitude;

    final position = gmaps.LatLng(lat, lng);
    initialPosition = position;

    // 🔹 Determine color: priority → live iconColor > cached iconColor > default grey
    String colorToUse = 'grey';
    if (device.iconColor != null && device.iconColor!.isNotEmpty) {
      colorToUse = device.iconColor!;
    } else {
      // try loading from cache
      final cached = await SharedPrefHelper.getLatestItemForDevice(vehicleId);
      if (cached != null && cached.iconColor != null && cached.iconColor!.isNotEmpty) {
        colorToUse = cached.iconColor!;
      }
    }

    final assetPath = _arrowAssetFor(
      colorToUse,
      engineOn: engineStatus.value,
    );

    final arrowIcon = await bitmapFromAsset(
      assetPath,
      targetWidth: 52,
    );

    markers.removeWhere((m) => m.markerId.value == 'vehicle');
    markers.add(
      gmaps.Marker(
        markerId: const gmaps.MarkerId('vehicle'),
        position: position,
        icon: arrowIcon,
        infoWindow: gmaps.InfoWindow(
          title: device.name ?? "Vehicle",
        ),
      ),
    );

    // ✅ Add circle geofence only in Circle mode
    if (!isPolygonMode.value) {
      _addVehicleGeofence(position, radius: 150);
    } else {
      vehicleGeofence.clear(); // remove circle in polygon mode
    }

    mapController?.animateCamera(
      gmaps.CameraUpdate.newLatLngZoom(position, 16),
    );

    debugPrint("Vehicle updated at: $lat, $lng with color $colorToUse");
  }
  void _addVehicleGeofence(gmaps.LatLng position, {double radius = 150}) {
    final circle = gmaps.Circle(
      circleId: const gmaps.CircleId('vehicle_geofence'),
      center: position,
      radius: radius,
      fillColor: selectedPolygonColor.value.withOpacity(0.3),
      strokeColor: selectedPolygonColor.value,
      strokeWidth: 3,
      visible: !isPolygonMode.value, // just hide when polygon mode
    );

    vehicleGeofence.clear();
    vehicleGeofence.add(circle);
  }

  // ------------------- Geofence -------------------
  Future<void> getGeofenceList() async {
    isLoading.value = false;
    try {
      final token = await _getValidToken();
      final response = await _apiClient.getGeoFencesList("en", token);

      geofenceList.clear();
      response.items?.geofences?.forEach((element) {
        geofenceList.add(element);
      });
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
      showToast(errorMessage.value, isError: true);
    } on TimeoutException {
      showToast('Request timed out', isError: true);
    } catch (e) {
      _handleError(e);
    } finally {
      isLoading.value = true;
    }
  }

  Future<void> addGeofence(String name, List<gmaps.LatLng> coordinates) async {
    if (polygonPoints.isEmpty) {
      showToast('No polygon points selected', isError: true);
      return;
    }

    if (nameController.text.isEmpty) {
      showToast('Name is required', isError: true);
      return;
    }

    var latlng = coordinates
        .map((e) => {"lat": e.latitude, "lng": e.longitude})
        .toList();

    Map<String, dynamic> requestBody = {
      "name": nameController.text.trim(),
      "active": true,
      "device_id": selectedDevice.value?.id.toString(),
      "group_id": 0,
      "type": type,
      "polygon": latlng,
      "radius": 0,
      "center": {"lat": 0, "lng": 0},
      "polygon_color": colorToHex(selectedPolygonColor.value),
      "speed_limit": 0
    };

    final token = await _getValidToken();
    final response = await _apiClient.addGeofence("en", token, requestBody);

    if (response["status"] == 1) {
      polygonPoints.clear();
      nameController.clear();
      Navigator.of(Get.context!).pop();

      showToast('Geofence added successfully');
      await getGeofenceList();
    } else {
      showToast('Failed to add geofence', isError: true);
    }
  }

  void removeGeofence(String id) {
    geofenceList.removeWhere((geofence) => geofence.id.toString() == id);
  }

  void clearAllGeofences() => geofenceList.clear();

  void geofenceDetails(geolist.Geofence item) {
    isLoadingMap.value = false;
    polygonPoints.clear();
    polygons.clear();
    markers.clear();

    final List<dynamic> decoded = jsonDecode(item.coordinates.toString());
    final List<Map<String, dynamic>> latLngList =
    decoded.map((e) => Map<String, dynamic>.from(e)).toList();

    latLngList.forEach(
            (pos) => addPolygonPoint(gmaps.LatLng(pos["lat"], pos["lng"])));

    initialPosition = gmaps.LatLng(
      double.parse(latLngList[0]["lat"].toString()),
      double.parse(latLngList[0]["lng"].toString()),
    );
    isLoadingMap.value = true;
  }

  // ------------------- Color -------------------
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
    hexController.text = colorToHex(selectedPolygonColor.value);
  }

  String colorToHex(Color color,
      {bool includeAlpha = false, bool leadingHashSign = true}) {
    String alpha =
    includeAlpha ? color.alpha.toRadixString(16).padLeft(2, '0') : '';
    String red = color.red.toRadixString(16).padLeft(2, '0');
    String green = color.green.toRadixString(16).padLeft(2, '0');
    String blue = color.blue.toRadixString(16).padLeft(2, '0');
    return '${leadingHashSign ? '#' : ''}${(alpha + red + green + blue)
        .toUpperCase()}';
  }

  void updateColorFromHex(String hex) {
    try {
      String cleanHex = hex.replaceAll('#', '');
      if (cleanHex.length == 6) {
        int colorValue = int.parse(cleanHex, radix: 16);
        Color color = Color(0xFF000000 + colorValue);
        selectedPolygonColor.value = color;
        redValue.value = color.red.toDouble();
        greenValue.value = color.green.toDouble();
        blueValue.value = color.blue.toDouble();
      }
    } catch (_) {}
  }

  String get hexColor =>
      '#${selectedPolygonColor.value.value
          .toRadixString(16)
          .substring(2)
          .toUpperCase()}';



  void updateSelectedColor(Color color) {
    selectedPolygonColor.value = color;
    redValue.value = color.red.toDouble();
    greenValue.value = color.green.toDouble();
    blueValue.value = color.blue.toDouble();
  }

// ------------------- Polygon / Drawing -------------------

  void onMapTapped(gmaps.LatLng position) {
    if (isPolygonMode.value) addPolygonPoint(position);
  }

  void addPolygonPoint(gmaps.LatLng point) async {
    polygonPoints.add(point);

    //add marker for the point
    String markerId = 'marker_${polygonPoints.length}';
    // Create a colored marker
    markers.add(
      gmaps.Marker(
        markerId: gmaps.MarkerId(markerId),
        position: point,
        icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
          gmaps.BitmapDescriptor.hueGreen,
        ),
        infoWindow: gmaps.InfoWindow(
          title: 'Point ${polygonPoints.length}',
          snippet: '${point.latitude.toStringAsFixed(4)},'
              ' ${point.longitude.toStringAsFixed(4)}',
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
      polygons.add(gmaps.Polygon(
        polygonId: const gmaps.PolygonId('selected_area'),
        points: polygonPoints.toList(),
        strokeColor: selectedPolygonColor.value,
        strokeWidth: 3,
        fillColor: selectedPolygonColor.value.withOpacity(0.3),
      ));
    }
  }

  void clearPolygon() {
    nameController.text = '';
    polygonPoints.clear();
    polygons.clear();
    markers.clear();
  }

  void togglePolygonMode(bool value) {
    isPolygonMode.value = value;
  }

  double calculateArea() {
    if (polygonPoints.length < 3) return 0.0;
    double area = 0.0;
    int n = polygonPoints.length;
    List<gmaps.LatLng> points = polygonPoints.toList();
    for (int i = 0; i < n; i++) {
      int j = (i + 1) % n;
      area += points[i].latitude * points[j].longitude -
          points[j].latitude * points[i].longitude;
    }
    return (area.abs() / 2.0) * 111000 * 111000;
  }

  void savePolygon() {
    if (polygonPoints.isEmpty) {
      showToast('No polygon points selected', isError: true);
      return;
    }
    Get.back();
    showToast('Polygon saved (${polygonPoints.length} points)');
  }


  // ------------------- API calls -------------------

  Future<String> _getValidToken() async {
    final token = SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }



  // ------------------- Validation /ALERTS -------------------
  bool validate() {
    bool isValid = true;
    if (nameController.text
        .trim()
        .isEmpty) {
      nameError.value = "Name is required";
      isValid = false;
    } else {
      nameError.value = '';
    }
    return isValid;
  }


  void saveAlert() {
    if (validate()) {
      showToast('Alert saved successfully');
    }
  }


  // ------------------- Helpers -------------------


  void _handleError(dynamic error) {
    errorMessage.value = error.toString();
    showToast(errorMessage.value, isError: true);
  }

  void showToast(String message, {bool isError = false}) {
    BotToast.showText(
      text: message,
      contentColor: isError ? Colors.red : Colors.green,
      textStyle: const TextStyle(
        color: Colors.white,
        fontSize: 14,
      ),
      duration: const Duration(seconds: 2),
    );
  }


  // --------------- assets ---------------

  String _arrowAssetFor(String? color, {required bool engineOn}) {
    if (engineOn) {
      return 'assets/images/vehicle/navigatorIcons/navigator_green.png';
    }

    if (color == null || color.isEmpty) {
      return 'assets/images/vehicle/navigatorIcons/navigator_grey.png';
    }

    final c = color.toLowerCase().replaceAll('#', '');

    // Named colors
    switch (c) {
      case 'green':
        return 'assets/images/vehicle/navigatorIcons/navigator_green.png';
      case 'red':
        return 'assets/images/vehicle/navigatorIcons/navigator_red.png';
      case 'blue':
        return 'assets/images/vehicle/navigatorIcons/navigator_blue.png';
      case 'yellow':
        return 'assets/images/vehicle/navigatorIcons/navigator_yellow.png';
      case 'grey':
        return 'assets/images/vehicle/navigatorIcons/navigator_grey.png';
      case 'gray':
        return 'assets/images/vehicle/navigatorIcons/navigator_grey.png';
    }

    // Hex color codes mapping
    switch (c) {
      case '33cc33': // bright green
      case '00ff00':
        return 'assets/images/vehicle/navigatorIcons/navigator_green.png';
      case 'ff0000':
      case 'cc0000':
        return 'assets/images/vehicle/navigatorIcons/navigator_red.png';
      case '0000ff':
      case '0066cc':
        return 'assets/images/vehicle/navigatorIcons/navigator_blue.png';
      case 'ffff00':
      case 'cccc00':
        return 'assets/images/vehicle/navigatorIcons/navigator_yellow.png';
      case '808080':
      case '999999':
      case 'cccccc':
        return 'assets/images/vehicle/navigatorIcons/navigator_grey.png';
    }

    // Default
    return 'assets/images/vehicle/navigatorIcons/navigator_grey.png';
  }



}
