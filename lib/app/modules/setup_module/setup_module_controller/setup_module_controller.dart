import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class SetupModuleController extends GetxController {
  // Dropdown selections
  var selectedDistanceUnit = "Kilometer".obs;
  var selectedCapacityUnit = "Liter".obs;
  var selectedAltitudeUnit = "Meter".obs;
  var selectedWeekday = "Monday".obs;
  var selectedTimezone = "UTC +12:00".obs;

  // Dropdown options
  final distanceUnits = ["Kilometer", "Mile"];
  final capacityUnits = ["Liter", "Gallon"];
  final altitudeUnits = ["Meter", "Feet"];
  final weekdays = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
  final timezones = [
    "UTC +00:00",
    "UTC +05:30",
    "UTC +12:00",
    "UTC -05:00",
  ];

  @override
  void onInit() {
    super.onInit();
  }

  void saveData() {
    debugPrint(selectedDistanceUnit.value);
    debugPrint(selectedCapacityUnit.value);
    debugPrint(selectedAltitudeUnit.value);
    debugPrint(selectedAltitudeUnit.value);
    debugPrint(selectedAltitudeUnit.value);
    Get.snackbar("Success", "Settings saved successfully", snackPosition: SnackPosition.TOP);
  }
}
