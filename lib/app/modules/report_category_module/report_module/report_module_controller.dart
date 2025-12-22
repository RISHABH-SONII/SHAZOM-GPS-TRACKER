import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_controller.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import '../../../theme/app_colors.dart';
import 'package:shazomgps/app/utils/snackBar.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart' as vehicle;


class ReportModuleController extends GetxController {

  final VehicleInfoController vehicleController = Get.find<VehicleInfoController>();

  // final selectedVehicle = Rxn<vehicle.Items>();
  final vehicleList = <vehicle.Items>[].obs;


  /// Arguments
  var reportTitle = ''.obs;
  var reportId = 0.obs;

  /// Dropdown lists
  var formats = ['HTML', 'XLS', 'PDF'].obs;

  /// Selected values
  var selectedFormat = 'PDF'.obs;

  /// Date range
  var fromDate = ''.obs;
  var toDate = ''.obs;

  var fromTime = '00:00:00'.obs;
  var toTime = '23:59:59'.obs;


  /// Device selection
  var selectedDevices = <vehicle.Items>[].obs;

  /// Scheduling
  TextEditingController emailController = TextEditingController();
  var schedulePeriods = ['Daily', 'Weekly'].obs;
  var selectedSchedulePeriods = <String>[].obs;
  var scheduleTime = '08:00 AM'.obs;

  /// State
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();

    // Get arguments from Get.toNamed()
    final args = Get.arguments;
    if (args != null && args is Map) {
      reportTitle.value = args['reportCategory'] ?? 'Report';
      reportId.value = args['reportId'] ?? 0;
    }

    _setInitialDates();

