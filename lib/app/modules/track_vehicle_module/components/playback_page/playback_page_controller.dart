import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'; // Add this for compute
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart'
    as vehicle_response;
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/networking/dio_interceptor.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

import '../../../../data_models/device_history/device_history_model.dart';

// Data classes for isolate communication
class ApiRequestData {
  final String token;
  final int deviceId;
  final String startDate;
  final String startTime;
  final String endDate;
  final String endTime;
  final bool snapToRoad;

  ApiRequestData({
    required this.token,
    required this.deviceId,
    required this.startDate,
    required this.startTime,
    required this.endDate,
    required this.endTime,
    required this.snapToRoad,
  });
}

class ProcessedPlaybackData {
  final List<Map<String, dynamic>> routePointsJson;
  final Map<String, dynamic>? rawHistoryData; // Add this line
  final String? error;

  ProcessedPlaybackData({
    required this.routePointsJson,
    this.rawHistoryData, // Add this line
    this.error,
  });
}

class HistoryListItem {
  final String id;
  final String date;
  final String time;
  final String duration;
  final String? distance;
  final String? averageSpeed;
  final String? maxSpeed;
  final String? keyDuration;
  final String address;
  final HistoryEventType eventType;
  final int status;
  final DateTime? parsedDateTime;
  final OuterItems? originalOuterItem;
  final String? message; // For event messages

  HistoryListItem({
    required this.id,
    required this.date,
    required this.time,
    required this.duration,
    this.distance,
    this.averageSpeed,
    this.maxSpeed,
    this.keyDuration,
    required this.address,
    required this.eventType,
    required this.status,
    this.parsedDateTime,
    this.originalOuterItem,
    this.message,
  });

  factory HistoryListItem.fromOuterItem(OuterItems outerItem, int index) {
    // Parse date and time from the show field
    final showTime = outerItem.show;
    final parts = showTime.split(' ');
    final datePart = parts.isNotEmpty ? parts[0] : '';
    final timePart = parts.length > 1 ? parts[1] : '';

    // Format date as MM/dd
    String formattedDate = datePart;
    if (datePart.contains('-')) {
      final dateParts = datePart.split('-');
      if (dateParts.length >= 3) {
        formattedDate = '${dateParts[1]}/${dateParts[0]}';
      }
    }

    // Format time as HH:mm
    String formattedTime = timePart;
    if (timePart.contains(':')) {
      final timeParts = timePart.split(':');
      if (timeParts.length >= 2) {
        formattedTime = '${timeParts[0]}:${timeParts[1]}';
      }
    }

    // Parse datetime for proper sorting
    DateTime? parsedDateTime;
    try {
      if (datePart.contains('-') && timePart.contains(':')) {
        final dateParts = datePart.split('-');
        final timeParts = timePart.split(':');
        if (dateParts.length >= 3 && timeParts.length >= 3) {
          final day = int.parse(dateParts[0]);
          final month = int.parse(dateParts[1]);
          final year = int.parse(dateParts[2]);

          int hour = int.parse(timeParts[0]);
          final minute = int.parse(timeParts[1]);
          final ampm = timeParts[2].toUpperCase();

          // Convert to 24-hour format for proper sorting
          if (ampm == 'PM' && hour != 12) {
            hour += 12;
          } else if (ampm == 'AM' && hour == 12) {
            hour = 0;
          }

          parsedDateTime = DateTime(year, month, day, hour, minute);
        }
      }
    } catch (e) {
      print("Error parsing datetime: $e");
    }

    // Determine event type based on status
    HistoryEventType eventType;
    switch (outerItem.status) {
      case 1: // Driving
        eventType = HistoryEventType.drive;
        break;
      case 2: // Stop
        eventType = HistoryEventType.stop;
        break;
      case 3: // Start
        eventType = HistoryEventType.start;
        break;
      case 4: // End
        eventType = HistoryEventType.end;
        break;
      case 5: // Event
        eventType = HistoryEventType.event;
        break;
      default:
        eventType = HistoryEventType.event;
    }

    // Get address information based on event type
    String address = "Unknown Location";
    if (outerItem.innerItems.isNotEmpty) {
      if (outerItem.status == 1) {
        // For driving events, show start and end coordinates
        final startLat = outerItem.innerItems.first.latitude;
        final startLng = outerItem.innerItems.first.longitude;
        final endLat = outerItem.innerItems.last.latitude;
        final endLng = outerItem.innerItems.last.longitude;
        address =
            "Start: ${startLat.toStringAsFixed(4)}, ${startLng.toStringAsFixed(4)} → End: ${endLat.toStringAsFixed(4)}, ${endLng.toStringAsFixed(4)}";
      } else {
        // For other events, use coordinates as placeholder
        final lat = outerItem.innerItems.first.latitude;
        final lng = outerItem.innerItems.first.longitude;
        address =
            "Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}";
      }
    }

    return HistoryListItem(
      id: '${outerItem.status}_$index',
      date: formattedDate,
      time: formattedTime,
      duration: outerItem.time ?? '0s',
      distance: outerItem.distance > 0.0
          ? '${outerItem.distance.toStringAsFixed(2)}km'
          : null,
      averageSpeed:
          outerItem.averageSpeed != null && outerItem.averageSpeed! > 0
              ? '${outerItem.averageSpeed}km/h'
              : null,
      maxSpeed: outerItem.topSpeed != null && outerItem.topSpeed! > 0
          ? '${outerItem.topSpeed}km/h'
          : null,
      keyDuration: outerItem.status != 1 ? '0s' : null, // For parking events
      address: address,
      eventType: eventType,
      status: outerItem.status,
      parsedDateTime: parsedDateTime,
      originalOuterItem: outerItem, // Store the original OuterItems reference
      message: outerItem.status == 5 ? outerItem.message : null,
      // Store the message for events
    );
  }
}

