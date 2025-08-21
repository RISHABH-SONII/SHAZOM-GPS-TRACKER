import 'dart:io';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class Utils {
  static String appId = '12';
  static String timeformat = "12 Hours";
  static String role = "";
  static bool video = false;
  static double lat = 0;
  static double lng = 0;
  static String vehicleicon = "Small";
  static var platform;
  static String currentLanguage = 'en';

  // static String baseUrl = '139.59.62.98:8082';
  static String baseUrl = '';
  static String apiBaseUrl = 'https://139.59.62.98:8082';
  static String socketBaseUrl = 'wss://139.59.62.98:8082/api/socket';

  // static String socketBaseUrl = 'wss://139.59.62.98:8082/api/socket';
  static String socketBaseUrlserver2 =
      'wss://app2.multitrack.in:8082/api/socket';
  static MapType mapType = MapType.normal;
  static String fuelUnit = "Liter";
  static String measurement = "kmph";
  static String currency = "INR";
  static bool livepagetrail = false;
  static String distanceType = "km";
  static double zoomLevel = 15;
  static String fuelreading = "Sensor";
  static Color routecolor = Color(0xffF84A67);

  Future<Position> getGeoLocationPositionTwo(BuildContext context) async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      Navigator.pop(context);
      bool val = await showAlertDialog(context: context);
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    return Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  static num radsToDegrees(num rad) {
    return (rad * 180.0) / pi;
  }

  static num getRotation(LatLng start, LatLng end) {
    double latDifference = (start.latitude - end.latitude).abs();
    double lngDifference = (start.longitude - end.longitude).abs();
    num rotation = -1;

    if (start.latitude < end.latitude && start.longitude < end.longitude) {
      rotation = radsToDegrees(atan(lngDifference / latDifference)).toDouble();
    } else if (start.latitude >= end.latitude &&
        start.longitude < end.longitude) {
      rotation = (90 - radsToDegrees(atan(lngDifference / latDifference)) + 90)
          .toDouble();
    } else if (start.latitude >= end.latitude &&
        start.longitude >= end.longitude) {
      rotation =
          (radsToDegrees(atan(lngDifference / latDifference)) + 180).toDouble();
    } else if (start.latitude < end.latitude &&
        start.longitude >= end.longitude) {
      rotation = (90 - radsToDegrees(atan(lngDifference / latDifference)) + 270)
          .toDouble();
    }

    return rotation;
  }

  showAlertDialog({
    BuildContext? context,
  }) async {
    if (!Platform.isIOS) {
      return await showCupertinoDialog(
        context: context!,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Location Services Disabled'),
          content:
          const Text('You need to enable location services in setting'),
          actions: <Widget>[
            CupertinoDialogAction(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            CupertinoDialogAction(
              child: const Text('Setting'),
              onPressed: () {
                openAppSettings();
                Navigator.of(context).pop(false);
              },
            ),
          ],
        ),
      );
    }
  }
}