    // ✅ Sync vehicle data from VehicleInfoController
    ever(vehicleController.groupedVehicles, (_) => _updateVehicleList());
    _updateVehicleList();
  }


  void _updateVehicleList() {
    final allVehicles = vehicleController.allVehicles;

    if (allVehicles.isNotEmpty) {
      vehicleList.assignAll(allVehicles);
      print("ReportModuleController: Loaded ${allVehicles.length} vehicles from VehicleInfoController");
    } else {
      print("ReportModuleController: No vehicles found in VehicleInfoController yet");
    }
  }

  void _setInitialDates() {
    final now = DateTime.now();
    fromDate.value = DateFormat('yyyy-MM-dd').format(now);
    toDate.value = DateFormat('yyyy-MM-dd').format(now);
  }

  // Pick date (from/to)
  Future<void> pickDate(BuildContext context, bool isFrom) async {
    final today = DateTime.now();

    if (!isFrom && fromDate.value.isEmpty) {
      // Show snackbar if user tries to select "to date" before selecting "from date"
      SnackBarHelper.showSnackbar(
        title: 'Missing Info',
        message: 'Please select the From Date first.',
      );
      return;
    }

    final initialDate = DateTime.tryParse(
      (isFrom ? fromDate.value : toDate.value),
    ) ??
        DateTime.now();

    final newDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: isFrom
          ? DateTime(2020)
          : DateTime.tryParse(fromDate.value) ?? DateTime(2020), // to date can't be before from date
      lastDate: isFrom ? today : DateTime(2100), // only from date is restricted to today
      helpText: isFrom ? 'Select start date' : 'Select end date',
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: ColorScheme.light(primary: ApplicationColors.lightRed),
        ),
        child: child!,
      ),
    );

    if (newDate != null) {
      final formatted = DateFormat('yyyy-MM-dd').format(newDate);
      if (isFrom) {
        fromDate.value = formatted;

        // Optional: Reset "to date" if it's before new fromDate
        if (toDate.value.isNotEmpty && DateTime.parse(toDate.value).isBefore(newDate)) {
          toDate.value = '';
        }
      } else {
        toDate.value = formatted;
      }
    }
  }


  void showDeviceSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Select Devices',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.maxFinite,
                  height: 300, // adjust height as needed
                  child: Obx(() => ListView.builder(
                    itemCount: vehicleList.length,
                    itemBuilder: (context, index) {
                      final device = vehicleList[index];
                      return Obx(() {
                        final isSelected = selectedDevices.contains(device);
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? ApplicationColors.lightRed.withOpacity(0.1)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? ApplicationColors.lightRed
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: CheckboxListTile(
                            title: Text(device.name ?? 'Unknown'),
                            value: isSelected,
                            activeColor: ApplicationColors.lightRed,
                            onChanged: (val) {
                              if (val == true) {
                                selectedDevices.add(device);
                              } else {
                                selectedDevices.remove(device);
                              }
                            },
                            controlAffinity: ListTileControlAffinity.trailing,
                            contentPadding: EdgeInsets.zero,
                          ),
                        );
                      });
                    },
                  )),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ApplicationColors.lightRed,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  // void showDeviceSelectionDialog(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (_) {
  //       return AlertDialog(
  //         title: const Text('Select Devices'),
  //         content: SizedBox(
  //           width: double.maxFinite,
  //           child: Obx(() => ListView.builder(
  //             shrinkWrap: true,
  //             itemCount: vehicleList.length,
  //             itemBuilder: (context, index) {
  //               final device = vehicleList[index];
  //               return Obx(() {
  //                 final isSelected = selectedDevices.contains(device);
  //                 return CheckboxListTile(
  //                   title: Text(device.name ?? 'Unknown'),
  //                   value: isSelected,
  //                   activeColor: ApplicationColors.lightRed,
  //                   onChanged: (val) {
  //                     if (val == true) {
  //                       selectedDevices.add(device);
  //                     } else {
  //                       selectedDevices.remove(device);
  //                     }
  //                   },
  //                 );
  //               });
  //             },
  //           )),
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: const Text(
  //               'Done',
  //               style: TextStyle(
  //                 color: ApplicationColors.lightRed,
  //                 fontWeight: FontWeight.w600,
  //               ),
  //             ),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // Toggle schedule chips
  void toggleSchedulePeriod(String period) {
    if (selectedSchedulePeriods.contains(period)) {
      selectedSchedulePeriods.remove(period);
    } else {
      selectedSchedulePeriods.add(period);
    }
  }

  // Pick time for scheduled report
  Future<void> pickScheduleTime(BuildContext context) async {
    final initialTime = TimeOfDay.now();
    final picked =
    await showTimePicker(context: context, initialTime: initialTime);

    if (picked != null) {
      final formatted = picked.format(context);
      scheduleTime.value = formatted;
    }
  }

  // Generate Report
  void generateReport() async {
    if (selectedDevices.isEmpty || fromDate.isEmpty || toDate.isEmpty) {
      SnackBarHelper.showSnackbar(
        title: 'Missing Info',
        message: 'Please fill all required fields before generating.',
      );
      return;
    }

    try {
      isLoading.value = true;

      // Prepare device IDs
      final deviceIds = selectedDevices.map((d) => d.id).toList();

      // Prepare request body
      final requestBody = {
        "title": reportTitle.value,
        "type": 1, // or map based on selectedFormat
        "format": selectedFormat.value.toLowerCase(), // html, xls, pdf
        "speed_limit": 0,
        "devices": deviceIds,
        "geofences": [0], // adjust if needed
        "daily": 0,
        "weekly": 0,
        "send_to_email": [emailController.text],
        "date_from": fromDate.value,
        "date_to": toDate.value,
        "from_time": fromTime.value, // you can add time picker if needed
        "to_time": toTime.value,
        "show_addresses": true,
        "zones_instead": true,
        "stops": 0
      };

      var token = await _getValidToken();
      // Call API
      final response = await ApiClient().generateReport(
        "en",
        token, // replace with actual user token
        requestBody,
      );

      if (response.response.statusCode == 200) {
        SnackBarHelper.showSnackbar(
          title: 'Success',
          message: 'Report generated successfully. Check your email.',
        );
      } else {
        SnackBarHelper.showSnackbar(
          title: 'Error',
          message: response.response.data.toString(),
        );
      }
    } catch (e) {
      SnackBarHelper.showSnackbar(
        title: 'Error',
        message: e.toString(),
      );
    } finally {
      isLoading.value = false;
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

  // Schedule Report
  void scheduleReport() async {
    if (emailController.text.isEmpty ||
        selectedSchedulePeriods.isEmpty) {
      SnackBarHelper.showSnackbar(
          title: 'Missing Info',
          message:
          'Please add email and select schedule period before scheduling.');
      return;
    }

    try {
      isLoading.value = true;

      // Prepare device IDs
      final deviceIds = selectedDevices.map((d) => d.id).toList();

      // Prepare request body
      final requestBody = {
        "title": reportTitle.value,
        "type": 1, // or map based on selectedFormat
        "format": selectedFormat.value.toLowerCase(), // html, xls, pdf
        "speed_limit": 0,
        "devices": deviceIds,
        "geofences": [0], // adjust if needed
        "daily": 0,
        "weekly": 0,
        "send_to_email": [emailController.text],
        "date_from": fromDate.value,
        "date_to": toDate.value,
        "from_time": fromTime.value, // you can add time picker if needed
        "to_time": toTime.value,
        "show_addresses": true,
        "zones_instead": true,
        "stops": 0
      };

      var token = await _getValidToken();
      // Call API
      final response = await ApiClient().generateReport(
        "en",
        token, // replace with actual user token
        requestBody,
      );

      if (response.response.statusCode == 200) {
        SnackBarHelper.showSnackbar(
          title: 'Success',
          message: 'Report generated successfully. Check your email.',
        );
      } else {
        SnackBarHelper.showSnackbar(
          title: 'Error',
          message: response.response.data.toString(),
        );
      }
    } catch (e) {
      SnackBarHelper.showSnackbar(
        title: 'Error',
        message: e.toString(),
      );
    } finally {
      isLoading.value = false;
    }

    SnackBarHelper.showSnackbar(
        title: 'Report Scheduled',
        message:
        'Report will be sent to ${emailController.text} at ${scheduleTime.value}');
  }
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:shazomgps/app/data_models/raise_ticket_model/vehicle_model.dart';
//
// class ReportModuleController extends GetxController {
//
//   // Top bar
//   final RxString reportCategoryName = 'N/A'.obs;
//   final RxList<ReportEntry> allReports = <ReportEntry>[].obs;
//   final RxList<ReportEntry> filteredReports = <ReportEntry>[].obs;
//
//   // Export popup
//   final RxBool showPopupMenu = false.obs;
//   final RxString popupSelectedOption = ''.obs;
//
//   // “Fake” input in the pill
//   // final TextEditingController searchTextFieldController = TextEditingController();
//
//   final searchEntry = "".obs;
//
//   // Dialog search field
//   final TextEditingController vehicleSearchController = TextEditingController();
//
//   // Persisted selected vehicles
//   final RxList<Vehicle> selectedVehicles = <Vehicle>[].obs;
//
//   // For observing filtered list in dialog
//   final RxList<Vehicle> filteredVehicles = <Vehicle>[].obs;
//
//   // Full master list (replace with API data)
//   final List<Vehicle> availableVehicles = [
//     Vehicle(id: '1', number: 'TN37BR5099', type: '', location: ''),
//     Vehicle(id: '2', number: 'MH12RK8741', type: '', location: ''),
//     Vehicle(id: '3', number: 'BR09GB6140', type: '', location: ''),
//     Vehicle(id: '4', number: 'UP66V2733', type: 'TIAGO', location: ''),
//     Vehicle(id: '5', number: 'Truck', type: '', location: ''),
//     Vehicle(id: '6', number: 'Lec', type: '', location: '6921'),
//     Vehicle(id: '7', number: 'LEE3804', type: '', location: ''),
//     Vehicle(id: '8', number: 'MP17G2865', type: '', location: ''),
//     Vehicle(id: '9', number: '5612', type: '', location: ''),
//     Vehicle(id: '10', number: '68080', type: '', location: ''),
//     Vehicle(id: '11', number: 'KL45Q8460', type: '', location: ''),
//   ];
//
//   final RxString selectedPeriod = ''.obs;
//
//   final List reportPeriod = [
//     'Today',
//     'Yesterday',
//     'Week',
//     'Month'
//   ];
//
//   final DateFormat fmt = DateFormat("dd MMM yyyy hh:mm a");
//
//   // Keep canonical DateTimes
//   final Rx<DateTime> fromDateTime = DateTime.now().obs;
//   final Rx<DateTime> toDateTime   = DateTime.now().obs;
//
//   // Text shown in UI (kept in sync below)
//   final RxString fromDate = ''.obs;
//   final RxString toDate   = ''.obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     // safer args extraction
//     final args = Get.arguments;
//     final String? name = (args is Map) ? args['reportCategory'] as String? : null;
//     reportCategoryName.value = (name == null || name.trim().isEmpty) ? 'N/A' : name.trim();
//
//     // initialize filtered list
//     filteredVehicles.assignAll(availableVehicles);
//
//     fromDate.value = fmt.format(fromDateTime.value);
//     toDate.value   = fmt.format(toDateTime.value);
//
//     fillReports();
//     filteredReports.assignAll(allReports);
//   }
//
//   @override
//   void onClose() {
//     searchEntry.value = "";
//     vehicleSearchController.dispose();
//     super.onClose();
//   }
//
//
//   // Search filter used by dialog input
//   void filterVehicles(String q) {
//     final query = q.trim().toLowerCase();
//     if (query.isEmpty) {
//       filteredVehicles.assignAll(availableVehicles);
//       return;
//     }
//     filteredVehicles.assignAll(
//       availableVehicles.where((v) =>
//       v.number.toLowerCase().contains(query) ||
//           v.type.toLowerCase().contains(query) ||
//           v.location.toLowerCase().contains(query),
//       ),
//     );
//   }
//
//   void fillReports() {
//     allReports.addAll([
//       ReportEntry(
//         id: "1",
//         vehicleNumber: "TN37BR5099",
//         timestamp: DateTime.now().subtract(const Duration(hours: 1)),
//         ignitionStatus: "Ignition On",
//         location: "Coimbatore, TN",
//       ),
//       ReportEntry(
//         id: "2",
//         vehicleNumber: "MH12RK8741",
//         timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
//         ignitionStatus: "Ignition Off",
//         location: "Pune, MH",
//       ),
//       ReportEntry(
//         id: "3",
//         vehicleNumber: "BR09GB6140",
//         timestamp: DateTime.now().subtract(const Duration(days: 5)),
//         ignitionStatus: "Ignition On",
//         location: "Patna, BR",
//       ),
//     ]);
//   }
//
//   void applyReportFilters() {
//
//     if (selectedVehicles.isEmpty) {
//       filteredReports.clear();
//       return;
//     }
//
//     DateTime from = fromDateTime.value;
//     DateTime to = toDateTime.value;
//
//     final selectedVehicleNumbers =
//     selectedVehicles.map((v) => v.number).toSet();
//
//     final period = selectedPeriod.value;
//
//     filteredReports.assignAll(allReports.where((r) {
//       // 1. Vehicle filter
//       if (!selectedVehicleNumbers.contains(r.vehicleNumber)) {
//         return false;
//       }
//
//       // 2. Date range filter
//       if (r.timestamp.isBefore(from) || r.timestamp.isAfter(to)) {
//         return false;
//       }
//
//       // 3. Period filter
//       if (period.isNotEmpty) {
//         final now = DateTime.now();
//         switch (period) {
//           case 'Today':
//             if (r.timestamp.day != now.day ||
//                 r.timestamp.month != now.month ||
//                 r.timestamp.year != now.year) {
//               return false;
//             }
//             break;
//           case 'Yesterday':
//             final yesterday = now.subtract(const Duration(days: 1));
//             if (r.timestamp.day != yesterday.day ||
//                 r.timestamp.month != yesterday.month ||
//                 r.timestamp.year != yesterday.year) {
//               return false;
//             }
//             break;
//           case 'Week':
//             final weekAgo = now.subtract(const Duration(days: 7));
//             if (r.timestamp.isBefore(weekAgo)) return false;
//             break;
//           case 'Month':
//             final monthAgo = DateTime(now.year, now.month - 1, now.day);
//             if (r.timestamp.isBefore(monthAgo)) return false;
//             break;
//         }
//       }
//
//       return true;
//     }).toList());
//   }
//
// }
//
// class ReportEntry {
//   final String id;
//   final String vehicleNumber;
//   final DateTime timestamp;
//   final String ignitionStatus;
//   final String location;
//
//   ReportEntry({
//     required this.id,
//     required this.vehicleNumber,
//     required this.timestamp,
//     required this.ignitionStatus,
//     required this.location,
//   });
// }
//