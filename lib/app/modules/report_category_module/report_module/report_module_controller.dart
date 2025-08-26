import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shazomgps/app/data_models/raise_ticket_model/vehicle_model.dart';

class ReportModuleController extends GetxController {

  // Top bar
  final RxString reportCategoryName = 'N/A'.obs;
  final RxList<ReportEntry> allReports = <ReportEntry>[].obs;
  final RxList<ReportEntry> filteredReports = <ReportEntry>[].obs;

  // Export popup
  final RxBool showPopupMenu = false.obs;
  final RxString popupSelectedOption = ''.obs;

  // “Fake” input in the pill
  // final TextEditingController searchTextFieldController = TextEditingController();

  final searchEntry = "".obs;

  // Dialog search field
  final TextEditingController vehicleSearchController = TextEditingController();

  // Persisted selected vehicles
  final RxList<Vehicle> selectedVehicles = <Vehicle>[].obs;

  // For observing filtered list in dialog
  final RxList<Vehicle> filteredVehicles = <Vehicle>[].obs;

  // Full master list (replace with API data)
  final List<Vehicle> availableVehicles = [
    Vehicle(id: '1', number: 'TN37BR5099', type: '', location: ''),
    Vehicle(id: '2', number: 'MH12RK8741', type: '', location: ''),
    Vehicle(id: '3', number: 'BR09GB6140', type: '', location: ''),
    Vehicle(id: '4', number: 'UP66V2733', type: 'TIAGO', location: ''),
    Vehicle(id: '5', number: 'Truck', type: '', location: ''),
    Vehicle(id: '6', number: 'Lec', type: '', location: '6921'),
    Vehicle(id: '7', number: 'LEE3804', type: '', location: ''),
    Vehicle(id: '8', number: 'MP17G2865', type: '', location: ''),
    Vehicle(id: '9', number: '5612', type: '', location: ''),
    Vehicle(id: '10', number: '68080', type: '', location: ''),
    Vehicle(id: '11', number: 'KL45Q8460', type: '', location: ''),
  ];

  final RxString selectedPeriod = ''.obs;

  final List reportPeriod = [
    'Today',
    'Yesterday',
    'Week',
    'Month'
  ];

  final DateFormat fmt = DateFormat("dd MMM yyyy hh:mm a");

  // Keep canonical DateTimes
  final Rx<DateTime> fromDateTime = DateTime.now().obs;
  final Rx<DateTime> toDateTime   = DateTime.now().obs;

  // Text shown in UI (kept in sync below)
  final RxString fromDate = ''.obs;
  final RxString toDate   = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // safer args extraction
    final args = Get.arguments;
    final String? name = (args is Map) ? args['reportCategory'] as String? : null;
    reportCategoryName.value = (name == null || name.trim().isEmpty) ? 'N/A' : name.trim();

    // initialize filtered list
    filteredVehicles.assignAll(availableVehicles);

    fromDate.value = fmt.format(fromDateTime.value);
    toDate.value   = fmt.format(toDateTime.value);

    fillReports();
    filteredReports.assignAll(allReports);
  }

  @override
  void onClose() {
    searchEntry.value = "";
    vehicleSearchController.dispose();
    super.onClose();
  }


  // Search filter used by dialog input
  void filterVehicles(String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) {
      filteredVehicles.assignAll(availableVehicles);
      return;
    }
    filteredVehicles.assignAll(
      availableVehicles.where((v) =>
      v.number.toLowerCase().contains(query) ||
          v.type.toLowerCase().contains(query) ||
          v.location.toLowerCase().contains(query),
      ),
    );
  }

  void fillReports() {
    allReports.addAll([
      ReportEntry(
        id: "1",
        vehicleNumber: "TN37BR5099",
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        ignitionStatus: "Ignition On",
        location: "Coimbatore, TN",
      ),
      ReportEntry(
        id: "2",
        vehicleNumber: "MH12RK8741",
        timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        ignitionStatus: "Ignition Off",
        location: "Pune, MH",
      ),
      ReportEntry(
        id: "3",
        vehicleNumber: "BR09GB6140",
        timestamp: DateTime.now().subtract(const Duration(days: 5)),
        ignitionStatus: "Ignition On",
        location: "Patna, BR",
      ),
    ]);
  }

  void applyReportFilters() {

    if (selectedVehicles.isEmpty) {
      filteredReports.clear();
      return;
    }

    DateTime from = fromDateTime.value;
    DateTime to = toDateTime.value;

    final selectedVehicleNumbers =
    selectedVehicles.map((v) => v.number).toSet();

    final period = selectedPeriod.value;

    filteredReports.assignAll(allReports.where((r) {
      // 1. Vehicle filter
      if (!selectedVehicleNumbers.contains(r.vehicleNumber)) {
        return false;
      }

      // 2. Date range filter
      if (r.timestamp.isBefore(from) || r.timestamp.isAfter(to)) {
        return false;
      }

      // 3. Period filter
      if (period.isNotEmpty) {
        final now = DateTime.now();
        switch (period) {
          case 'Today':
            if (r.timestamp.day != now.day ||
                r.timestamp.month != now.month ||
                r.timestamp.year != now.year) {
              return false;
            }
            break;
          case 'Yesterday':
            final yesterday = now.subtract(const Duration(days: 1));
            if (r.timestamp.day != yesterday.day ||
                r.timestamp.month != yesterday.month ||
                r.timestamp.year != yesterday.year) {
              return false;
            }
            break;
          case 'Week':
            final weekAgo = now.subtract(const Duration(days: 7));
            if (r.timestamp.isBefore(weekAgo)) return false;
            break;
          case 'Month':
            final monthAgo = DateTime(now.year, now.month - 1, now.day);
            if (r.timestamp.isBefore(monthAgo)) return false;
            break;
        }
      }

      return true;
    }).toList());
  }

}

class ReportEntry {
  final String id;
  final String vehicleNumber;
  final DateTime timestamp;
  final String ignitionStatus;
  final String location;

  ReportEntry({
    required this.id,
    required this.vehicleNumber,
    required this.timestamp,
    required this.ignitionStatus,
    required this.location,
  });
}

