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
  final Map<String, dynamic>? rawHistoryData;
  // R2 #7: pre-parsed history items built in the isolate.
  // Each map holds all primitive HistoryListItem fields + 'outerItemJson' for
  // reconstructing originalOuterItem cheaply on the main thread.
  final List<Map<String, dynamic>>? historyItemsJson;
  // Summary scalars extracted in the isolate (distance_sum, top_speed, etc.)
  final Map<String, dynamic>? historyMetadata;
  final String? error;

  ProcessedPlaybackData({
    required this.routePointsJson,
    this.rawHistoryData,
    this.historyItemsJson,
    this.historyMetadata,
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
      debugPrint("Error parsing datetime: $e");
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
  /// Base interval in ms for 1× playback speed (R2 #13).
  /// At speed N the interval is [_kPlaybackBaseMs] ~/ N milliseconds.
  static const int _kPlaybackBaseMs = 1000;

  /// Cached date formatter — avoids re-constructing DateFormat on each call (R2 #14).
  static final _dateFmt = DateFormat('yyyy-MM-dd');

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

  // Guard flag: set to true in onClose() so async tasks (e.g. address geocoding)
  // can bail out instead of writing to an already-disposed controller.
  bool _disposed = false;

  @override
  Future<void> onInit() async {
    super.onInit();
    await _loadCustomMarkers();
    setTodayTwoHourWindow();
    // Don't generate date list initially - it will be created after first API call

    final args = Get.arguments;
    debugPrint("PlaybackPageController - Received arguments: $args");

    if (args != null) {
      vehicleName.value = args['name'] ?? '-';
      deviceId = args['id'];
      debugPrint("PlaybackPageController - Device ID from args: $deviceId");
      debugPrint("PlaybackPageController - Vehicle name: ${vehicleName.value}");

      // Check if the ID is actually null
      if (deviceId == null) {
        debugPrint(
            "PlaybackPageController - WARNING: Device ID is null in arguments!");
        debugPrint("PlaybackPageController - Full arguments: $args");
      }
    } else {
      debugPrint("PlaybackPageController - No arguments received");
    }

    if (deviceId == null) {
      // No device ID was passed — show an error instead of silently loading
      // data for a hardcoded test device (was 5513), which confused users.
      debugPrint("PlaybackPageController - Device ID is null, cannot load playback");
      errorMessage.value = 'No vehicle selected. Please go back and try again.';
      return;
    } else {
      debugPrint("PlaybackPageController - Using device ID: $deviceId");
    }
  }

  @override
  void onClose() {
    // ── Fix #5: cancel resources when the user navigates away ──────────────
    // Without this, playbackTimer would keep firing Timer.periodic callbacks
    // and mapController would leak the native GoogleMap platform view.
    _disposed = true;
    stopPlayback();           // cancels playbackTimer, sets isPlaying = false
    mapController?.dispose(); // releases the native GoogleMap platform view
    super.onClose();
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
    int? deviceId,
    bool? snapToRoad = true,
  }) async {
    try {
      _setLoadingState(true);
      final token = await _getValidToken();

      if (kDebugMode) {
        debugPrint("Starting API call and processing in isolate...");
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
        debugPrint("Data processed, creating route points...");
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
        debugPrint("Route points created: ${routePoints.length}");
      }

      // Generate date list after successful API call (only if list is empty)
      if (dateList.isEmpty) {
        generateDateList();
      }

      // Update UI with processed data
      await _updateUIWithRouteData(routePoints);

      // Apply history list items.
      // R2 #7: prefer the pre-parsed isolate data (cheap field-mapping on main
      // thread); fall back to full re-parse only if isolate data is absent.
      if (processedData.historyItemsJson != null &&
          processedData.historyMetadata != null &&
          processedData.rawHistoryData != null) {
        _applyProcessedHistoryItems(
          processedData.historyItemsJson!,
          processedData.historyMetadata!,
          processedData.rawHistoryData!,
        );
      } else if (processedData.rawHistoryData != null) {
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
        debugPrint("Error in getPlayBackHistoryWithIsolate: $e");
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
        debugPrint("Error in isolate processing: $e");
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
      debugPrint("Error loading custom PNG markers: $e");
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
    // Guard: Get.context can be null if the widget unmounts before the first
    // await resolves. Fall back to the default marker instead of crashing.
    final ctx = Get.context;
    if (ctx == null) return BitmapDescriptor.defaultMarker;
    final ByteData data =
        await DefaultAssetBundle.of(ctx).load(assetPath);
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
        debugPrint("Camera animation failed: $e");
      }
    }
  }

  void startPlayback() {
    if (playbackPoints.isEmpty) return;
    if (isPlaying.value) return;

    isPlaying.value = true;

    playbackTimer?.cancel();
    final interval = Duration(
      milliseconds: (_kPlaybackBaseMs ~/ playbackSpeed.value),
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
    debugPrint('Error Message : ${errorMessage.value}');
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
    final dateFormatter = _dateFmt;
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

    final dateFormatter = _dateFmt;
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

  // ── R2 #7: fast path ─────────────────────────────────────────────────────
  // Called when the isolate already did the heavy parsing + sorting.
  // Main thread only does cheap field-mapping (no loops over raw JSON,
  // no date string parsing, no custom sort).
  void _applyProcessedHistoryItems(
    List<Map<String, dynamic>> itemsJson,
    Map<String, dynamic> metadata,
    Map<String, dynamic> rawData,
  ) {
    try {
      // Apply summary scalars
      distanceSum.value = metadata['distance_sum']?.toString() ?? '-';
      topSpeedDeviceData.value = metadata['top_speed']?.toString() ?? '-';
      moveDuration.value = metadata['move_duration'] == null
          ? '-'
          : splitValues(metadata['move_duration'].toString());
      stopDuration.value = metadata['stop_duration'] == null
          ? '-'
          : splitValues(metadata['stop_duration'].toString());

      // Reconstruct HistoryModel for historyData (needed by timeline widget)
      final historyModel = HistoryModel.fromJson(rawData);
      historyData.assign(historyModel);

      // Rebuild HistoryListItem list from the pre-parsed isolate maps.
      // The only non-trivial call here is OuterItems.fromJson() for
      // originalOuterItem — all other fields are direct map reads.
      final items = itemsJson.map((map) {
        final outerItemJson = map['outerItemJson'] as Map<String, dynamic>?;
        final parsedMs = map['parsedDateTimeMs'] as int?;
        return HistoryListItem(
          id: map['id'] as String,
          date: map['date'] as String,
          time: map['time'] as String,
          duration: map['duration'] as String,
          distance: map['distance'] as String?,
          averageSpeed: map['averageSpeed'] as String?,
          maxSpeed: map['maxSpeed'] as String?,
          keyDuration: map['keyDuration'] as String?,
          address: map['address'] as String,
          eventType: HistoryEventType.values[map['eventTypeIndex'] as int],
          status: map['status'] as int,
          parsedDateTime:
              parsedMs != null ? DateTime.fromMillisecondsSinceEpoch(parsedMs) : null,
          originalOuterItem:
              outerItemJson != null ? OuterItems.fromJson(outerItemJson) : null,
          message: map['message'] as String?,
        );
      }).toList();

      _processAddressesAsync(items);
      historyListItems.assignAll(items);
    } catch (e) {
      debugPrint("Error applying processed history items: $e");
      // Fall back to full re-parse if reconstruction fails
      _processHistoryListItems(rawData);
    }
  }
  // ── end R2 #7 ─────────────────────────────────────────────────────────────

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
      debugPrint("Error processing history list items: $e");
    }
  }

  // Process addresses concurrently in batches of 5.
  //
  // Fixes two issues at once:
  //   Issue #2 — sequential geocoding: each call used to await the previous
  //              one, so 20 items × 2 calls = 40 API calls in series.
  //              Now up to 5 tasks run concurrently → up to 5× faster.
  //   Issue #3 — O(n²) indexWhere: the index lookup was called inside the
  //              loop, scanning the full list each time.
  //              Now a single id→index map is built once (O(n)) and reused.
  Future<void> _processAddressesAsync(List<HistoryListItem> items) async {
    // ── Fix #3: build id→index map once (O(n)). Indices stay stable because
    //    we only replace items, never insert or remove.
    final indexMap = <String, int>{};
    for (int i = 0; i < historyListItems.length; i++) {
      indexMap[historyListItems[i].id] = i;
    }

    // O(1) helper that replaces an item's address using the pre-built map.
    // Guards against writing to a disposed controller.
    void updateAddress(String id, String newAddress) {
      if (_disposed) return; // controller was closed while geocoding was in flight
      final idx = indexMap[id];
      if (idx == null) return;
      final it = historyListItems[idx];
      historyListItems[idx] = HistoryListItem(
        id: it.id,
        date: it.date,
        time: it.time,
        duration: it.duration,
        distance: it.distance,
        averageSpeed: it.averageSpeed,
        maxSpeed: it.maxSpeed,
        keyDuration: it.keyDuration,
        address: newAddress,
        eventType: it.eventType,
        status: it.status,
        parsedDateTime: it.parsedDateTime,
        originalOuterItem: it.originalOuterItem,
        message: it.message,
      );
    }

    // ── Fix #2: collect all work as lazy task factories first, then
    //    execute them in batches of 5 with Future.wait.
    final taskFactories = <Future<void> Function()>[];

    for (final item in items) {
      if (item.status == 1) {
        // Driving event — geocode start & end concurrently inside one task.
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
              final itemId = item.id;
              taskFactories.add(() async {
                // start + end run concurrently within this single task
                final results = await Future.wait([
                  getAddressFromLatLng(startLat, startLng),
                  getAddressFromLatLng(endLat, endLng),
                ]);
                final startAddr = results[0];
                final endAddr = results[1];
                final finalAddress =
                    'Start: ${startAddr.isNotEmpty ? startAddr : 'Unknown'}'
                    ' → End: ${endAddr.isNotEmpty ? endAddr : 'Unknown'}';
                updateAddress(itemId, finalAddress);
              });
            }
          }
        }
      } else {
        // Non-driving event — single geocoding call.
        if (item.address.startsWith("Lat:") && item.address.contains("Lng:")) {
          final latMatch = RegExp(r'Lat: ([\d.-]+)').firstMatch(item.address);
          final lngMatch = RegExp(r'Lng: ([\d.-]+)').firstMatch(item.address);

          if (latMatch != null && lngMatch != null) {
            final lat = double.tryParse(latMatch.group(1)!);
            final lng = double.tryParse(lngMatch.group(1)!);

            if (lat != null && lng != null) {
              final itemId = item.id;
              taskFactories.add(() async {
                final address = await getAddressFromLatLng(lat, lng);
                if (address.isNotEmpty && address != 'Unknown Location') {
                  updateAddress(itemId, address);
                }
              });
            }
          }
        }
      }
    }

    // Run in batches of 5 — respects geocoding rate limits while
    // cutting total wait time dramatically vs. sequential execution.
    // Each batch checks _disposed so we stop early if the user navigated away.
    const batchSize = 5;
    for (int i = 0; i < taskFactories.length; i += batchSize) {
      if (_disposed) break; // user navigated away — stop issuing geocoding calls
      final end = (i + batchSize).clamp(0, taskFactories.length);
      await Future.wait(
        taskFactories.sublist(i, end).map((factory) => factory()),
      );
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

    // ── R2 #7: parse HistoryListItems here in the isolate ──────────────────
    // Previously _processHistoryListItems() ran this loop on the main thread,
    // causing a 1-2s UI freeze (spinner stops animating) for large datasets.
    // Now the heavy work (OuterItems.fromJson × N, fromOuterItem string/date
    // parsing, and the sort) all happen off-thread. The main thread only does
    // a cheap field-mapping reconstruction.
    final historyMetadata = <String, dynamic>{
      'distance_sum': response['distance_sum'],
      'top_speed': response['top_speed'],
      'move_duration': response['move_duration'],
      'stop_duration': response['stop_duration'],
    };

    final historyItemsJson = <Map<String, dynamic>>[];
    if (response["items"] != null && response["items"] is List) {
      final outerList = response["items"] as List;
      for (int i = 0; i < outerList.length; i++) {
        final outerItemJson = Map<String, dynamic>.from(outerList[i] as Map);
        final outerItem = OuterItems.fromJson(outerItemJson);
        final item = HistoryListItem.fromOuterItem(outerItem, i);
        historyItemsJson.add({
          'id': item.id,
          'date': item.date,
          'time': item.time,
          'duration': item.duration,
          'distance': item.distance,
          'averageSpeed': item.averageSpeed,
          'maxSpeed': item.maxSpeed,
          'keyDuration': item.keyDuration,
          'address': item.address,
          // Store enum as int so it survives isolate serialisation
          'eventTypeIndex': item.eventType.index,
          'status': item.status,
          // Store as ms-since-epoch (int) — DateTime is not directly sendable
          'parsedDateTimeMs': item.parsedDateTime?.millisecondsSinceEpoch,
          'message': item.message,
          // Raw JSON map — main thread calls OuterItems.fromJson() on this to
          // reconstruct originalOuterItem (needed for route-tap inner items)
          'outerItemJson': outerItemJson,
        });
      }
    }

    // Sort: Start first, then by time, End last — mirrors _processHistoryListItems
    // enum HistoryEventType { drive=0, stop=1, start=2, end=3, event=4 }
    const startIdx = 2;
    const endIdx = 3;
    historyItemsJson.sort((a, b) {
      final aType = a['eventTypeIndex'] as int;
      final bType = b['eventTypeIndex'] as int;
      if (aType == startIdx && bType != startIdx) return -1;
      if (bType == startIdx && aType != startIdx) return 1;
      if (aType == endIdx && bType != endIdx) return 1;
      if (bType == endIdx && aType != endIdx) return -1;
      final aMs = a['parsedDateTimeMs'] as int?;
      final bMs = b['parsedDateTimeMs'] as int?;
      if (aMs != null && bMs != null) return aMs.compareTo(bMs);
      final timeA = '${a['date']} ${a['time']}';
      final timeB = '${b['date']} ${b['time']}';
      return timeA.compareTo(timeB);
    });
    // ── end R2 #7 ───────────────────────────────────────────────────────────

    return ProcessedPlaybackData(
      routePointsJson: routePointsJson,
      rawHistoryData: response,
      historyItemsJson: historyItemsJson,
      historyMetadata: historyMetadata,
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
      debugPrint("Error parsing time: $timeStr - $e");
    }
  }
  return null;
}
