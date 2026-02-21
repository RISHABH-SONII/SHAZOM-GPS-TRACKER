import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shazomgps/app/data_models/latestDevice/get_device_latest_model.dart'
as latestUpdate;
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart'
as vehicleResponse;
import 'package:shazomgps/app/modules/track_vehicle_module/components/fromAssetImage.dart'; // bitmapFromAsset(...)
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/networking/dio_interceptor.dart';
import 'package:shazomgps/app/routes/app_pages.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';
import 'package:geolocator/geolocator.dart';

class AddGeofenceController extends GetxController {

// ---------- GEOFENCE ----------
  final RxBool geofenceEnabled = false.obs;
  final Rx<LatLng?> geofenceCenter = Rx<LatLng?>(null);
  final RxDouble geofenceRadius = 150.0.obs; // meters

  final RxSet<Circle> geofenceCircles = <Circle>{}.obs;
  final RxBool isInsideGeofence = false.obs;

  final RxInt currentVehicleIndex = 0.obs;
  List<vehicleResponse.Items> _navVehicles = [];


  // ---------- lifecycle & network ----------
  Timer? _timer;
  final ApiClient _apiClient = ApiClient();
  bool _isFetching = false; // prevent overlapping fetches

  // ---------- map ----------
  GoogleMapController? mapController;
  bool _programmaticMove = false;

  final Rx<MapType> mapType = MapType.normal.obs;
  final RxBool trafficEnabled = false.obs;
  final RxDouble zoomLevel = 17.0.obs;

  // follow mode
  final isFollowing = true.obs;

  void stopFollowing() => isFollowing.value = false;

  // throttle camera animation
  LatLng? _lastAnimatedTarget;
  double? _lastAnimatedBearing;
  DateTime? _lastCamAt;

  // ---------- UI state ----------
  vehicleResponse.Items? vehicleItem;
  String? groupName;
  latestUpdate.Items? latestUpdateModel;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  // ---------- vehicle info ----------
  final vehicleName = ''.obs;
  final odoMeterValue = 0.obs;
  final currentSpeed = 0.0.obs;
  final distanceTraveled = 0.0.obs;
  final engineStatus = false.obs;



  // ---------- location & status ----------
  final currentAddress = ''.obs;
  final deviceTime = ''.obs;
  final serverTime = ''.obs;
  final vehicleStatus = <String, String>{}.obs;

  // ---------- map overlays ----------
  final Rx<LatLng?> currentLocation = Rx<LatLng?>(null);
  final RxSet<Marker> markers = <Marker>{}.obs;
  final RxSet<Polyline> polylines = <Polyline>{}.obs;

  // ---------- misc UI (if you wire them) ----------
  final actionButtons = <Map<String, dynamic>>[].obs;

  // final bottomNavItems = <Map<String, dynamic>>[].obs;
  final statusIndicators = <Map<String, dynamic>>[].obs;
  final optionContainer = <Map<String, dynamic>>[].obs;



