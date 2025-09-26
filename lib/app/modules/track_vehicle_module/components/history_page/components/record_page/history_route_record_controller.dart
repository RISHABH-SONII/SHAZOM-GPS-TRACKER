import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shazomgps/app/data_models/device_history/device_history_model.dart';

class HistoryRouteRecordController extends GetxController {
  int? deviceId;
  String? deviceName;
  List<InnerItems>? innerItems;

  bool get hasValidRoute => innerItems != null && innerItems!.length >= 2;

  int? topSpeed;
  dynamic? fuelConsumption;
  dynamic? driver;
  String? startTime;
  String? stopTime;
  double? routeLength;
  String? duration;
  int? status;

  int? altitude;
  double? latitude;
  double? longitude;


  //Common data out of items
  String? distanceSum;
  String? topSpeedDeviceData;
  String? moveDuration;
  String? stopDuration;
  String? engineHours;
  String? engineIdle;
  String? engineWork;
  dynamic? fuelConsumptionDeviceData;

  LatLng? startLocation;
  LatLng? endLocation;
  final startAddress = Rx<String>('Loading address...');
  final endAddress = Rx<String>('Loading address...');

  BitmapDescriptor? startMarkerIcon;
  BitmapDescriptor? endMarkerIcon;
  BitmapDescriptor? parkingMarkerIcon;
  BitmapDescriptor? greenFlagMarkerIcon;
  BitmapDescriptor? redFlagMarkerIcon;

  final isLoading = false.obs;
  final isGeocoding = false.obs;

  GoogleMapController? mapController;

  final polylines = <Polyline>{}.obs;
  final markers = <Marker>{}.obs;

  final Rx<MapType> mapType = MapType.normal.obs;
  final Rx<CameraPosition?> cameraPosition = Rx<CameraPosition?>(null);

