import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

import '../../../utils/get_current_location.dart';

class ShowPointController extends GetxController {
  var geofenceList = <Geofence>[].obs;

  var isLoading = false.obs;
  var mapCenter = const gmaps.LatLng(23.2599, 77.4126).obs; // Bhopal coordinates
  final RxList<gmaps.LatLng> point = <gmaps.LatLng>[].obs;
  var nameError = RxString('');
  var descriptionsError = RxString('');
  gmaps.GoogleMapController? mapController;
  final RxSet<gmaps.Marker> markers = <gmaps.Marker>{}.obs;
  final RxBool isPolygonMode = true.obs;
  final RxString selectedArea = "BBOX 2".obs;

  // Initial camera position (India center)
  gmaps.LatLng initialPosition = gmaps.LatLng(20.5937, 78.9629);

  final nameController = TextEditingController();
  final descriptionsController = TextEditingController();

  // Save fetched address
  final RxString firstPointAddress = ''.obs;

  final List<Map<String, dynamic>> icons = [
    {"name": "Home", "icon": FluentIcons.home_24_regular},
    {"name": "Search", "icon": FluentIcons.search_24_regular},
    {"name": "Settings", "icon": FluentIcons.settings_24_regular},
    {"name": "Favorite", "icon": FluentIcons.heart_24_regular},
    {"name": "Alarm", "icon": FluentIcons.alert_24_regular},
    {"name": "Camera", "icon": FluentIcons.camera_24_regular},
    {"name": "Chat", "icon": FluentIcons.chat_24_regular},
    {"name": "Phone", "icon": FluentIcons.call_24_regular},
    {"name": "Map", "icon": FluentIcons.map_24_regular},
    {"name": "Lock", "icon": FluentIcons.lock_closed_24_regular},
    {"name": "Email", "icon": FluentIcons.mail_24_regular},
    {"name": "Wifi", "icon": FluentIcons.wifi_1_24_regular},
    {"name": "Bluetooth", "icon": FluentIcons.bluetooth_24_regular},
    {"name": "Battery", "icon": FluentIcons.access_time_20_filled},
    {"name": "Person", "icon": FluentIcons.person_24_regular},
    {"name": "Shopping Cart", "icon": FluentIcons.cart_24_regular},
    {"name": "Music", "icon": FluentIcons.music_note_2_24_regular},
    {"name": "Video", "icon": FluentIcons.video_24_regular},
    {"name": "Calendar", "icon": FluentIcons.calendar_24_regular},
    {"name": "Cloud", "icon": FluentIcons.cloud_24_regular},
    {"name": "Folder", "icon": FluentIcons.folder_24_regular},
    {"name": "File", "icon": FluentIcons.document_24_regular},
    {"name": "Download", "icon": FluentIcons.arrow_download_24_regular},
    {"name": "Upload", "icon": FluentIcons.arrow_upload_24_regular},
    {"name": "Delete", "icon": FluentIcons.delete_24_regular},
    {"name": "Edit", "icon": FluentIcons.edit_24_regular},
    {"name": "Save", "icon": FluentIcons.save_24_regular},
    {"name": "Send", "icon": FluentIcons.send_24_regular},
    {"name": "Location", "icon": FluentIcons.location_24_regular},
    {"name": "Notifications", "icon": FluentIcons.alert_24_regular},
  ];

  @override
  void onInit() {
    getCurrentLocation();
    point.clear();
    markers.clear();
    firstPointAddress.value = '';
    super.onInit();
  }

  @override
  void dispose() {
    point.clear();
    markers.clear();
    firstPointAddress.value = '';
    super.dispose();
  }

  getCurrentLocation() async {
    gmaps.LatLng? location = await LocationService.getCurrentLocation();
    initialPosition = location!;
  }

  void removeGeofence(String id) {
    geofenceList.removeWhere((geofence) => geofence.id == id);
  }

  void clearAllGeofences() {
    geofenceList.clear();
  }

  void onMapCreated(gmaps.GoogleMapController controller) {
    mapController = controller;
  }

  /// Fetch address from latitude & longitude
  Future<String> getAddressFromLatLng(gmaps.LatLng position) async {
    try {
      List<geocoding.Placemark> placemarks = await geocoding.placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        String address = "${placemark.name}, ${placemark.locality}, ${placemark.administrativeArea}, ${placemark.country}";
        return address;
      } else {
        return "Unknown location";
      }
    } catch (e) {
      debugPrint("Error fetching address: $e");
      return "Error fetching address";
    }
  }

  /// When user taps on map
  void onMapTapped(gmaps.LatLng position) async {
    point.clear();
    point.add(position);
    firstPointAddress.value = '';
    // Fetch address of first point
    String address = await getAddressFromLatLng(position);
    firstPointAddress.value = address;

    // Update marker with address
    markers.clear();
    markers.add(
      gmaps.Marker(
        markerId: const gmaps.MarkerId("1"),
        position: position,
        icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
          gmaps.BitmapDescriptor.hueGreen,
        ),
        infoWindow: gmaps.InfoWindow(
          title: "Selected Location",
          snippet: address,
        ),
      ),
    );
  }

  void close() {
    point.clear();
    markers.clear();
    firstPointAddress.value = '';
    Get.back();
  }

  void savepoint() {
    if (point.isEmpty) {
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
      'Saved ${point.first} \nAddress: ${firstPointAddress.value}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void save() {
    Get.snackbar(
      "Success",
      "Alert saved successfully!",
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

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
