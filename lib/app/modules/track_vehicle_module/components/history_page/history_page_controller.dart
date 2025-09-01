// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// class HistoryPageController extends GetxController{
//
//
//   @override
//   void onInit() {
//     super.onInit();
//     loadHistoryData();
//   }
//
//   // First Row - Date & Time
//   var fromDate = DateTime.now().obs;
//   var fromTime = TimeOfDay.now().obs;
//
//   // Second Row - Date & Time
//   var toDate = DateTime.now().obs;
//   var toTime = TimeOfDay.now().obs;
//
//   // === UI Formatting ===
//   String formatDateForUI(DateTime date) {
//     return "${date.year}-${date.month.toString().padLeft(2, "0")}-${date.day.toString().padLeft(2, "0")}";
//   }
//
//   String formatTimeForUI(TimeOfDay time) {
//     final hour = time.hour.toString().padLeft(2, "0");
//     final minute = time.minute.toString().padLeft(2, "0");
//     return "$hour:$minute";
//   }
//
//   // === Storage Formatting ===
//   String formatDateForApi(DateTime date) {
//     return "${date.year}-${date.month.toString().padLeft(2, "0")}-${date.day.toString().padLeft(2, "0")}";
//   }
//
//   String formatTimeForApi(TimeOfDay time, {bool isFrom = true}) {
//     final hour = time.hour.toString().padLeft(2, "0");
//     final minute = time.minute.toString().padLeft(2, "0");
//
//     // Add seconds based on from/to
//     if (isFrom) {
//       return "$hour:$minute:01"; // example: 02:28:01
//     } else {
//       return "$hour:$minute:59"; // example: 04:00:59
//     }
//   }
//
//   String formatTime12(BuildContext context, TimeOfDay t) {
//     return MaterialLocalizations.of(context)
//         .formatTimeOfDay(t, alwaysUse24HourFormat: false); // 12h with AM/PM
//   }
//
//
//   // === Example: Get API payload ===
//   Map<String, dynamic> getHistoryRequestPayload() {
//     return {
//       "fromDate": formatDateForApi(fromDate.value),
//       "toDate": formatDateForApi(toDate.value),
//       "fromTime": formatTimeForApi(fromTime.value, isFrom: true),
//       "toTime": formatTimeForApi(toTime.value, isFrom: false),
//     };
//   }
//
//
//   Future<void> loadHistoryData() async {
//
//   }
//
// }

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
// import 'package:shazomgps/app/utils/snackBar.dart';
//
// class HistoryPageController extends GetxController {
//   // Defaults: today, full-day window
//   final Rx<DateTime> fromDate = DateTime.now().obs;
//   final Rx<DateTime> toDate = DateTime.now().obs;
//
//   // If user never picks time, we’ll use full-day bounds for storage.
//   final Rx<TimeOfDay?> fromTime = Rx<TimeOfDay?>(null);
//   final Rx<TimeOfDay?> toTime = Rx<TimeOfDay?>(null);
//
//   // ---------- UI formatting ----------
//   String formatDateForUI(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
//
//   // Show 12h with AM/PM, regardless of device setting
//   String formatTimeForUI(BuildContext context, TimeOfDay? t) {
//     if (t == null) return '—'; // not picked yet
//     return MaterialLocalizations.of(context)
//         .formatTimeOfDay(t, alwaysUse24HourFormat: false);
//   }
//
//   // ---------- Storage formatting ----------
//   String storageDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
//
//   // If user didn’t pick: return the day-bounds you requested
//   String storageFromTime() => _timeToHmsOrDefault(fromTime.value, '00:00:01');
//
//   String storageToTime() => _timeToHmsOrDefault(toTime.value, '23:59:59');
//
//   // Convert TimeOfDay -> HH:mm:ss
//   String _timeToHmsOrDefault(TimeOfDay? t, String fallback) {
//     if (t == null) return fallback;
//     final h = t.hour.toString().padLeft(2, '0');
//     final m = t.minute.toString().padLeft(2, '0');
//     return '$h:$m:00';
//   }
//
//   void vaildateData(String fromDate, String toDate, String fromTime,
//       String toTime, String deviceId){
//
//     if(fromDate == null || fromDate.isEmpty){
//       SnackBarHelper.showSnackbar(title: "Oops", message: "Please select start date first");
//       print("from date is not selected");
//     }
//     if(toDate == null || toDate.isEmpty){
//       SnackBarHelper.showSnackbar(title: "Oops", message: "Please select end date first");
//       print("to date is not selected");
//     }
//     if(fromTime == null || fromTime.isEmpty){
//       SnackBarHelper.showSnackbar(title: "Oops", message: "Please select start time first");
//       print("from time is not selected");
//     }
//     if(toTime == null || toTime.isEmpty){
//       SnackBarHelper.showSnackbar(title: "Oops", message: "Please select end time first");
//       print("to time is not selected");
//     }
//     if(deviceId == null || deviceId.isEmpty){
//       SnackBarHelper.showSnackbar(title: "Oops", message: "Device Id is not provided");
//       print("device id not found");
//     }
//     else{
//       getHistory(fromDate, toDate, fromTime, toTime, deviceId);
//     }
//   }
//
//   Future<void> getHistory(String fromDate, String toDate, String fromTime,
//       String toTime, String deviceId) async {
//     final userApiHash = SharedPrefHelper.getToken();
//
//
//   }
//
// }
//
//
// // Example: build the payload you’ll send to API
// // Map<String, String> buildHistoryQuery() {
// //   return {
// //     'from_date': storageDate(fromDate.value),
// //     'to_date'  : storageDate(toDate.value),
// //     'from_time': storageFromTime(),
// //     'to_time'  : storageToTime(),
// //   };
// // }

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:shazomgps/app/data_models/device_history/device_history_model.dart';
// import 'package:shazomgps/app/networking/api_client.dart';
// import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
// import 'package:shazomgps/app/utils/snackBar.dart';
//
// class HistoryPageController extends GetxController {
//   final ApiClient _apiClient = ApiClient();
//   int? deviceId;
//
//   @override
//   void onInit() {
//     // TODO: implement onInit
//     super.onInit();
//     final args = Get.arguments;
//     if (args != null) {
//       deviceId = args['id'];
//     }
//   }
//
//   RxList<OuterItems> data = <OuterItems>[].obs;
//
//
//   // Defaults: today, full-day window
//   final Rx<DateTime> fromDate = DateTime
//       .now()
//       .obs;
//   final Rx<DateTime> toDate = DateTime
//       .now()
//       .obs;
//
//   // If user never picks time, we’ll use full-day bounds for storage.
//   final Rx<TimeOfDay?> fromTime = Rx<TimeOfDay?>(null);
//   final Rx<TimeOfDay?> toTime = Rx<TimeOfDay?>(null);
//
//   // ---------- UI formatting ----------
//   // (You asked to show date as yyyy-MM-dd in UI as well)
//   String formatDateForUI(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
//
//   // Show 12h with AM/PM, regardless of device setting
//   String formatTimeForUI(BuildContext context, TimeOfDay? t) {
//     if (t == null) return '—';
//     return MaterialLocalizations.of(context)
//         .formatTimeOfDay(t, alwaysUse24HourFormat: false);
//   }
//
//   // ---------- Storage formatting ----------
//   String storageDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
//
//   String storageFromTime() => _timeToHmsOrDefault(fromTime.value, '00:00:01');
//
//   String storageToTime() => _timeToHmsOrDefault(toTime.value, '23:59:59');
//
//   // Convert TimeOfDay -> HH:mm:ss (seconds fixed to :00)
//   String _timeToHmsOrDefault(TimeOfDay? t, String fallback) {
//     if (t == null) return fallback;
//     final h = t.hour.toString().padLeft(2, '0');
//     final m = t.minute.toString().padLeft(2, '0');
//     return '$h:$m:00';
//   }
//
//   /// Validate + trigger API
//   Future<void> validateAndSubmit({required int deviceId}) async {
//     final fromDateStr = storageDate(fromDate.value);
//     final toDateStr = storageDate(toDate.value);
//     final fromTimeStr = storageFromTime();
//     final toTimeStr = storageToTime();
//
//     // Basic field checks
//     if (fromDateStr.isEmpty) {
//       SnackBarHelper.showSnackbar(
//           title: "Oops", message: "Please select start date first");
//       return;
//     }
//     if (toDateStr.isEmpty) {
//       SnackBarHelper.showSnackbar(
//           title: "Oops", message: "Please select end date first");
//       return;
//     }
//     if (fromTimeStr.isEmpty) {
//       SnackBarHelper.showSnackbar(
//           title: "Oops", message: "Please select start time first");
//       return;
//     }
//     if (toTimeStr.isEmpty) {
//       SnackBarHelper.showSnackbar(
//           title: "Oops", message: "Please select end time first");
//       return;
//     }
//     if (deviceId == null) {
//       SnackBarHelper.showSnackbar(
//           title: "Oops", message: "Device Id is not provided");
//       return;
//     }
//
//     // Range checks (date)
//     final fromDT = DateTime.parse(
//         '$fromDateStr ${fromTimeStr.substring(
//             0, 5)}:00'); // yyyy-MM-dd HH:mm:ss
//     final toDT = DateTime.parse('$toDateStr ${toTimeStr.substring(0, 5)}:00');
//
//     if (fromDT.isAfter(toDT)) {
//       SnackBarHelper.showSnackbar(
//           title: "Oops", message: "Start datetime must be before end datetime");
//       return;
//     }
//
//     await getHistoryRecord(
//       fromDateStr,
//       toDateStr,
//       fromTimeStr,
//       toTimeStr,
//       deviceId,
//     );
//   }
//
//   Future<void> getHistoryRecord(String fromDate, String toDate, String fromTime,
//       String toTime, int deviceId,
//       {bool? snapToRoad = true}) async {
//     final userApiHash = await SharedPrefHelper.getToken(); // await it
//     if (userApiHash == null || userApiHash.isEmpty) {
//       SnackBarHelper.showSnackbar(
//           title: 'Session', message: 'Please login again.');
//       return;
//     }
//     try {
//       final response = await _apiClient.getHistory(
//         snapToRoad!,
//         "en",
//         userApiHash,
//         deviceId,
//         fromDate,
//         fromTime,
//         toDate,
//         toTime,
//       );
//
//       if (response['items'] != null && response["items"] is List) {
//         final parsed = (response["items"] as List)
//             .map((e) => OuterItems.fromJson(e))
//             .toList();
//
//         data.assignAll(parsed);
//         print("Fetched ${data.length} outer items");
//       } else {
//         data.clear();
//       }
//     } catch (e) {
//       SnackBarHelper.showSnackbar(
//           title: "Error", message: "Failed to fetch history");
//       data.clear();
//     }
//   }
//   }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shazomgps/app/data_models/device_history/device_history_model.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