enum HistoryEventType { drive, stop, start, end, event }

class PlaybackPageController extends GetxController {
  // Custom marker icons
  BitmapDescriptor? startMarkerIcon;
  BitmapDescriptor? endMarkerIcon;
  BitmapDescriptor? vehicleMarkerIcon;

  final isLoading = false.obs;
  final errorMessage = RxString('');
  final ApiClient _apiClient = ApiClient();
  GoogleMapController? mapController;

  final startDate = "2025-08-27".obs;
  final startTime = "00:00:00".obs; // Changed from 12:00:00 to 00:00:00
  final endDate = "2025-08-27".obs;
  final endTime = "11:59:00".obs;
  final vehicleName = "-".obs;

  Rx<vehicle_response.DeviceData>? info;

  // Add calendar state management
  final selectedDate = DateTime.now().obs;
  final focusedDay = DateTime.now().obs;

  final playbackSpeed = 1.obs;
  final List<int> playbackSpeeds = [1, 2, 3, 4, 5, 6];

  final polylines = <Polyline>{}.obs;
  final markers = <Marker>{}.obs;

  // Playback state
  final RxBool isPlaying = false.obs;
  final RxInt currentPlaybackIndex = 0.obs;
  Timer? playbackTimer;
  List<RoutePoint> playbackPoints = [];

  final RxString currentTime = "".obs;
  final RxDouble currentSpeed = 0.0.obs;

  // Store device ID for API calls
  int? deviceId;

  // Date list state
  final RxList<DateTime> dateList = <DateTime>[].obs;

  // History list data
  final RxList<HistoryListItem> historyListItems = <HistoryListItem>[].obs;
  final Rx<Map<String, dynamic>?> rawHistoryData =
      Rx<Map<String, dynamic>?>(null);
  final RxList<HistoryModel> historyData =
      <HistoryModel>[].obs; // Store HistoryModel like history page

  RxString distanceSum = '-'.obs;
  RxString topSpeedDeviceData = '-'.obs;
  RxString moveDuration = '-'.obs;
  RxString stopDuration = '-'.obs;
  final Rx<MapType> mapType = MapType.normal.obs;
  final RxBool showMapOptions = false.obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    await _loadCustomMarkers();
    setTodayTwoHourWindow();
    // Don't generate date list initially - it will be created after first API call

