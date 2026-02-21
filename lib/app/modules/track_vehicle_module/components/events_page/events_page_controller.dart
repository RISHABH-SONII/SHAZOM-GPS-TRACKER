import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../data_models/device_history/device_history_model.dart';
import '../../../../networking/api_client.dart';
import '../../../../utils/SharedPrefHelper.dart';
import '../../../../utils/snackBar.dart';

class EventsPageController extends GetxController {
  final ApiClient _apiClient = ApiClient();
  int? deviceId;
  String? deviceName;

  RxBool isLoading = false.obs;
  RxList<HistoryModel> data = <HistoryModel>[].obs;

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
      deviceName = args['name'];
    }
  }

  // ---------- UI formatting ----------
  static final _dateFmt = DateFormat('yyyy-MM-dd'); // R2 #14: cached
  String formatDateForUI(DateTime d) => _dateFmt.format(d);

  String formatTimeForUI(BuildContext context, TimeOfDay? t) {
    if (t == null) return '—';
    return MaterialLocalizations.of(context)
        .formatTimeOfDay(t, alwaysUse24HourFormat: false);
  }

  // ---------- Storage formatting ----------
  String storageDate(DateTime d) => _dateFmt.format(d);

  String storageFromTime() => _timeToHmsOrDefault(fromTime.value, '00:00:01');

  String storageToTime() => _timeToHmsOrDefault(toTime.value, '23:59:59');

  String _timeToHmsOrDefault(TimeOfDay? t, String fallback) {
    if (t == null) return fallback;
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    if (h == "00" && m == "00") return "00:00:01"; // enforce your 1-second offset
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
      SnackBarHelper.showSnackbar(title: "Oops", message: "Device Id is not provided");
      return;
    }

    final fromDT = DateTime.parse('$fromDateStr ${fromTimeStr.substring(0, 5)}:00');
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
    final userApiHash = SharedPrefHelper.getToken();
    if (userApiHash == null || userApiHash.isEmpty) {
      SnackBarHelper.showSnackbar(title: 'Session', message: 'Please login again.');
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

      if (response != null) {
        final parsed = HistoryModel.fromJson(response);
        data.assign(parsed);
        debugPrint("Fetched ${data.length} outer items");
      } else {
        data.clear();
      }
    } catch (e) {
      debugPrint("error ::: $e");
      SnackBarHelper.showSnackbar(title: "Error", message: "Failed to fetch history");
      data.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