  // late final Rx<CameraPosition> cameraPosition;
  final Rx<CameraPosition> cameraPosition = const CameraPosition(
    target: LatLng(20.5937, 78.9629), // India centroid as a harmless default
    zoom: 17,
  ).obs;
  // --------------- init ---------------
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    loadData(args);
  }

  void changeVehicle(int delta) async {
    if (delta == 1) {
      debugPrint("Down pressed");
    }
    if (delta == -1) {
      debugPrint("Up pressed");
    }
    if (_navVehicles.isEmpty) {
      SnackBarHelper.showSnackbar(
        title: 'No list',
        message: 'Vehicle list not available for switching.',
      );
      return;
    }

    final current = currentVehicleIndex.value;
    final next = current + delta;

    if (next < 0 || next >= _navVehicles.length) {
      // edge behavior: stop at first/last
      SnackBarHelper.showSnackbar(
        title: 'End of list',
        message: delta < 0 ? 'No previous vehicle.' : 'No next vehicle.',
      );
      return;
    }
    // stop previous polling
    _timer?.cancel();
    _timer = null;

    // update current selection
    currentVehicleIndex.value = next;
    vehicleItem = _navVehicles[next];
    await SharedPrefHelper.cacheVehicleDataForTracking(vehicleItem!);

    final id = vehicleItem!.id!;
    final lat = vehicleItem!.deviceData?.traccar?.lastValidLatitude ??
        vehicleItem!.deviceData?.lastValidLatitude ??
        vehicleItem!.lat;
    final lng = vehicleItem!.deviceData?.traccar?.lastValidLongitude ??
        vehicleItem!.deviceData?.lastValidLongitude ??
        vehicleItem!.lng;

    // derive the "status group" from iconColor (because list contains mixed types)
    final cat = _getCategoryByColorName(vehicleItem!.iconColor ?? "grey");
    groupName = cat;

    // show cached instantly (marker/polyline color comes from groupName in updateFromLastRecord)
    await _loadCachedData(id, cat);

    // start polling only for Running
    if (cat == "Running") {
      _fetchLoop(id, cat);
      _timer = Timer.periodic(
          const Duration(seconds: 2), (_) => _fetchLoop(id, cat));
    }
    // ✅ small delay so UI feels smooth after map move
    await Future.delayed(const Duration(milliseconds: 2000));
  }

  Future<void> loadData(Map<String, dynamic>? args) async {
    // nav list
    final nav = args?["allVehicles"];
    if (nav is List) {
      _navVehicles = nav.cast<vehicleResponse.Items>();
    }
    vehicleItem = args?["vehicle"] as vehicleResponse.Items?;
    groupName = args?["groupName"];

    // compute current index
    if (_navVehicles.isNotEmpty && vehicleItem?.id != null) {
      final idx = _navVehicles.indexWhere((e) => e.id == vehicleItem!.id);
      currentVehicleIndex.value = idx >= 0 ? idx : 0;
    }

    if (vehicleItem != null) {
      final double? lat = vehicleItem!.lat;
      final double? lng = vehicleItem!.lng;

      if (lat != null && lng != null && lat.isFinite && lng.isFinite) {
        cameraPosition.value = CameraPosition(
          target: LatLng(lat, lng),
          zoom: 17,
        );
      } else {
        cameraPosition.value = const CameraPosition(
          target: LatLng(20.5937, 78.9629),
          zoom: 17,
        );
      }
      final id = vehicleItem!.id!;
      if (groupName == "Running") {
        _fetchLoop(id, groupName!);
        _timer = Timer.periodic(
            const Duration(seconds: 2), (_) => _fetchLoop(id, groupName!));
      } else if (groupName == "All") {
        final iconColor = vehicleItem!.iconColor;
        final filteredGroupNameByIconColor =
        _getCategoryByColorName(iconColor!);
        if (filteredGroupNameByIconColor == "Running") {
          _loadCachedData(id, filteredGroupNameByIconColor);
          _fetchLoop(id, filteredGroupNameByIconColor);
          _timer = Timer.periodic(
            const Duration(seconds: 2),
                (_) => _fetchLoop(id, filteredGroupNameByIconColor),
          );
        } else {
          _loadCachedData(id, filteredGroupNameByIconColor);
        }
      } else {
        _loadCachedData(id, groupName!);
      }
    }
  }

  void onCameraMoveStartedHandler() {
    // stop following only for USER gestures, not for our zoom/recenter
    if (!_programmaticMove) {
      stopFollowing();
    }
  }

  Future<void> _animate(CameraUpdate update) async {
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

  Future<void> zoomIn() async => _animate(CameraUpdate.zoomIn());

  Future<void> zoomOut() async => _animate(CameraUpdate.zoomOut());

// "Direction" button (inside app): just recenter + follow
  Future<void> directionFollow() async {
    await recenterOnCurrent(); // sets isFollowing = true and animates to currentLocation
  }

  String _getCategoryByColorName(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'green':
        return "Running";
      case 'yellow':
        return "Idle";
      case 'red':
        return "Offline";
      case 'blue':
        return "Engine On";
      case 'black':
        return "Blocked";
      default:
        return "Blocked";
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    mapController = null; // release reference
    super.onClose();
  }

  // --------------- API ---------------
  Future<String> _getValidToken() async {
    final token = await SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }



  Future<void> _loadCachedData(int vehicleId, String groupName) async {
    final cached = await SharedPrefHelper.getLatestItemForDevice(vehicleId);
    if (cached != null) {
      await _updateVehicleData(
          cached, /*updateFromLastRecord*/ true, groupName);
    } else {
      // nothing to show—optional: clear map / show message
      markers.clear();
      polylines.clear();
      SnackBarHelper.showSnackbar(
          title: 'No data', message: 'No recent data for this vehicle yet.');
    }
  }

  Future<void> _fetchLoop(int vehicleId, String groupName) async {
    if (_isFetching) return; // guard
    _isFetching = true;
    try {
      _setLoadingState(true);
      final token = await _getValidToken();

      final response =
      await _apiClient.getLatestDevices("en", token, vehicleId);
      if (response.items != null && response.items!.isNotEmpty) {
        final latest = response.items!.firstWhere(
              (it) => it.id == vehicleId,
          orElse: () => response.items!.first,
        );
        await _updateVehicleData(latest, false, groupName);
        await SharedPrefHelper.saveLatestItemForDevice(vehicleId, latest);
      }
    } on DioException catch (e) {
      // Handle connectivity errors silently to avoid repeated snackbars
      var errorMessage = DioInterceptor.getCustomErrorMessage(e);
      debugPrint('TrackController: API Error - $errorMessage');

      // Only show snackbar for non-connectivity errors
      if (!errorMessage.toLowerCase().contains('network') &&
          !errorMessage.toLowerCase().contains('connection')) {
        DioInterceptor.handleApiError(e);
      }

      errorMessage = errorMessage;
      final cached = await SharedPrefHelper.getLatestItemForDevice(vehicleId);
      if (cached != null) {
        await _updateVehicleData(cached, true, groupName);
      }
    } on TimeoutException {
      SnackBarHelper.showSnackbar(
          title: 'Timeout', message: 'Request took too long');
      final cached = await SharedPrefHelper.getLatestItemForDevice(vehicleId);
      if (cached != null) {
        await _updateVehicleData(cached, true, groupName);
      }
    } catch (e) {
      _handleError(e);
    } finally {
      _setLoadingState(false);
      _isFetching = false;
    }
  }

  // --------------- data -> UI ---------------


  Future<void> _updateVehicleData(
      latestUpdate.Items d, bool updateFromLastRecord, String groupName) async {
    if (d == null) return;
    latestUpdateModel = d;
    vehicleName.value = d.deviceData?.name ?? '';

    // sensors (safe)
    List<dynamic> sensorsList = [];
    if (d.sensors is String && (d.sensors as String).isNotEmpty) {
      try {
        sensorsList = jsonDecode(d.sensors as String);
      } catch (_) {}
    }


    // numeric fields
    currentSpeed.value =
        (updateFromLastRecord ? 0.0 : d.speed?.toDouble()) ?? 0.0;
    distanceTraveled.value = d.totalDistance ?? 0.0;
    engineStatus.value =
        (updateFromLastRecord ? false : d.engineStatus) ?? false;

    // times
    deviceTime.value = d.deviceData?.traccar?.deviceTime ?? '';
    serverTime.value = d.deviceData?.traccar?.serverTime ?? '';



    // address (reverse geo only if we have top-level lat/lng)
    if (d.lat != null && d.lng != null) {
      currentAddress.value = await getAddressFromLatLng(d.lat!, d.lng!);
    } else {
      currentAddress.value = d.address ?? '';
    }

    vehicleStatus.assignAll({
      'Running': d.engineStatus == true ? 'Active' : '00:00:00 Hrs',
      'Stop': '00:00:00 Hrs',
      'Idle': '00:00:00 Hrs',
      'Inactive': '00:00:00 Hrs',
    });

    // determine current point
    final lastLat = d.deviceData?.traccar?.lastValidLatitude ??
        d.deviceData?.lastValidLatitude ??
        d.lat ??
        0.0;
    final lastLng = d.deviceData?.traccar?.lastValidLongitude ??
        d.deviceData?.lastValidLongitude ??
        d.lng ??
        0.0;

    final newLocation = LatLng(lastLat, lastLng);
    currentLocation.value = newLocation;
    if (geofenceEnabled.value) {
      checkGeofenceStatus();
    }

    // ---- Tail polyline points ----
    final tailPoints = _extractTailPoints(d);

    // ---- Marker rotation from course ----
    final rotationDeg = (d.course?.toDouble() ??
        d.deviceData?.traccar?.course?.toDouble() ??
        0.0)
        .clamp(0.0, 360.0);

    // ---- Marker (custom arrow) ----
    markers.removeWhere((m) => m.markerId.value == 'current_location');

    final assetPath = _arrowAssetFor(
        updateFromLastRecord ? getColor(groupName) : d.iconColor,
        engineOn: d.engineStatus == true);
    final arrowIcon = await bitmapFromAsset(assetPath,
        targetWidth: 52); // your helper (cached internally)

    markers.add(
      Marker(
        markerId: const MarkerId('current_location'),
        position: newLocation,
        infoWindow: InfoWindow(title: d.name ?? 'Vehicle'),
        rotation: rotationDeg,
        flat: true,
        anchor: const Offset(0.5, 0.5),
        icon: arrowIcon,
      ),
    );

    // ---- Polyline (fallback to 2-point tiny segment) ----
    final polyId = PolylineId('route_${d.id}');
    final polyColor = (() {
      final hex = d.deviceData?.tailColor;
      if (hex != null && hex.isNotEmpty) {
        try {
          return _colorFromHex(hex);
        } catch (_) {}
      }
      return const Color(0x8033CC33); // subtle green with alpha
    })();

    final points = tailPoints.length >= 2
        ? tailPoints
        : <LatLng>[
      LatLng(lastLat, lastLng),
      LatLng(lastLat + 0.0006, lastLng + 0.0006)
    ];

    polylines.value = {
      Polyline(
        polylineId: polyId,
        points: points,
        width: 5,
        color: polyColor,
        geodesic: true,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        jointType: JointType.round,
      ),
    };

    // camera follow (throttled)
    if (mapController != null) {
      await _smartAnimateTo(newLocation, rotationDeg);
    }
  }

  String getColor(String groupName) {
    switch (groupName) {
      case "Running":
        return "green";
      case "Idle":
        return "yellow";
      case "Offline":
        return "red";
      case "Engine On":
        return "blue";
      case "Blocked":
        return "grey";
      default:
        return "gray";
    }
  }

  // ------------Map Settings-----------
// ===== Map options tray state =====
  final RxBool showMapOptions = false.obs;

// visual selection
  final RxString activeOverlay = ''.obs; // '', 'Tail', 'POI', 'GeoFence'

// optional overlay toggles
  final RxBool showTail = true.obs;
  final RxBool showPOI = false.obs;
  final RxBool showGeofence = false.obs;

// cards: first row are map types, second row are overlays
  final List<Map<String, dynamic>> mapOptionCards = [
    {
      'label': 'Normal',
      'kind': 'type',
      'value': MapType.normal,
      'thumb': 'assets/images/normalMapType.png'
    },
    {
      'label': 'Hybrid',
      'kind': 'type',
      'value': MapType.hybrid,
      'thumb': 'assets/images/hybridMapType.png'
    },
    {
      'label': 'Satellite',
      'kind': 'type',
      'value': MapType.satellite,
      'thumb': 'assets/images/satelliteMapType.png'
    },
    {
      'label': 'Terrain',
      'kind': 'type',
      'value': MapType.terrain,
      'thumb': 'assets/images/terrainMapType.png'
    },
  ];

  void openCloseMapOptions() => showMapOptions.toggle();
  void switchMapType() =>
      onMapOptionTap(mapOptionCards[mapType.value == MapType.normal ? 1 : 0]);

  void toggleTraffic() {
    trafficEnabled.value = !trafficEnabled.value;
  }

  void onMapOptionTap(Map<String, dynamic> card) {
    final kind = card['kind'] as String;
    if (kind == 'type') {
      final MapType t = card['value'] as MapType;
      mapType.value = t;
      showMapOptions.value = false;
      return;
    } else {
      final String v = card['value'] as String;
      // single-select overlay (like screenshot). Toggle if tapped again.
      if (activeOverlay.value == v) {
        activeOverlay.value = '';
      } else {
        activeOverlay.value = v;
      }
      // wire individual toggles
      showTail.value = activeOverlay.value == 'Tail';
      showPOI.value = activeOverlay.value == 'POI';
      showGeofence.value = activeOverlay.value == 'GeoFence';
      _applyOverlayVisibility();
    }
  }

// Show/hide polylines / markers / fences depending on toggles.
// Adjust to your real overlay sources.
  void _applyOverlayVisibility() {
    // Tail polyline
    if (!showTail.value) {
      polylines.removeWhere((p) => p.polylineId.value.startsWith('route_'));
    } else if (latestUpdateModel != null) {
      // rebuild current tail (uses your existing logic)
      _updateVehicleData(latestUpdateModel!, true, getColor(groupName!));
    }

    // POIs (example: keep markerId prefix 'poi_')
    if (!showPOI.value) {
      markers.removeWhere((m) => m.markerId.value.startsWith('poi_'));
    } else {
      // TODO: add/build POI markers here if you have a list
    }

    // Geofences (example: keep polylineId prefix 'fence_' or use Circles)
    if (!showGeofence.value) {
      polylines.removeWhere((p) => p.polylineId.value.startsWith('fence_'));
      // TODO: also clear Circles if you draw fences as circles
    } else {
      // TODO: draw geofences here
    }

    // notify
    markers.refresh();
    polylines.refresh();
  }

  // --------------- helpers ---------------

  Future<void> _smartAnimateTo(LatLng target, double bearing) async {
    // throttle: skip if tiny move and tiny rotation
    final now = DateTime.now();
    final lastAt = _lastCamAt;
    final movedMeters = _lastAnimatedTarget == null
        ? 9999
        : _haversineMeters(_lastAnimatedTarget!, target);
    final bearingDelta = ((_lastAnimatedBearing ?? 0) - bearing).abs();

    final zoom = zoomLevel.value.clamp(3.0, 20.0);

    if (movedMeters < 3 &&
        bearingDelta < 8 &&
        lastAt != null &&
        now.difference(lastAt) < const Duration(seconds: 1)) {
      return; // too small to animate
    }

    // final camPos =
    //     CameraPosition(target: target, zoom: zoom, bearing: bearing, tilt: 0);
    final camPos = CameraPosition(target: target, zoom: zoom);
    try {
      await mapController!
          .animateCamera(CameraUpdate.newCameraPosition(camPos));
      cameraPosition.value = camPos;
      _lastAnimatedTarget = target;
      _lastAnimatedBearing = bearing;
      _lastCamAt = now;
    } catch (_) {
      /* ignore transient map errors */
    }
  }

  // distance (meters)
  double _haversineMeters(LatLng a, LatLng b) {
    const R = 6371000.0;
    final dLat = _deg2rad(b.latitude - a.latitude);
    final dLon = _deg2rad(b.longitude - a.longitude);
    final lat1 = _deg2rad(a.latitude);
    final lat2 = _deg2rad(b.latitude);
    final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return 2 * R * math.asin(math.sqrt(h));
  }

  double _deg2rad(double d) => d * math.pi / 180.0;


  List<LatLng> _extractTailPoints(latestUpdate.Items d) {
    final List<LatLng> pts = [];
    final tailStr = d.tail;
    if (tailStr != null && tailStr.isNotEmpty) {
      try {
        final List arr = jsonDecode(tailStr);
        for (final e in arr) {
          final lat = double.tryParse(e['lat'].toString());
          final lng = double.tryParse(e['lng'].toString());
          if (lat != null && lng != null) pts.add(LatLng(lat, lng));
        }
      } catch (_) {}
    }
    if (pts.isEmpty) {
      final lp = d.deviceData?.traccar?.latestPositions ??
          d.deviceData?.latestPositions;
      if (lp != null && lp.isNotEmpty) {
        for (final pair in lp.split(';')) {
          final parts = pair.split('/');
          if (parts.length == 2) {
            final lat = double.tryParse(parts[0]);
            final lng = double.tryParse(parts[1]);
            if (lat != null && lng != null) pts.add(LatLng(lat, lng));
          }
        }
      }
    }
    return pts;
  }

  Color _colorFromHex(String hex) {
    final cleaned = hex.replaceAll('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  Future<String> getAddressFromLatLng(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        return [
          // p.name,
          p.street,
          p.subLocality,
          p.locality,
          p.subAdministrativeArea,
          p.administrativeArea,
          p.postalCode,
          p.country
        ].where((element) => element != null && element.isNotEmpty).join(', ');
      }
      return '';
    } catch (_) {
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

  // --------------- map callbacks ---------------
  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    final loc = currentLocation.value;
    if (loc != null) {
      controller.moveCamera(CameraUpdate.newCameraPosition(CameraPosition(
        target: loc,
        zoom: 17,
      )));
      _lastAnimatedTarget = loc;
      _lastAnimatedBearing = 0;
      _lastCamAt = DateTime.now();
    }
  }

  Future<void> recenterOnCurrent() async {
    isFollowing.value = true;
    final loc = currentLocation.value;
    if (mapController != null && loc != null) {
      await _smartAnimateTo(loc, _lastAnimatedBearing ?? 0);
    }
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


  //for geofence button
  void toggleGeofence() {
    if (currentLocation.value == null) return;
    geofenceEnabled.toggle();

    if (geofenceEnabled.value) {
      geofenceCenter.value = currentLocation.value;

      geofenceCircles.value = {
        Circle(
          circleId: const CircleId("vehicle_geofence"),
          center: geofenceCenter.value!,
          radius: geofenceRadius.value, // 👈 small radius
          strokeColor: Colors.blue,
          strokeWidth: 2,
          fillColor: Colors.blue.withOpacity(0.15), // 👈 Google Maps style
        )
      };

      //  THIS is what makes it look Google-like
      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          geofenceCenter.value!,
          17, //
        ),
      );
      checkGeofenceStatus();
    } else {
      geofenceCircles.clear();
    }
  }

  void checkGeofenceStatus() {
    if (geofenceCenter.value == null || currentLocation.value == null) return;

    final distance = Geolocator.distanceBetween(
      geofenceCenter.value!.latitude,
      geofenceCenter.value!.longitude,
      currentLocation.value!.latitude,
      currentLocation.value!.longitude,
    );

    final inside = distance <= geofenceRadius.value;

    if (inside != isInsideGeofence.value) {
      isInsideGeofence.value = inside;

      if (inside) {
        debugPrint("ENTERED geofence");
      } else {
        debugPrint("EXITED geofence");
      }
    }
  }
}

