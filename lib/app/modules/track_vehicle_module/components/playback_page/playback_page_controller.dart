import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/networking/dio_interceptor.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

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
  final startTime = "11:59:00".obs;
  final endDate = "2025-08-27".obs;
  final endTime = "12:00:00".obs;
  final vehicleName = "-".obs;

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

  @override
  Future<void> onInit() async {
    super.onInit();
    await _loadCustomMarkers();
    setTodayTwoHourWindow();
    final args = Get.arguments;
    if (args != null) {
      vehicleName.value = args['name'];
      getPlayBackHistory(deviceId: args['id']);
    }
  }

  Future<void> getPlayBackHistory({
    int? deviceId = 5513,
    bool? snapToRoad = true,
  }) async {
    try {
      _setLoadingState(true);
      final token = await _getValidToken();

      print("Fetching history from ${startDate.value} ${startTime.value} "
          "to ${endDate.value} ${endTime.value}");

      final response = await _apiClient.getHistory(
        snapToRoad!,
        "en",
        token,
        deviceId!,
        startDate.value,
        startTime.value,
        endDate.value,
        endTime.value,
      );

      final List<RoutePoint> routePoints = []; // Changed to RoutePoint list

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
              // final lat = (inner["lat"] ?? inner["latitude"])?.toDouble();
              // final lng = (inner["lng"] ?? inner["longitude"])?.toDouble();
              final speed = (inner["speed"] ?? 0).toDouble();
              final timeStr = inner["time"] as String?;

              if (lat != null && lng != null && timeStr != null) {
                // Parse the time string (format: "27-08-2025 12:00:17 AM")
                DateTime? parsedTime;
                try {
                  // You might need to adjust this parsing based on your exact time format
                  parsedTime = _parseTimeString(timeStr);
                } catch (e) {
                  print("Error parsing time: $timeStr");
                  continue; // Skip this point if time parsing fails
                }

                if (parsedTime != null) {
                  routePoints.add(RoutePoint(
                    position: LatLng(lat, lng),
                    time: parsedTime,
                    speed: speed,
                    formattedTime: timeStr,
                  ));
                }
              }
            }
          }
        }
      }

      // STEP 2: Sort points by time before creating polylines
      routePoints.sort((a, b) => a.time.compareTo(b.time));

      if (routePoints.isNotEmpty) {
        // Extract just the LatLng positions for polylines
        final List<LatLng> positions =
            routePoints.map((point) => point.position).toList();

        polylines.value = {
          Polyline(
            polylineId: const PolylineId("route"),
            points: positions,
            color: const Color(0xFF2E7D32),
            width: 5,
          ),
        };

        // Start marker
        markers.add(
          Marker(
            markerId: const MarkerId("start"),
            position: positions.first,
            infoWindow: const InfoWindow(title: "Start"),
            icon: startMarkerIcon ??
                BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueGreen),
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
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(
          title: 'Timeout', message: 'Request took too long');
    } catch (e) {
      _handleError(e);
    } finally {
      _setLoadingState(false);
    }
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

  // Add this helper method to parse time strings
  DateTime? _parseTimeString(String timeStr) {
    try {
      // Parse format like "27-08-2025 12:00:17 AM"
      final parts = timeStr.split(' ');
      if (parts.length != 3) return null;

      final datePart = parts[0]; // "27-08-2025"
      final timePart = parts[1]; // "12:00:17"
      final amPm = parts[2]; // "AM" or "PM"

      final dateParts = datePart.split('-');
      final timeParts = timePart.split(':');

      if (dateParts.length != 3 || timeParts.length != 3) return null;

      final day = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final year = int.parse(dateParts[2]);

      int hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      final second = int.parse(timeParts[2]);

      // Convert to 24-hour format
      if (amPm.toUpperCase() == 'PM' && hour != 12) {
        hour += 12;
      } else if (amPm.toUpperCase() == 'AM' && hour == 12) {
        hour = 0;
      }

      return DateTime(year, month, day, hour, minute, second);
    } catch (e) {
      print("Error parsing time string: $timeStr - $e");
      return null;
    }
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

    // Start at 12:01 today
    final start = DateTime(now.year, now.month, now.day, 12, 1);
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

    print("Start: ${startDate.value} ${startTime.value}");
    print("End:   ${endDate.value} ${endTime.value}");
  }

  CameraPosition initialPosition = const CameraPosition(
    target: LatLng(0, 0),
    zoom: 2.0,
  );

  Future<void> _fitPolylineBounds(List<LatLng> points) async {
    print("POINTS-218 : ${points.first}");

    if (mapController == null || points.isEmpty) return;

    await Future.delayed(const Duration(milliseconds: 300));
    print("POINTS-221 : ${points.first}");

    if (points.length == 1) {
      // Single point → center and zoom
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: points.first, zoom: 14.0),
        ),
      );
      print("POINTS : ${points.first}");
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

  // Add this method to update selected date from calendar
  void updateSelectedDate(DateTime date) {
    selectedDate.value = date;
    focusedDay.value = date;

    // Set start time to 12:01:00 and end time to 23:59:00 for the selected date
    final startDateTime = DateTime(date.year, date.month, date.day, 12, 1, 0);
    final endDateTime = DateTime(date.year, date.month, date.day, 23, 59, 0);

    final dateFormatter = DateFormat('yyyy-MM-dd');
    final timeFormatter = DateFormat('HH:mm:ss');

    startDate.value = dateFormatter.format(startDateTime);
    startTime.value = timeFormatter.format(startDateTime);
    endDate.value = dateFormatter.format(endDateTime);
    endTime.value = timeFormatter.format(endDateTime);

    print("Updated date range for ${dateFormatter.format(date)}:");
    print("Start: ${startDate.value} ${startTime.value}");
    print("End: ${endDate.value} ${endTime.value}");
  }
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