  @override
  void onInit() async {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      deviceId = args['id'];
      deviceName = args['name'];
      innerItems = args['innerItems']; // This should be a list of InnerItems

      topSpeed = args['topSpeed'];
      fuelConsumption = args['fuelConsumption'];
      startTime = args['startTime'];
      stopTime = args['stopTime'];
      routeLength = args['routeLength'];
      duration = args['duration'];
      driver = args['driver'];
      status = args['status'];

      distanceSum = args["distanceSum"];
      topSpeedDeviceData = args['topSpeedDeviceData'];
      moveDuration = args['moveDuration'];
      stopDuration = args['stopDuration'];
      engineHours = args['engineHours'];
      engineIdle = args['engineIdle'];
      engineWork = args['engineWork'];
      fuelConsumptionDeviceData = args['fuelConsumptionDeviceData'];

      // Use the first point as initial camera position
      if (innerItems != null && innerItems!.isNotEmpty) {
        altitude = innerItems!.first.altitude;

        final firstLatitude = innerItems!.first.latitude;
        final firstLongitude = innerItems!.first.longitude;
        final lastLatitude = innerItems!.last.latitude;
        final lastLongitude = innerItems!.last.longitude;

        latitude = firstLatitude;
        longitude = firstLongitude;

        if (status == 3 || status == 4) {
          startLocation = LatLng(latitude!, longitude!);
          endLocation = LatLng(lastLatitude, lastLongitude);
        } else {
          //First item
          startLocation = getStartLocation();
          // Last item
          endLocation = getEndLocation();
        }
        
        // Use the first point as initial camera position - with null check
        if (startLocation != null) {
          cameraPosition.value = CameraPosition(
            target: startLocation!,
            zoom: 14,
          );
          await _geoCodeAddresses();
        } else {
          // Fallback to first item coordinates if startLocation is null
          cameraPosition.value = CameraPosition(
            target: LatLng(firstLatitude, firstLongitude),
            zoom: 14,
          );
        }
      } else {
        // Fallback position
        cameraPosition.value = const CameraPosition(
          target: LatLng(-18.017792, 178.576387),
          zoom: 14,
        );
      }

      await _loadCustomMarkers();
      _createPolylineAndMarkers();
    }
  }

  Future<void> _geoCodeAddresses() async {
    if (startLocation == null || endLocation == null) return;
    isGeocoding.value = true;
    try {
      final startPlaceMarks = await placemarkFromCoordinates(
          startLocation!.latitude, startLocation!.longitude);

      if (startPlaceMarks.isNotEmpty) {
        final placemarks = startPlaceMarks.first;
        startAddress.value = _formatAddress(placemarks);
      } else {
        startAddress.value = "Address Not Found";
      }

      final endPlaceMarks = await placemarkFromCoordinates(
          endLocation!.latitude, endLocation!.longitude);
      if (endPlaceMarks.isNotEmpty) {
        final placemarks = endPlaceMarks.first;
        endAddress.value = _formatAddress(placemarks);
      } else {
        endAddress.value = "Address Not Found";
      }
    } catch (e) {
      print('Geocoding error: $e');
      startAddress.value = 'Error loading address';
      endAddress.value = 'Error loading address';
    } finally {
      isGeocoding.value = false;
    }
  }

  String _formatAddress(Placemark placemark) {
    final addressParts = [
      placemark.street,
      placemark.subLocality,
      placemark.locality,
      placemark.administrativeArea,
      placemark.postalCode,
      placemark.country,
    ].where((part) => part != null && part.isNotEmpty).toList();
    return addressParts.join(', ');
  }

  LatLng? getStartLocation() {
    if (!hasValidRoute) return null;
    final firstItem = innerItems!.first;
    if (status == 3) {
      return LatLng(innerItems!.first.latitude, innerItems!.first.longitude);
    }
    return LatLng(firstItem.latitude, firstItem.longitude);
  }

  LatLng? getEndLocation() {
    if (!hasValidRoute) return null;
    final lastItem = innerItems!.last;
    return LatLng(lastItem.latitude, lastItem.longitude);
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

      parkingMarkerIcon = await _loadAndResizeMarker(
        "assets/images/carParkImage.png",
        70, // Slightly larger for better visibility
        70,
      );
      greenFlagMarkerIcon = await _loadAndResizeMarker(
        "assets/images/green-flag.png",
        70, // Slightly larger for better visibility
        70,
      );
      redFlagMarkerIcon = await _loadAndResizeMarker(
        "assets/images/red-flag.png",
        70, // Slightly larger for better visibility
        70,
      );
    } catch (e) {
      print("Error loading custom PNG markers: $e");
      // Fallback to default markers if assets fail to load
      startMarkerIcon =
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      endMarkerIcon =
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
      parkingMarkerIcon =
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
      greenFlagMarkerIcon =
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      redFlagMarkerIcon =
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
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

  void _createPolylineAndMarkers() {
    if (innerItems == null || innerItems!.isEmpty) return;

    // Create polyline points
    final polylinePoints = innerItems!
        .map((item) => LatLng(item.latitude, item.longitude))
        .toList();

    // Create polyline
    final polyline = Polyline(
      polylineId: PolylineId(
          'route_${deviceId}_${DateTime.now().millisecondsSinceEpoch}'),
      points: polylinePoints,
      color: Colors.blue,
      width: 2,
      geodesic: true,
    );

    // ✅ Replace instead of add
    polylines.value = {polyline};

    // Create markers set
    final markersSet = <Marker>{};

    if (status == 1) {
      // Driving mode - show start and end markers
      final startPoint = polylinePoints.first;
      final startMarker = Marker(
        markerId: MarkerId('start_${deviceId}'),
        position: startPoint,
        icon: startMarkerIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(title: 'Start Location'),
      );

      final endPoint = polylinePoints.last;
      final endMarker = Marker(
        markerId: MarkerId('end_${deviceId}'),
        position: endPoint,
        icon: endMarkerIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: 'End Location'),
      );

      markersSet.addAll({startMarker, endMarker});
    } else if (status == 2) {
      // Parking mode - show parking marker at the last position
      final parkingPoint = polylinePoints.last;
      final parkingMarker = Marker(
        markerId: MarkerId('parking_${deviceId}'),
        position: parkingPoint,
        icon: parkingMarkerIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: InfoWindow(title: 'Parking Location'),
      );
      markersSet.add(parkingMarker);
    } else if (status == 3) {
      final greenFlagPoint = polylinePoints.first;
      final greenFlagMarker = Marker(
        markerId: MarkerId('greenFlag_${deviceId}'),
        position: greenFlagPoint,
        icon: greenFlagMarkerIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(title: 'Starting Point Location'),
      );
      markersSet.add(greenFlagMarker);
    } else if (status == 4) {
      final redFlagPoint = polylinePoints.last;
      final redFlagMarker = Marker(
        markerId: MarkerId('redFlag_${deviceId}'),
        position: redFlagPoint,
        icon: redFlagMarkerIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: 'Starting Point Location'),
      );
      markersSet.add(redFlagMarker);
    }

    // ✅ Replace instead of addAll
    markers.value = markersSet;

    // // Create start marker
    // final startPoint = polylinePoints.first;
    // final startMarker = Marker(
    //   markerId: MarkerId('start_${deviceId}'),
    //   position: startPoint,
    //   icon: startMarkerIcon ??
    //       BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
    // );
    //
    // // Create end marker
    // final endPoint = polylinePoints.last;
    // final endMarker = Marker(
    //   markerId: MarkerId('end_${deviceId}'),
    //   position: endPoint,
    //   icon: endMarkerIcon ??
    //       BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    // );
    //
    // // ✅ Replace instead of addAll
    // markers.value = {startMarker, endMarker};
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    if (polylines.isNotEmpty) {
      final points = polylines.first.points;
      _fitPolylineBounds(points);
    }
  }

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
      final bounds = _createBounds(points);
      mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    }
  }

  LatLngBounds _createBounds(List<LatLng> points) {
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  // Method to geocode a specific location (useful if you need to geocode elsewhere)
  Future<String> geocodeLocation(LatLng location) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isNotEmpty) {
        return _formatAddress(placemarks.first);
      }
      return 'Address not found';
    } catch (e) {
      print('Geocoding error: $e');
      return 'Error loading address';
    }
  }
}
