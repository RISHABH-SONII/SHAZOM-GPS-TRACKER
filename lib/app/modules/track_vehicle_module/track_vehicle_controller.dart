// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
//
// class TrackController extends GetxController {
//   // Map properties
//   final Rx<MapType> mapType = MapType.normal.obs;
//   final Rx<CameraPosition> cameraPosition = Rx<CameraPosition>(
//     const CameraPosition(
//       target: LatLng(11.171, 77.587), // Static location near Puliyampatti
//       zoom: 16,
//     ),
//   );
//   final RxSet<Marker> markers = <Marker>{}.obs;
//   final RxSet<Polyline> polylines = <Polyline>{}.obs;
//   final RxDouble zoomLevel = 16.0.obs;
//
//   // Static vehicle data
//   final RxDouble vehicleSpeed = 27.0.obs;
//   final RxString vehicleAddress = 'National Highway 948, Erode, Tamil Nadu'.obs;
//   final RxString vehicleStatus = 'Online'.obs;
//   final RxBool engineStatus = true.obs;
//
//   final RxString distance = '0.00'.obs;
//   final RxString altitude = '12'.obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     _setupStaticMap();
//   }
//
//   void _setupStaticMap() {
//     // Add static marker
//     markers.add(
//       Marker(
//         markerId: MarkerId('vehicle_position'),
//         position: LatLng(11.171, 77.587), // Static location
//         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
//         infoWindow: InfoWindow(title: 'TN38CR8662'),
//       ),
//     );
//
//     // Static polyline (optional, example route)
//     polylines.add(
//       Polyline(
//         polylineId: const PolylineId('vehicle_path'),
//         points: const [
//           LatLng(11.171, 77.587),
//           LatLng(11.172, 77.588),
//           LatLng(11.173, 77.589),
//         ],
//         color: Colors.blue,
//         width: 4,
//       ),
//     );
//   }
//
//   void toggleMapType() {
//     mapType.value =
//     mapType.value == MapType.normal ? MapType.satellite : MapType.normal;
//   }
//
//   Future<void> zoomIn() async {
//     zoomLevel.value = (zoomLevel.value + 1).clamp(0, 20);
//   }
//
//   Future<void> zoomOut() async {
//     zoomLevel.value = (zoomLevel.value - 1).clamp(0, 20);
//   }
// }

// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:intl/intl.dart';
// import 'package:shazomgps/app/Api/auth_service.dart';
// import 'package:shazomgps/app/data_models/vehicleList/latestupdate/LiveTracking.dart';
// import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart';
// import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
//
// class LocationData {
//   final String time;
//   final double lat;
//   final double lng;
//
//   LocationData({required this.time, required this.lat, required this.lng});
//
//   factory LocationData.fromJson(Map<String, dynamic> json) {
//     // Define the expected date format
//     final dateFormat = DateFormat('MM-dd-yyyy hh:mm:ss a');
//     String parsedTime = '';
//     try {
//       // Parse the time string if it exists and is non-empty
//       if (json['time'] != null && json['time'].toString().isNotEmpty) {
//         final dateTime = dateFormat.parse(json['time']);
//         parsedTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
//       }
//     } catch (e) {
//       // Fallback to empty string if parsing fails
//       parsedTime = '';
//     }
//
//     return LocationData(
//       lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
//       lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
//       time: parsedTime,
//     );
//   }
// }
//
// class TrackController extends GetxController {
//   // Core properties
//   late final String groupName;
//   late final int count;
//   late final Items vehicle;
//   late final LiveTracking liveTracking;
//
//   // Map properties
//   final Rx<MapType> mapType = MapType.normal.obs;
//   final Rx<CameraPosition> cameraPosition = Rx<CameraPosition>(
//     const CameraPosition(target: LatLng(0, 0), zoom: 14),
//   );
//   final RxSet<Marker> markers = <Marker>{}.obs;
//   final RxSet<Polyline> polylines = <Polyline>{}.obs;
//   final Rx<LatLng?> currentLocation = Rx<LatLng?>(null);
//   final RxBool isLoading = true.obs;
//   final RxString statusMessage = 'Initializing...'.obs;
//   final RxDouble zoomLevel = 14.0.obs;
//
//   // Vehicle status properties
//   final RxDouble vehicleSpeed = 0.0.obs;
//   final RxString vehicleAddress = 'Loading...'.obs;
//   final RxString vehicleStatus = 'Loading...'.obs;
//   final RxBool engineStatus = false.obs;
//
//   // Playback properties
//   final RxBool isPlaying = false.obs;
//   final RxInt currentPlaybackIndex = 0.obs;
//   Timer? playbackTimer;
//   List<LocationData> positions = [];
//   List<LatLng> playbackPoints = [];
//
//   // Internal properties
//   GoogleMapController? mapController;
//   Timer? _trackingTimer;
//   int _vehicleId = 0;
//   List<LatLng> _historicalPositions = [];
//
//   @override
//   void onInit() {
//     super.onInit();
//     final args = Get.arguments;
//     vehicle = args['vehicle'];
//     _vehicleId = vehicle.id ?? 0;
//     count = args['count'];
//     groupName = args['groupName'];
//
//     // Initialize map and vehicle data
//     _initializePolylines();
//     initializeLocation(vehicle);
//     startTracking();
//
//     // Initialize playback with historical positions
//     final latestTrack = parseLatestPositions( "-18.1184966/178.4358016;-18.144/178.4353166;-18.14386/178.4356166;-18.143835/178.4358616;-18.1440466/178.435915;-18.1441816/178.436045;-18.1444499/178.4360716;-18.1401066/178.4399849;-18.13955/178.4401416;-18.1386233/178.4403766;-18.1381866/178.4403716;-18.137215/178.4401366;-18.1362433/178.4403949;-18.1359149/178.4404816;-18.1356533/178.4405383" ?? '');
//     drawPolylineSnakeStyle(latestTrack);
//   }
//
//   /// Initializes the polyline for the vehicle path
//   void _initializePolylines() {
//     polylines.add(Polyline(
//       polylineId: const PolylineId('vehicle_path'),
//       points: [],
//       color: Colors.blue,
//       width: 4,
//       geodesic: true,
//     ));
//   }
//
//   /// Parses the latest positions string into a list of LatLngModel
//   List<LatLngModel> parseLatestPositions(String positions) {
//     if (positions.isEmpty) return [];
//     return positions.split(';').where((pair) => pair.contains('/')).map((pair) {
//       final parts = pair.split('/');
//       return LatLngModel(
//         latitude: double.tryParse(parts[0].trim()) ?? 0.0,
//         longitude: double.tryParse(parts[1].trim()) ?? 0.0,
//       );
//     }).toList();
//   }
//
//   /// Fetches historical route data from the API
//   Future<void> fetchHistoricalRoute() async {
//     try {
//       isLoading.value = true;
//       statusMessage.value = 'Fetching historical route...';
//
//       final token = await SharedPrefHelper.getToken();
//       if (token == null) {
//         Get.snackbar('Error', 'Session expired. Please login again.');
//         isLoading.value = false;
//         return;
//       }
//
//       final deviceId = 6411;
//       final formattedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
//
//       final response = await AuthService.getHistoricData(
//         'en',
//         token,
//         deviceId ?? 0,
//         formattedDate,
//         '00:00:01',
//         formattedDate,
//         '23:59:59',
//       ).timeout(const Duration(seconds: 10));
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         positions.clear(); // Clear previous positions
//
//         if (data['items'] != null && data['items'] is List) {
//           for (var outerItem in data['items']) {
//             if (outerItem['items'] != null && outerItem['items'] is List) {
//               for (var innerItem in outerItem['items']) {
//                 positions.add(LocationData.fromJson(innerItem));
//               }
//             }
//           }
//         }
//
//         if (positions.isEmpty) {
//           Get.snackbar('Warning', 'No historical route data available.');
//         } else {
//           // Sort positions by time to ensure correct playback order
//           positions.sort((a, b) {
//             if (a.time.isEmpty || b.time.isEmpty) return 0;
//             return DateTime.parse(a.time).compareTo(DateTime.parse(b.time));
//           });
//           setPlaybackPoints(positions.map((p) => LatLng(p.lat, p.lng)).toList());
//         }
//       } else {
//         Get.snackbar('Error', 'Failed to fetch route data: ${response.statusCode}');
//       }
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to fetch route: $e');
//     } finally {
//       isLoading.value = false;
//       statusMessage.value = 'Ready';
//     }
//   }
//
//   /// Converts historical positions to LatLng list for playback
//   Future<List<LatLng>> fetchHistoricalLatLngRoute() async {
//     await fetchHistoricalRoute();
//     return positions.map((p) => LatLng(p.lat, p.lng)).toList();
//   }
//
//   /// Sets playback points and initializes playback
//   void setPlaybackPoints(List<LatLng> points) {
//     if (points.isEmpty) {
//       Get.snackbar('Error', 'No route data available for playback.');
//       return;
//     }
//     playbackPoints = points;
//     currentPlaybackIndex.value = 0;
//     if (points.isNotEmpty) {
//       _updatePlaybackMarker(points.first);
//       _updatePolyline(points); // Show full path during playback
//     }
//   }
//
//   /// Updates the vehicle marker during playback
//   void _updatePlaybackMarker(LatLng position) {
//     print("tettst");
//     markers.removeWhere((m) => m.markerId.value == 'vehicle');
//     markers.add(
//       Marker(
//         markerId: const MarkerId('vehicle'),
//         position: position,
//         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
//         infoWindow: InfoWindow(
//           title: vehicle.name ?? 'Vehicle',
//           snippet: positions.isNotEmpty && currentPlaybackIndex.value < positions.length
//               ? 'Time: ${positions[currentPlaybackIndex.value].time}'
//               : null,
//         ),
//       ),
//     );
//
//     // Move camera to follow the marker
//     if (mapController != null) {
//       mapController!.animateCamera(CameraUpdate.newLatLngZoom(position, zoomLevel.value));
//     }
//   }
//
//   /// Starts the playback animation with fixed 10-second intervals
//   void startPlayback() async {
//     if (playbackPoints.isEmpty) {
//       final points = await fetchHistoricalLatLngRoute();
//       setPlaybackPoints(points);
//       if (points.isEmpty) return;
//     }
//
//     if (isPlaying.value) return;
//     isPlaying.value = true;
//
//     playbackTimer?.cancel();
//     playbackTimer = Timer.periodic(
//       const Duration(seconds: 2), // Fixed 10-second interval
//           (timer) {
//         if (currentPlaybackIndex.value < playbackPoints.length - 1) {
//           currentPlaybackIndex.value++;
//           _updatePlaybackMarker(playbackPoints[currentPlaybackIndex.value]);
//         } else {
//           stopPlayback();
//           Get.snackbar('Playback', 'Playback completed.');
//         }
//       },
//     );
//   }
//
//   /// Stops or pauses playback
//   void stopPlayback() {
//     isPlaying.value = false;
//     playbackTimer?.cancel();
//   }
//
//   /// Resets playback to the beginning
//   void resetPlayback() {
//     stopPlayback();
//     currentPlaybackIndex.value = 0;
//     if (playbackPoints.isNotEmpty) {
//       _updatePlaybackMarker(playbackPoints.first);
//     }
//   }
//
//   /// Draws the polyline in snake style
//   Future<void> drawPolylineSnakeStyle(List<LatLngModel> points) async {
//     if (points.isEmpty) return;
//
//     _historicalPositions = points.map((point) => point.toLatLng()).toList();
//     _updatePolyline(_historicalPositions);
//
//     if (_historicalPositions.isNotEmpty && mapController != null) {
//       final bounds = _boundsFromLatLngList(_historicalPositions);
//       await mapController!.animateCamera(
//         CameraUpdate.newLatLngBounds(bounds, 50.0),
//       );
//     }
//   }
//
//   /// Updates the polyline with the given points
//   void _updatePolyline(List<LatLng> points) {
//     polylines.assignAll({
//       Polyline(
//         polylineId: const PolylineId('vehicle_path'),
//         points: points,
//         color: Colors.blue,
//         width: 4,
//         geodesic: true,
//       ),
//     });
//   }
//
//   /// Calculates bounds for a list of LatLng points
//   LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
//     double? x0, x1, y0, y1;
//     for (LatLng latLng in list) {
//       if (x0 == null) {
//         x0 = x1 = latLng.latitude;
//         y0 = y1 = latLng.longitude;
//       } else {
//         if (latLng.latitude > x1!) x1 = latLng.latitude;
//         if (latLng.latitude < x0) x0 = latLng.latitude;
//         if (latLng.longitude > y1!) y1 = latLng.longitude;
//         if (latLng.longitude < y0!) y0 = latLng.longitude;
//       }
//     }
//     return LatLngBounds(
//       northeast: LatLng(x1!, y1!),
//       southwest: LatLng(x0!, y0!),
//     );
//   }
//
//   /// Toggles between normal and satellite map types
//   void toggleMapType() {
//     mapType.value = mapType.value == MapType.normal
//         ? MapType.satellite
//         : MapType.normal;
//   }
//
//   /// Initializes the location and vehicle data
//   Future<void> initializeLocation(Items vehicle) async {
//     try {
//       isLoading.value = true;
//       statusMessage.value = 'Checking permissions...';
//
//       final hasPermission = await _checkLocationPermission();
//       if (!hasPermission) {
//         statusMessage.value = 'Location permission denied';
//         isLoading.value = false;
//         Get.snackbar('Error', 'Location permission is required.');
//         return;
//       }
//
//       statusMessage.value = 'Getting current location...';
//       await getCurrentLocation(vehicle);
//       await updateVehiclePosition();
//
//       statusMessage.value = 'Ready';
//       isLoading.value = false;
//     } catch (e) {
//       statusMessage.value = 'Error: ${e.toString()}';
//       isLoading.value = false;
//       Get.snackbar('Error', 'Initialization failed: $e');
//     }
//   }
//
//   /// Starts periodic tracking of vehicle position
//   void startTracking() {
//     _trackingTimer?.cancel();
//     _trackingTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
//       await updateVehiclePosition();
//     });
//   }
//
//   /// Updates the vehicle position from the API
//   Future<void> updateVehiclePosition() async {
//     try {
//       final token = await SharedPrefHelper.getToken();
//       if (token == null) {
//         Get.snackbar('Error', 'Session expired. Please login again.');
//         return;
//       }
//
//       final response = await AuthService.getLiveDevicesData('en', token).timeout(
//         const Duration(seconds: 7),
//         onTimeout: () {
//           throw TimeoutException('API request timed out');
//         },
//       );
//
//       print("Responseeee===="+response.body);
//
//
//       final data = jsonDecode(response.body);
//
//
//       if (data['items'] != null && data['items'] is List && data['items'].isNotEmpty) {
//
//         final liveTracking = data['items'].firstWhere(
//               (v) => v['id'] == _vehicleId,
//           orElse: () => null,
//         );
//
//         if (liveTracking != null) {
//           final double lat = (liveTracking['lat'] ?? 0).toDouble();
//           final double lng = (liveTracking['lng'] ?? 0).toDouble();
//
//
//           print("response==========="+lat.toString());
//
//           final newPosition = LatLng(lat, lng);
//
//           _historicalPositions.add(newPosition);
//           _updatePolyline(_historicalPositions);
//           _updateVehicleMarker(vehicle, newPosition);
//           _updateVehicleStatus(vehicle);
//
//
//           print('Lat: $lat, Lng: $lng');
//         }
//
//
//
//
//
//
//
//
//       } else {
//         print("No items found");
//       }
//
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to update vehicle position: $e');
//     }
//   }
//
//   /// Updates the vehicle marker on the map
//   void _updateVehicleMarker(Items vehicleData, LatLng newPosition) {
//
//
//     markers.removeWhere((m) => m.markerId.value == 'vehicle_position');
//     markers.add(
//       Marker(
//         markerId: const MarkerId('vehicle_position'),
//         position: newPosition,
//         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
//         infoWindow: InfoWindow(
//           title: vehicle.name ?? 'Vehicle',
//           snippet: positions.isNotEmpty && currentPlaybackIndex.value < positions.length
//               ? 'Time: ${positions[currentPlaybackIndex.value].time}'
//               : null,
//         ),
//       ),
//     );
//
//
//     // final updatedMarkers = Set<Marker>.from(markers);
//     // updatedMarkers.removeWhere((marker) => marker.markerId.value == 'vehicle_position');
//     //
//     // updatedMarkers.add(
//     //   Marker(
//     //     markerId: const MarkerId('vehicle_position'),
//     //     position: newPosition,
//     //     infoWindow: InfoWindow(title: vehicleData.name ?? 'Vehicle'),
//     //     icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
//     //     rotation: (vehicleData.course as num?)?.toDouble() ?? 0,
//     //     anchor: const Offset(0.5, 0.5),
//     //     flat: true,
//     //   ),
//     // );
//
//   }
//
//   /// Updates vehicle status data
//   void _updateVehicleStatus(Items vehicle) {
//     vehicleSpeed.value = vehicle.speed?.toDouble() ?? 0;
//     vehicleAddress.value = vehicle.address ?? 'Unknown location';
//     engineStatus.value = vehicle.engineStatus ?? false;
//     vehicleStatus.value = vehicle.online == 'online' ? 'Online' : 'Offline';
//   }
//
//   /// Checks location permissions
//   Future<bool> _checkLocationPermission() async {
//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       Get.snackbar('Error', 'Location services are disabled.');
//       return false;
//     }
//
//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         Get.snackbar('Error', 'Location permission denied.');
//         return false;
//       }
//     }
//     if (permission == LocationPermission.deniedForever) {
//       Get.snackbar('Error', 'Location permission permanently denied.');
//       return false;
//     }
//     return true;
//   }
//
//   /// Gets the current location of the vehicle
//   Future<void> getCurrentLocation(Items vehicle) async {
//     try {
//       final newLocation = LatLng(
//         vehicle.deviceData?.traccar?.lastValidLatitude ?? 0.0,
//         vehicle.deviceData?.traccar?.lastValidLongitude ?? 0.0,
//       );
//       currentLocation.value = newLocation;
//
//       cameraPosition.value = CameraPosition(
//         target: newLocation,
//         zoom: zoomLevel.value,
//       );
//
//       markers.removeWhere((marker) => marker.markerId.value == 'current_location');
//       markers.add(
//         Marker(
//           markerId: const MarkerId('current_location'),
//           position: newLocation,
//           infoWindow: const InfoWindow(title: 'Your Location'),
//           icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
//         ),
//       );
//
//       if (mapController != null) {
//         await mapController!.animateCamera(
//           CameraUpdate.newCameraPosition(cameraPosition.value),
//         );
//       }
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to get location: $e');
//     }
//   }
//
//   /// Handles map creation
//   void onMapCreated(GoogleMapController controller) {
//     mapController = controller;
//     if (currentLocation.value != null) {
//       controller.animateCamera(
//         CameraUpdate.newCameraPosition(CameraPosition(
//           target: currentLocation.value!,
//           zoom: zoomLevel.value,
//         )),
//       );
//     }
//   }
//
//   /// Zooms in the map
//   Future<void> zoomIn() async {
//     zoomLevel.value = (zoomLevel.value + 1).clamp(0, 20);
//     await mapController?.animateCamera(CameraUpdate.zoomTo(zoomLevel.value));
//   }
//
//   /// Zooms out the map
//   Future<void> zoomOut() async {
//     zoomLevel.value = (zoomLevel.value - 1).clamp(0, 20);
//     await mapController?.animateCamera(CameraUpdate.zoomTo(zoomLevel.value));
//   }
//
//   @override
//   void onClose() {
//     _trackingTimer?.cancel();
//     playbackTimer?.cancel();
//     mapController?.dispose();
//     super.onClose();
//   }
// }
//
// class LatLngModel {
//   final double latitude;
//   final double longitude;
//
//   LatLngModel({required this.latitude, required this.longitude});
//   LatLng toLatLng() => LatLng(latitude, longitude);
//
//   @override
//   String toString() => 'LatLngModel(lat: $latitude, lng: $longitude)';
// }
//
//
//