    final args = Get.arguments;
    print("PlaybackPageController - Received arguments: $args");

    if (args != null) {
      vehicleName.value = args['name'] ?? '-';
      deviceId = args['id'];
      print("PlaybackPageController - Device ID from args: $deviceId");
      print("PlaybackPageController - Vehicle name: ${vehicleName.value}");

      // Check if the ID is actually null
      if (deviceId == null) {
        print(
            "PlaybackPageController - WARNING: Device ID is null in arguments!");
        print("PlaybackPageController - Full arguments: $args");
      }
    } else {
      print("PlaybackPageController - No arguments received");
    }

    // Only set fallback if deviceId is actually null
    if (deviceId == null) {
      print("PlaybackPageController - Device ID is null, using fallback: 5513");
      deviceId = 5513; // Default fallback
    } else {
      print("PlaybackPageController - Using device ID: $deviceId");
    }
  }

  void switchMapType() =>
      onMapOptionTap(mapOptionCards[mapType.value == MapType.normal ? 1 : 0]);

  void onMapOptionTap(Map<String, dynamic> card) {
    final kind = card['kind'] as String;
    if (kind == 'type') {
      final MapType t = card['value'] as MapType;
      mapType.value = t;
      showMapOptions.value = false;
      return;
    }
  }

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

  Future<void> getPlayBackHistoryWithIsolate({
    int? deviceId = 5513,
    bool? snapToRoad = true,
  }) async {
    try {
      _setLoadingState(true);
      final token = await _getValidToken();

      if (kDebugMode) {
        print("Starting API call and processing in isolate...");
      }

      // Process everything in isolate - API call + data processing
      final processedData = await _processEverythingInIsolate(
        token: token,
        deviceId: deviceId!,
        snapToRoad: snapToRoad!,
        startDate: startDate.value,
        startTime: startTime.value,
        endDate: endDate.value,
        endTime: endTime.value,
      );

      if (processedData.error != null) {
        throw Exception(processedData.error);
      }

      if (kDebugMode) {
        print("Data processed, creating route points...");
      }

      // Convert processed data to RoutePoint objects
      final List<RoutePoint> routePoints =
          processedData.routePointsJson.map((data) {
        return RoutePoint(
          position: LatLng(data['lat'] as double, data['lng'] as double),
          time: DateTime.fromMillisecondsSinceEpoch(data['timestamp'] as int),
          speed: data['speed'] as double,
          formattedTime: data['formattedTime'] as String,
        );
      }).toList();

      if (kDebugMode) {
        print("Route points created: ${routePoints.length}");
      }

      // Generate date list after successful API call (only if list is empty)
      if (dateList.isEmpty) {
        generateDateList();
      }

      // Update UI with processed data
      await _updateUIWithRouteData(routePoints);

      // Process history list items if raw data is available
      if (processedData.rawHistoryData != null) {
        _processHistoryListItems(processedData.rawHistoryData!);
      }
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(
          title: 'Timeout', message: 'Request took too long');
    } catch (e) {
      if (kDebugMode) {
        print("Error in getPlayBackHistoryWithIsolate: $e");
      }
      _handleError(e);
    } finally {
      _setLoadingState(false);
    }
  }

  // Helper method to process everything in isolate
  Future<ProcessedPlaybackData> _processEverythingInIsolate({
    required String token,
    required int deviceId,
    required bool snapToRoad,
    required String startDate,
    required String startTime,
    required String endDate,
    required String endTime,
  }) async {
    try {
      // Create request data
      final requestData = ApiRequestData(
        token: token,
        deviceId: deviceId,
        snapToRoad: snapToRoad,
        startDate: startDate,
        startTime: startTime,
        endDate: endDate,
        endTime: endTime,
      );

      // Use compute to run everything in isolate
      final result = await compute(_processApiAndDataInIsolate, requestData);

      return result;
    } catch (e) {
      if (kDebugMode) {
        print("Error in isolate processing: $e");
      }
      return ProcessedPlaybackData(
        routePointsJson: [],
        error: e.toString(),
      );
    }
  }

  // Helper method to update UI with route data
  Future<void> _updateUIWithRouteData(List<RoutePoint> routePoints) async {
    if (routePoints.isNotEmpty) {
      // Extract just the LatLng positions for polylines
      final List<LatLng> positions =
          routePoints.map((point) => point.position).toList();

      polylines.assignAll({
        Polyline(
          polylineId: const PolylineId("route"),
          points: positions,
          color: const Color(0xFF2E7D32),
          width: 5,
        ),
      });

      // Start marker
      markers.add(
        Marker(
          markerId: const MarkerId("start"),
          position: positions.first,
          infoWindow: const InfoWindow(title: "Start"),
          icon: startMarkerIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );

      // End marker
      markers.add(
        Marker(
          markerId: const MarkerId("end"),
          position: positions.last,
          infoWindow: const InfoWindow(title: "End"),
          icon: endMarkerIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );

      // Tail (last N points)
      const int tailLength = 5;
      if (positions.length > tailLength) {
        polylines.add(
          Polyline(
            polylineId: const PolylineId("tail"),
            points: positions.sublist(
                positions.length - tailLength, positions.length),
            color: Colors.orange,
            width: 4,
          ),
        );
      }

      playbackPoints = routePoints; // Save full RoutePoint data for playback
      currentPlaybackIndex.value = 0; // Start from first point

      // Initialize current time and speed
      if (routePoints.isNotEmpty) {
        currentTime.value = routePoints.first.formattedTime;
        currentSpeed.value = routePoints.first.speed;
        _updatePlaybackMarker(routePoints.first);
      }

      _fitPolylineBounds(positions);
    } else {
      SnackBarHelper.showSnackbar(
        title: "No Data",
        message: "No historical route found for this time range.",
      );
    }
  }

  // Update the existing getPlayBackHistory method to use the isolate version
  Future<void> getPlayBackHistory({
    int? deviceId,
    bool? snapToRoad = true,
  }) async {
    // Use the isolate version instead
    await getPlayBackHistoryWithIsolate(
      deviceId: deviceId,
      snapToRoad: snapToRoad,
    );
  }

  Future<void> _loadCustomMarkers() async {
    try {
      startMarkerIcon = await _loadAndResizeMarker(
        'assets/images/start_marker.png',
        52, // Target width
        52, // Target height
      );

      endMarkerIcon = await _loadAndResizeMarker(
        'assets/images/end_marker.png',
        48, // Target width
        48, // Target height
      );

      vehicleMarkerIcon = await _loadAndResizeMarker(
        'assets/images/vehicle/navigatorIcons/navigator_red.png',
        42, // Target width
        42, // Target height
      );
    } catch (e) {
      print("Error loading custom PNG markers: $e");
      // Fallback to default markers if assets fail to load
      startMarkerIcon =
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      endMarkerIcon =
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
      vehicleMarkerIcon =
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
    }
  }

  Future<BitmapDescriptor> _loadAndResizeMarker(
    String assetPath,
    int width,
    int height,
  ) async {
    final ByteData data =
        await DefaultAssetBundle.of(Get.context!).load(assetPath);
    final Uint8List bytes = data.buffer.asUint8List();

    // Decode and resize the image
    final ui.Codec codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: width,
      targetHeight: height,
    );
    final ui.FrameInfo frame = await codec.getNextFrame();
    final ByteData? resizedData = await frame.image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    return BitmapDescriptor.fromBytes(resizedData!.buffer.asUint8List());
  }

  double _calculateBearing() {
    if (playbackPoints.length < 2 || currentPlaybackIndex.value == 0) {
      return 0.0;
    }

    final current = playbackPoints[currentPlaybackIndex.value].position;
    final previous = playbackPoints[currentPlaybackIndex.value - 1].position;

    final dLng = (current.longitude - previous.longitude);
    final y = math.sin(dLng) * math.cos(current.latitude);
    final x = math.cos(previous.latitude) * math.sin(current.latitude) -
        math.sin(previous.latitude) *
            math.cos(current.latitude) *
            math.cos(dLng);

    final bearing = math.atan2(y, x);
    return (bearing * 180 / math.pi + 360) % 360;
  }

  void _updatePlaybackMarker(RoutePoint routePoint) {
    // Remove old marker
    markers.removeWhere((m) => m.markerId.value == 'vehicle');

    // Add new marker
    markers.add(
      Marker(
        markerId: const MarkerId('vehicle'),
        position: routePoint.position,
        infoWindow: InfoWindow(
          title: vehicleName.value,
          snippet:
              'Point ${currentPlaybackIndex.value + 1}/${playbackPoints.length}\n'
              'Speed: ${routePoint.speed.toStringAsFixed(1)} km/h\n'
              'Time: ${routePoint.formattedTime}',
        ),
        icon: vehicleMarkerIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        rotation: _calculateBearing(),
      ),
    );
    currentTime.value = routePoint.formattedTime;
    currentSpeed.value = routePoint.speed;

    if (mapController != null) {
      try {
        mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(routePoint.position, 16),
        );
      } catch (e) {
        print("Camera animation failed: $e");
      }
    }
  }

  void startPlayback() {
    if (playbackPoints.isEmpty) return;
    if (isPlaying.value) return;

    isPlaying.value = true;

    playbackTimer?.cancel();
    final interval = Duration(
      milliseconds: (1000 ~/ playbackSpeed.value),
    );
    playbackTimer = Timer.periodic(interval, (timer) {
      if (currentPlaybackIndex.value < playbackPoints.length - 1) {
        currentPlaybackIndex.value++;
        _updatePlaybackMarker(playbackPoints[currentPlaybackIndex.value]);
      } else {
        stopPlayback(); // Stop when done
        SnackBarHelper.showSnackbar(
            title: 'Playback', message: 'Playback finished');
      }
    });
  }

  void stopPlayback() {
    isPlaying.value = false;
    playbackTimer?.cancel();
    playbackTimer = null;
  }

  void resetPlayback() {
    stopPlayback();
    currentPlaybackIndex.value = 0;
    if (playbackPoints.isNotEmpty) {
      _updatePlaybackMarker(playbackPoints.first);
    }
  }

  Future<String> _getValidToken() async {
    final token = SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }

  void _handleError(dynamic error) {
    errorMessage.value = error.toString();
    print('Error Message : ${errorMessage.value}');
    SnackBarHelper.showSnackbar(title: 'Error', message: error.toString());
  }

  void _setLoadingState(bool loading) {
    isLoading.value = loading;
    if (loading) errorMessage.value = '';
  }

  Future<void> pickDateTime(BuildContext context, bool isStart) async {
    DateTime initialDate = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pickedDate == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime == null) return;

    final dateStr =
        "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
    final timeStr =
        "${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}:00";

    if (isStart) {
      startDate.value = dateStr;
      startTime.value = timeStr;
    } else {
      endDate.value = dateStr;
      endTime.value = timeStr;
    }
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    if (polylines.isNotEmpty) {
      final points = polylines.first.points;
      _fitPolylineBounds(points);
    }
  }

  void setTodayTwoHourWindow() {
    final now = DateTime.now();

    // Start at 00:00 today (changed from 12:00)
    final start = DateTime(now.year, now.month, now.day, 0, 0);
    // End = 2 hours later
    final end = start.add(const Duration(hours: 2));

    // Formatters
    final dateFormatter = DateFormat('yyyy-MM-dd');
    final timeFormatter = DateFormat('HH:mm:ss');

    // Assign values
    startDate.value = dateFormatter.format(start);
    startTime.value = timeFormatter.format(start);

    endDate.value = dateFormatter.format(end);
    endTime.value = timeFormatter.format(end);
  }

  CameraPosition initialPosition = const CameraPosition(
    target: LatLng(0, 0),
    zoom: 2.0,
  );

  Future<void> _fitPolylineBounds(List<LatLng> points) async {
    if (mapController == null || points.isEmpty) return;

    await Future.delayed(const Duration(milliseconds: 300));

    if (points.length == 1) {
      // Single point → center and zoom
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: points.first, zoom: 14.0),
        ),
      );
    } else {
      // Multiple points → fit all points in view
      final bounds = LatLngBounds(
        southwest: LatLng(
          points.map((p) => p.latitude).reduce((a, b) => a < b ? a : b),
          points.map((p) => p.longitude).reduce((a, b) => a < b ? a : b),
        ),
        northeast: LatLng(
          points.map((p) => p.latitude).reduce((a, b) => a > b ? a : b),
          points.map((p) => p.longitude).reduce((a, b) => a > b ? a : b),
        ),
      );

      mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    }
  }

  Future<String> getAddressFromLatLng(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        return [
          p.name,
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

  // Add this method to update selected date from calendar
  void updateSelectedDate(DateTime date) {
    selectedDate.value = date;
    focusedDay.value = date;

    // Set start time to 00:00:00 and end time to 23:59:00 for the selected date
    final startDateTime = DateTime(date.year, date.month, date.day, 0, 0,
        0); // Changed from 12:00 to 00:00
    final endDateTime = DateTime(date.year, date.month, date.day, 23, 59, 0);

    final dateFormatter = DateFormat('yyyy-MM-dd');
    final timeFormatter = DateFormat('HH:mm:ss');

    startDate.value = dateFormatter.format(startDateTime);
    startTime.value = timeFormatter.format(startDateTime);
    endDate.value = dateFormatter.format(endDateTime);
    endTime.value = timeFormatter.format(endDateTime);
  }

  // Generate date list from 1st of month to today
  void generateDateList() {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final today = DateTime(now.year, now.month, now.day);

    dateList.clear();

    // Generate dates from 1st of the month to today
    for (int i = 0; i <= today.difference(firstDayOfMonth).inDays; i++) {
      dateList.add(firstDayOfMonth.add(Duration(days: i)));
    }

    // Don't set any date as selected initially - let the API call determine selection
  }

  String splitValues(String input) {
    var result = input.split(' ').take(2).join(' ');
    return result;
  }

  void _processHistoryListItems(Map<String, dynamic> rawData) {
    try {
      final List<HistoryListItem> items = [];
      distanceSum.value = rawData['distance_sum'] == null
          ? '-'
          : distanceSum.value = rawData['distance_sum'].toString();
      topSpeedDeviceData.value = rawData['top_speed'] == null
          ? '-'
          : topSpeedDeviceData.value = rawData['top_speed'].toString();
      moveDuration.value = rawData['move_duration'] == null
          ? '-'
          : moveDuration.value =
              splitValues(rawData['move_duration'].toString());
      stopDuration.value = rawData['stop_duration'] == null
          ? '-'
          : stopDuration.value =
              splitValues(rawData['stop_duration'].toString());
      // Store HistoryModel like history page
      final historyModel = HistoryModel.fromJson(rawData);
      historyData.assign(historyModel);

      if (rawData["items"] != null && rawData["items"] is List) {
        for (int i = 0; i < (rawData["items"] as List).length; i++) {
          final outerItem = OuterItems.fromJson(rawData["items"][i]);

          // Show all driving events regardless of distance
          // if (outerItem.status == 2 && outerItem.distance < 0.1) {
          //   continue; // Skip this driving event if distance < 100m
          // }

          final historyItem = HistoryListItem.fromOuterItem(outerItem, i);
          items.add(historyItem);
        }
      }

      // Sort items properly: Start first, then by time, then End last
      items.sort((a, b) {
        // Start events come first
        if (a.eventType == HistoryEventType.start &&
            b.eventType != HistoryEventType.start) {
          return -1;
        }
        if (b.eventType == HistoryEventType.start &&
            a.eventType != HistoryEventType.start) {
          return 1;
        }

        // End events come last
        if (a.eventType == HistoryEventType.end &&
            b.eventType != HistoryEventType.end) {
          return 1;
        }
        if (b.eventType == HistoryEventType.end &&
            a.eventType != HistoryEventType.end) {
          return -1;
        }

        // For other events, sort by time
        if (a.parsedDateTime != null && b.parsedDateTime != null) {
          return a.parsedDateTime!.compareTo(b.parsedDateTime!);
        }

        // Fallback to string comparison if datetime parsing failed
        final timeA = '${a.date} ${a.time}';
        final timeB = '${b.date} ${b.time}';
        return timeA.compareTo(timeB);
      });

      // Process addresses asynchronously
      _processAddressesAsync(items);

      historyListItems.assignAll(items);
    } catch (e) {
      print("Error processing history list items: $e");
    }
  }

  // Add this method to process addresses asynchronously
  Future<void> _processAddressesAsync(List<HistoryListItem> items) async {
    for (int i = 0; i < items.length; i++) {
      final item = items[i];

      if (item.status == 1) {
        // For driving events, process start and end addresses
        if (item.address.contains("Start:") && item.address.contains("End:")) {
          final startMatch =
              RegExp(r'Start: ([\d.-]+), ([\d.-]+)').firstMatch(item.address);
          final endMatch =
              RegExp(r'End: ([\d.-]+), ([\d.-]+)').firstMatch(item.address);

          if (startMatch != null && endMatch != null) {
            final startLat = double.tryParse(startMatch.group(1)!);
            final startLng = double.tryParse(startMatch.group(2)!);
            final endLat = double.tryParse(endMatch.group(1)!);
            final endLng = double.tryParse(endMatch.group(2)!);

            if (startLat != null &&
                startLng != null &&
                endLat != null &&
                endLng != null) {
              final startAddress =
                  await getAddressFromLatLng(startLat, startLng);
              final endAddress = await getAddressFromLatLng(endLat, endLng);

              String finalAddress =
                  "Start: ${startAddress.isNotEmpty ? startAddress : 'Unknown'}";
              if (endAddress.isNotEmpty) {
                finalAddress += " → End: $endAddress";
              } else {
                finalAddress += " → End: Unknown";
              }

              // Update the item in the list
              final updatedItem = HistoryListItem(
                id: item.id,
                date: item.date,
                time: item.time,
                duration: item.duration,
                distance: item.distance,
                averageSpeed: item.averageSpeed,
                maxSpeed: item.maxSpeed,
                keyDuration: item.keyDuration,
                address: finalAddress,
                eventType: item.eventType,
                status: item.status,
                parsedDateTime: item.parsedDateTime,
                originalOuterItem: item.originalOuterItem,
                message: item.message, // Preserve the message field
              );

              // Update the item in the observable list
              final index = historyListItems
                  .indexWhere((element) => element.id == item.id);
              if (index != -1) {
                historyListItems[index] = updatedItem;
              }
            }
          }
        }
      } else {
        // For other events, process single address
        if (item.address.startsWith("Lat:") && item.address.contains("Lng:")) {
          final latMatch = RegExp(r'Lat: ([\d.-]+)').firstMatch(item.address);
          final lngMatch = RegExp(r'Lng: ([\d.-]+)').firstMatch(item.address);

          if (latMatch != null && lngMatch != null) {
            final lat = double.tryParse(latMatch.group(1)!);
            final lng = double.tryParse(lngMatch.group(1)!);

            if (lat != null && lng != null) {
              final address = await getAddressFromLatLng(lat, lng);
              if (address.isNotEmpty && address != 'Unknown Location') {
                // Update the item in the list
                final updatedItem = HistoryListItem(
                  id: item.id,
                  date: item.date,
                  time: item.time,
                  duration: item.duration,
                  distance: item.distance,
                  averageSpeed: item.averageSpeed,
                  maxSpeed: item.maxSpeed,
                  keyDuration: item.keyDuration,
                  address: address,
                  eventType: item.eventType,
                  status: item.status,
                  parsedDateTime: item.parsedDateTime,
                  originalOuterItem: item.originalOuterItem,
                  message: item.message, // Preserve the message field
                );

                // Update the item in the observable list
                final index = historyListItems
                    .indexWhere((element) => element.id == item.id);
                if (index != -1) {
                  historyListItems[index] = updatedItem;
                }
              }
            }
          }
        }
      }
    }
  }

  // Remove toggleCalendar method as it's no longer needed
}

class RoutePoint {
  final LatLng position;
  final DateTime time;
  final double speed;
  final String formattedTime;

  RoutePoint({
    required this.position,
    required this.time,
    required this.speed,
    required this.formattedTime,
  });
}

// Heavy data processing function for isolate
Future<ProcessedPlaybackData> _processApiAndDataInIsolate(
    ApiRequestData requestData) async {
  try {
    // Create API client in isolate
    final apiClient = ApiClient();

    // Make API call in isolate
    final response = await apiClient.getHistory(
      requestData.snapToRoad,
      "en",
      requestData.token,
      requestData.deviceId,
      requestData.startDate,
      requestData.startTime,
      requestData.endDate,
      requestData.endTime,
    );

    // Process the response data in isolate
    final List<Map<String, dynamic>> routePointsJson = [];

    if (response["items"] != null && response["items"] is List) {
      for (var outer in response["items"]) {
        if (outer["items"] != null && outer["items"] is List) {
          for (var inner in outer["items"]) {
            final latRaw = inner["lat"] ?? inner["latitude"];
            final lngRaw = inner["lng"] ?? inner["longitude"];
            final lat =
                latRaw != null ? double.tryParse(latRaw.toString()) : null;
            final lng =
                lngRaw != null ? double.tryParse(lngRaw.toString()) : null;
            final speed = (inner["speed"] ?? 0).toDouble();
            final timeStr = inner["time"] as String?;

            if (lat != null && lng != null && timeStr != null) {
              // Parse the time string
              DateTime? parsedTime;
              try {
                parsedTime = _parseTimeStringInIsolate(timeStr);
              } catch (e) {
                continue; // Skip this point if time parsing fails
              }

              if (parsedTime != null) {
                routePointsJson.add({
                  'lat': lat,
                  'lng': lng,
                  'speed': speed,
                  'timeStr': timeStr,
                  'formattedTime': timeStr,
                  'timestamp': parsedTime.millisecondsSinceEpoch,
                });
              }
            }
          }
        }
      }
    }

    // Sort points by time
    routePointsJson.sort((a, b) {
      final timeA = a['timestamp'] as int;
      final timeB = b['timestamp'] as int;
      return timeA.compareTo(timeB);
    });

    return ProcessedPlaybackData(
      routePointsJson: routePointsJson,
      rawHistoryData: response, // Add this line
    );
  } catch (e) {
    return ProcessedPlaybackData(
      routePointsJson: [],
      rawHistoryData: null, // Add this line
      error: "Error processing data: $e",
    );
  }
}

// Time parsing function for isolate
DateTime? _parseTimeStringInIsolate(String timeStr) {
  try {
    // Adjust this parsing based on your exact time format
    // Example: "27-08-2025 12:00:17 AM"
    final parts = timeStr.split(' ');
    if (parts.length >= 2) {
      final datePart = parts[0];
      final timePart = parts[1];
      final ampm = parts.length > 2 ? parts[2] : '';

      final dateParts = datePart.split('-');
      if (dateParts.length == 3) {
        final day = int.parse(dateParts[0]);
        final month = int.parse(dateParts[1]);
        final year = int.parse(dateParts[2]);

        final timeParts = timePart.split(':');
        if (timeParts.length == 3) {
          int hour = int.parse(timeParts[0]);
          final minute = int.parse(timeParts[1]);
          final second = int.parse(timeParts[2]);

          // Handle AM/PM
          if (ampm.toUpperCase() == 'PM' && hour != 12) {
            hour += 12;
          } else if (ampm.toUpperCase() == 'AM' && hour == 12) {
            hour = 0;
          }

          return DateTime(year, month, day, hour, minute, second);
        }
      }
    }
  } catch (e) {
    if (kDebugMode) {
      print("Error parsing time: $timeStr - $e");
    }
  }
  return null;
}