class HistoryPageController extends GetxController {
  final ApiClient _apiClient = ApiClient();
  int? deviceId;

  RxBool isLoading = false.obs;
  RxList<OuterItems> data = <OuterItems>[].obs;

  // Defaults: today, full-day window
  final Rx<DateTime> fromDate = DateTime.now().obs;
  final Rx<DateTime> toDate = DateTime.now().obs;

  final Rx<TimeOfDay?> fromTime = const TimeOfDay(hour: 0, minute: 0).obs;
  final Rx<TimeOfDay?> toTime = const TimeOfDay(hour: 23, minute: 59).obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      deviceId = args['id'];
    }
  }

  // ---------- UI formatting ----------
  String formatDateForUI(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  String formatTimeForUI(BuildContext context, TimeOfDay? t) {
    if (t == null) return '—';
    return MaterialLocalizations.of(context)
        .formatTimeOfDay(t, alwaysUse24HourFormat: false);
  }

  // ---------- Storage formatting ----------
  String storageDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  String storageFromTime() => _timeToHmsOrDefault(fromTime.value, '00:00:01');

  String storageToTime() => _timeToHmsOrDefault(toTime.value, '23:59:59');

  String _timeToHmsOrDefault(TimeOfDay? t, String fallback) {
    if (t == null) return fallback;
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    if (h == "00" && m == "00")
      return "00:00:01"; // enforce your 1-second offset
    if (h == "23" && m == "59") return "23:59:59"; // enforce your 59s offset
    return '$h:$m:00';
  }

  /// Validate + trigger API
  Future<void> validateAndSubmit({required int deviceId}) async {
    final fromDateStr = storageDate(fromDate.value);
    final toDateStr = storageDate(toDate.value);
    final fromTimeStr = storageFromTime();
    final toTimeStr = storageToTime();

    if (fromDateStr.isEmpty ||
        toDateStr.isEmpty ||
        fromTimeStr.isEmpty ||
        toTimeStr.isEmpty) {
      SnackBarHelper.showSnackbar(
          title: "Oops", message: "Please select date & time properly");
      return;
    }
    if (deviceId == null) {
      SnackBarHelper.showSnackbar(
          title: "Oops", message: "Device Id is not provided");
      return;
    }

    final fromDT =
        DateTime.parse('$fromDateStr ${fromTimeStr.substring(0, 5)}:00');
    final toDT = DateTime.parse('$toDateStr ${toTimeStr.substring(0, 5)}:00');

    if (fromDT.isAfter(toDT)) {
      SnackBarHelper.showSnackbar(
          title: "Oops", message: "Start datetime must be before end datetime");
      return;
    }

    await getHistoryRecord(
      fromDateStr,
      toDateStr,
      fromTimeStr,
      toTimeStr,
      deviceId,
    );
  }

  Future<void> getHistoryRecord(
    String fromDate,
    String toDate,
    String fromTime,
    String toTime,
    int deviceId, {
    bool? snapToRoad = true,
  }) async {
    final userApiHash = await SharedPrefHelper.getToken();
    if (userApiHash == null || userApiHash.isEmpty) {
      SnackBarHelper.showSnackbar(
          title: 'Session', message: 'Please login again.');
      return;
    }
    try {
      isLoading.value = true;

      final response = await _apiClient.getHistory(
        snapToRoad!,
        "en",
        userApiHash,
        deviceId,
        fromDate,
        fromTime,
        toDate,
        toTime,
      );

      if (response['items'] != null && response["items"] is List) {
        final parsed = (response["items"] as List)
            .map((e) => OuterItems.fromJson(e))
            .toList();
        data.assignAll(parsed);
        print("Fetched ${data.length} outer items");
      } else {
        data.clear();
      }
    } catch (e) {
      SnackBarHelper.showSnackbar(
          title: "Error", message: "Failed to fetch history");
      data.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