// Controller class for managing all the logic

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/networking/dio_interceptor.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

import '../../routes/app_pages.dart';

class TrackController extends GetxController {
  late final Items? vehicle;
  final isLoading = false.obs;
  final errorMessage = RxString('');
  final ApiClient _apiClient = ApiClient();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    vehicle = args["vehicle"];
    print("Vehicle data fetched in track screen ::: ${vehicle?.toJson()}");
    if (vehicle?.id != null) {
      getLatestUpdate(vehicle!.id ?? 0);
    }
  }

  // Helper methods
  Future<String> _getValidToken() async {
    final token = SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }

  Future<void> getLatestUpdate(int vehicleId) async {
    try {
      _setLoadingState(true);
      final token = await _getValidToken();
      print("Login token vehicle info ::: $token");

      final response = await _apiClient.getLatestDevices("en", token, vehicleId);
      print("Latest data fetched in track screen ::: ${response.toJson()}");
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(title: 'Timeout', message: 'Request took too long');
    } catch (e) {
      _handleError(e);
    } finally {
      _setLoadingState(false);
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

  GoogleMapController? mapController;

  // Vehicle data
  final String vehicleNumber = 'TN38CB8862';
  final String driverName = 'math Mahal';
  final String driverCode = 'Rting-ABCD';
  final double currentSpeed = 27.0;
  final double distanceTraveled = 0.00;
  final List<double> ratings = [4, 3, 7, 5, 2];

  // Location data
  final String currentAddress =
      'National Highway 544, Coimbatore 638405, Pallampatti, India, Tamil Nadu';
  final String deviceTime = 'Jul 08,2025, 04:32:17 PM';
  final String serverTime = 'Jul 08,2025, 04:32:17 PM';

  // Status data
  final Map<String, String> vehicleStatus = {
    'Running': '00:00:00 Hrs',
    'Stop': '00:00:00 Hrs',
    'Idle': '00:00:00 Hrs',
    'Inactive': '00:00:00 Hrs',
  };

  // Map configuration
  static const CameraPosition initialPosition = CameraPosition(
    target: LatLng(11.1085, 77.3411), // Coimbatore coordinates
    zoom: 14.0,
  );

  // Markers
  Set<Marker> get markers => {
        Marker(
          markerId: MarkerId('vehicle'),
          position: LatLng(11.1085, 77.3411),
          infoWindow: InfoWindow(title: vehicleNumber),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      };

  // Route polylines
  Set<Polyline> get polylines => {
        Polyline(
          polylineId: PolylineId('route'),
          points: [
            LatLng(11.1085, 77.3411),
            LatLng(11.1095, 77.3421),
            LatLng(11.1105, 77.3431),
          ],
          color: Colors.blue,
          width: 4,
        ),
      };

  // Location labels
  final List<Map<String, dynamic>> locationLabels = [
    {
      'name': 'Pennampalayam',
      'position': {'top': 120.0, 'left': 20.0}
    },
    {
      'name': 'NEHRU NAGAR',
      'position': {'top': 160.0, 'right': 80.0}
    },
    {
      'name': 'ANNAMALAIVAR NAGAR',
      'position': {'bottom': 180.0, 'left': 40.0}
    },
  ];

  // Action buttons configuration
  final List<Map<String, dynamic>> actionButtons = [
    {'icon': Icons.battery_4_bar_sharp, 'status': '33%', 'label': 'Dev Battery'},
    {'icon': FontAwesomeIcons.carBattery, 'status': '0 V', 'label': 'Car Battery'},
    {'icon': FontAwesomeIcons.satellite, 'status': '12', 'label': 'Satellite'},
    {'icon': FontAwesomeIcons.gasPump, 'status': 'N/A', 'label': 'Fuel'},
    {'icon': FontAwesomeIcons.arrowsToCircle, 'status': '0.0', 'label': 'Accuracy'},
    {'icon': FontAwesomeIcons.temperatureHalf, 'status': 'N/A', 'label': 'Temp'},
    {'icon': FontAwesomeIcons.route, 'status': 'true', 'label': 'Movement'},
    {'icon': FontAwesomeIcons.route, 'status': 'N/A', 'label': 'Movement'},
  ];

  // Bottom navigation items
  final List<Map<String, dynamic>> bottomNavItems = [
    {'icon': Icons.location_on, 'label': 'Live', 'color': Colors.red, 'isSelected': true},
    {
      'icon': Icons.play_arrow,
      'label': 'History',
      'color': Colors.grey,
      'isSelected': false
    },
    {
      'icon': Icons.notifications,
      'label': 'Alerts',
      'color': Colors.grey,
      'isSelected': false
    },
    {
      'icon': FontAwesomeIcons.barChart,
      'label': 'Reports',
      'color': Colors.grey,
      'isSelected': false
    },
  ];

  // Status indicators with colors
  final List<Map<String, dynamic>> statusIndicators = [
    {'label': 'Running', 'time': '00:00:00 Hrs', 'color': Colors.green},
    {'label': 'Stop', 'time': '00:00:00 Hrs', 'color': Colors.orange},
    {'label': 'Idle', 'time': '00:00:00 Hrs', 'color': Colors.amber},
    {'label': 'Inactive', 'time': '00:00:00 Hrs', 'color': Colors.blue},
  ];

  final List<Map<String, dynamic>> optionContainer = [
    {'label': "Update\nIcon", 'image': "assets/images/car1.png"},
    {'label': "Fuel Cost\n Per Liter", 'image': "assets/images/enginecost.png"},
    {'label': "Update\nOdometer", 'image': "assets/images/odometer.png"},
    {'label': "Mileage\n Per Liter", 'image': "assets/images/mileage.png"},
    {'label': "Call\nDriver", 'image': "assets/images/telephone-call.png"},
    {'label': "Update\nEngine", 'image': "assets/images/update_engi.png"},
    {'label': "Share\nLocation", 'image': "assets/images/placeholder.png"},
    {'label': "Add\nGeofence", 'image': "assets/images/map.png"},
    {'label': "Add\nGroup", 'image': "assets/images/team.png"},
    {'label': "Add\nReminder", 'image': "assets/images/reminder.png"},
    {'label': "overspeed\nLimit", 'image': "assets/images/overspeed.png"},
    {'label': "Engine\ncost", 'image': "assets/images/carengine.png"},
    {'label': "Street\nView", 'image': "assets/images/streetview_icon.png"},
    {'label': "Upload\nDocs", 'image': "assets/images/document.png"},
  ];

  // Methods for handling user interactions
  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void onBackPressed(BuildContext context) {
    Navigator.pop(context);
  }

  void onFavoritePressed() {
    // Handle favorite action
    print('Favorite pressed');
  }

  void onMorePressed() {
    // Handle more options
    print('More options pressed');
  }

  void onMyLocationPressed() {
    // Handle my location
    mapController?.animateCamera(
      CameraUpdate.newLatLng(LatLng(11.1085, 77.3411)),
    );
  }

  void onLayersPressed() {
    // Handle map layers
    print('Map layers pressed');
  }

  void onActionButtonPressed(String label) {
    // Handle action button press
    print('$label button pressed');
  }

  void onBottomNavItemPressed(String label) {
    if (label == 'History') {
      Get.toNamed(Routes.routePlayScreen, arguments: {
        "id": vehicle?.id,
        'name': vehicle?.name,
      });
    }
    // Handle bottom navigation
    print('$label navigation pressed');
  }

  void onSpeedometerPressed() {
    // Handle speedometer tap
    print('Speedometer pressed');
  }
}
