import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart'
    as vehicle;
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_controller.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

import '../../../theme/app_colors.dart';

class ReportModuleController extends GetxController {
  final VehicleInfoController vehicleController = Get.find<VehicleInfoController>();

  // final selectedVehicle = Rxn<vehicle.Items>();
  final vehicleList = <vehicle.Items>[].obs;

  /// Arguments
  var reportTitle = ''.obs;
  var reportId = 0.obs;

  /// Dropdown lists
  var formats = ['PDF', 'HTML', 'XLS', 'CSV'].obs;

  /// Selected values
  var selectedFormat = 'PDF'.obs;

  /// Report type map  (display name → API integer)
  static const Map<String, int> reportTypes = {
    'General information': 1,
    'Travel sheet': 4,
    'Travel sheet custom': 39,
    'Events': 8,
    'Fuel level': 10,
    'Fuel fillings': 11,
    'Fuel thefts': 12,
    'Temperature': 13,
    'Engine hours daily': 29,
    'Work hours daily': 48,
    'Ignition ON/OFF': 30,
  };
  var selectedTypeName = 'General information'.obs;
  int get selectedTypeId => reportTypes[selectedTypeName.value] ?? 1;

  /// Date range
  var fromDate = ''.obs;
  var toDate = ''.obs;

  var fromTime = '00:00:00'.obs;
  var toTime = '23:59:59'.obs;

  /// Device selection — multi-select (devices[] array sent to API)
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
    _requestStoragePermission();

    // ✅ Sync vehicle data from VehicleInfoController
    ever(vehicleController.groupedVehicles, (_) => _updateVehicleList());
    _updateVehicleList();
  }

  void _updateVehicleList() {
    final allVehicles = vehicleController.allVehicles;

    if (allVehicles.isNotEmpty) {
      vehicleList.assignAll(allVehicles);
      debugPrint(
          "ReportModuleController: Loaded ${allVehicles.length} vehicles from VehicleInfoController");
    } else {
      debugPrint(
          "ReportModuleController: No vehicles found in VehicleInfoController yet");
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
          : DateTime.tryParse(fromDate.value) ??
              DateTime(2020), // to date can't be before from date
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
      builder: (dialogContext) {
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
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.maxFinite,
                  height: 300,
                  child: Obx(() => ListView.builder(
                        itemCount: vehicleList.length,
                        itemBuilder: (_, index) {
                          final device = vehicleList[index];
                          return Obx(() {
                            final isSelected = selectedDevices.contains(device);
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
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
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 12),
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
                      shape:
                          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text(
                      'Done',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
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
    final picked = await showTimePicker(context: context, initialTime: initialTime);

    if (picked != null) {
      final formatted = picked.format(context);
      scheduleTime.value = formatted;
    }
  }

  // Build PHP-style indexed devices query map: devices[0]=name, devices[1]=name …
  Map<String, dynamic> _buildDevicesMap() {
    final map = <String, dynamic>{};
    for (int i = 0; i < selectedDevices.length; i++) {
      map['devices[$i]'] = selectedDevices[i].name ?? '';
    }
    return map;
  }

  // Generate Report — two-step: get URL, then download & save file
  void generateReport() async {
    if (selectedDevices.isEmpty || fromDate.value.isEmpty || toDate.value.isEmpty) {
      SnackBarHelper.showSnackbar(
        title: 'Missing Info',
        message: 'Please select at least one device and a date range.',
        position: SnackPosition.TOP,
      );
      return;
    }

    try {
      isLoading.value = true;

      final token = await _getValidToken();
      final deviceId = selectedDevices.first.id ?? 0;

      debugPrint(
          '📄 generateReport: deviceId=$deviceId from=${fromDate.value} to=${toDate.value} format=${selectedFormat.value} type=$selectedTypeId');

      // Step 1: call API to get the download URL
      final response = await ApiClient().generateReport(
        "en",
        token,
        deviceId,
        fromDate.value,
        toDate.value,
        selectedFormat.value.toLowerCase(),
        selectedTypeId,
        _buildDevicesMap(),
      );

      debugPrint('📄 API status: ${response.response.statusCode}');
      debugPrint('📄 API data: ${response.data}');

      if (response.response.statusCode != 200) {
        _showTopError(
            'Server returned ${response.response.statusCode}. Please try again.');
        return;
      }

      final responseData = response.data;
      final downloadUrl = (responseData is Map) ? responseData['url'] as String? : null;

      debugPrint('📄 Download URL: $downloadUrl');

      if (downloadUrl == null || downloadUrl.isEmpty) {
        _showTopError('No download URL received from server. Response: $responseData');
        return;
      }

      // Step 2: download the file bytes from the URL
      debugPrint('📄 Downloading file from: $downloadUrl');
      final dio = Dio();
      final fileResponse = await dio.get<List<int>>(
        downloadUrl,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: true,
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      debugPrint(
          '📄 File response status: ${fileResponse.statusCode}, bytes: ${fileResponse.data?.length ?? 0}');

      if (fileResponse.statusCode != 200 ||
          fileResponse.data == null ||
          fileResponse.data!.isEmpty) {
        _showTopError(
            'Failed to download the report file (status: ${fileResponse.statusCode}).');
        return;
      }

      // Step 3: save file to local storage
      final ext = selectedFormat.value.toLowerCase();
      final timestamp = DateFormat('yyyy-MM-dd_HH-mm-ss').format(DateTime.now());
      final filePath = await _getSavePath('report_$timestamp.$ext');

      debugPrint('📄 Saving to: $filePath');
      await File(filePath).writeAsBytes(fileResponse.data!);
      debugPrint('📄 File saved successfully!');

      // Show success dialog (more reliable than snackbar from async context)
      _showSuccessDialog(filePath);
    } catch (e, stack) {
      debugPrint('📄 generateReport ERROR: $e\n$stack');
      _showTopError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _showTopError(String message) {
    SnackBarHelper.showSnackbar(
      title: 'Error',
      message: message,
      backgroundColor: Colors.redAccent,
      position: SnackPosition.TOP,
      icon: Icons.error_outline,
    );
  }

  IconData _getReportIcon() {
    switch (selectedFormat.value.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'xls':
      case 'csv':
        return Icons.table_chart;
      case 'html':
        return Icons.language;
      default:
        return Icons.insert_drive_file;
    }
  }

  void _showSuccessDialog(String filePath) {
    final context = Get.context;
    if (context == null) return;

    final fileName = filePath.split('/').last;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.85, end: 1.0),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 40,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Top accent band ──────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF1B5E20),
                        const Color(0xFF2E7D32),
                        const Color(0xFF43A047),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Animated check icon
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.5),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Report Saved!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Downloaded successfully',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── File info card ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE9ECEF),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: ApplicationColors.lightRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _getReportIcon(),
                                color: ApplicationColors.lightRed,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    fileName,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF212529),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.folder_outlined,
                                        size: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          filePath,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Action buttons ──────────────────────────────────
                      Row(
                        children: [
                          // Close button
                          Expanded(
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: Colors.grey.shade300,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: Text(
                                'Close',
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Open Report button
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ApplicationColors.lightRed,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () async {
                                try {
                                  final file = File(filePath);
                                  if (!await file.exists()) {
                                    Navigator.of(ctx).pop();
                                    _showTopError('File not found at saved location.');
                                    return;
                                  }
                                  final result = await OpenFilex.open(filePath);
                                  debugPrint(
                                      '📄 Open file result: ${result.type} - ${result.message}');
                                  if (result.type != ResultType.done) {
                                    _showTopError(
                                      'Unable to open file. ${result.message.isNotEmpty ? result.message : "No app found to open this file."}',
                                    );
                                  }
                                } catch (e) {
                                  debugPrint('📄 Open file error: $e');
                                  _showTopError('Failed to open the report: $e');
                                }
                              },
                              icon: Icon(_getReportIcon(), size: 18, color: Colors.white),
                              label: const Text(
                                'Open Report',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // void _showSuccessDialog(String filePath) {
  //   final context = Get.context;
  //   if (context == null) return;
  //
  //   final fileName = filePath.split('/').last;
  //
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (ctx) => AlertDialog(
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //       title: const Row(
  //         children: [
  //           Icon(Icons.check_circle, color: Colors.green, size: 28),
  //           SizedBox(width: 8),
  //           Text('Report Saved',
  //               style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
  //         ],
  //       ),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           const Text('Your report has been downloaded successfully.'),
  //           const SizedBox(height: 10),
  //           Text(
  //             'File: $fileName',
  //             style: const TextStyle(fontWeight: FontWeight.w500),
  //           ),
  //           const SizedBox(height: 6),
  //           Text(
  //             'Location:\n$filePath',
  //             style: const TextStyle(fontSize: 12, color: Colors.grey),
  //           ),
  //         ],
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.of(ctx).pop(),
  //           child: const Text(
  //             'Close',
  //             style: TextStyle(fontWeight: FontWeight.w600),
  //           ),
  //         ),
  //         ElevatedButton.icon(
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: ApplicationColors.lightRed,
  //             shape: RoundedRectangleBorder(
  //               borderRadius: BorderRadius.circular(10),
  //             ),
  //           ),
  //           onPressed: () async {
  //             try {
  //               final file = File(filePath);
  //
  //               if (!await file.exists()) {
  //                 Navigator.of(ctx).pop();
  //                 _showTopError('File not found at saved location.');
  //                 return;
  //               }
  //
  //               final result = await OpenFilex.open(filePath);
  //
  //               debugPrint('📄 Open file result: ${result.type} - ${result.message}');
  //
  //               if (result.type != ResultType.done) {
  //                 _showTopError(
  //                   'Unable to open file. ${result.message.isNotEmpty ? result.message : "No app found to open this file."}',
  //                 );
  //               }
  //             } catch (e) {
  //               debugPrint('📄 Open file error: $e');
  //               _showTopError('Failed to open the report: $e');
  //             }
  //           },
  //           icon: Icon(_getReportIcon(), color: Colors.white),
  //           label: const Text(
  //             'Open Report',
  //             style: TextStyle(
  //               color: Colors.white,
  //               fontWeight: FontWeight.w600,
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Helper methods
  Future<String> _getValidToken() async {
    final token = SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }

  Future<void> _requestStoragePermission() async {
    if (!Platform.isAndroid) return;
    // On Android 9 (API 28) and below, this shows a system dialog for
    // WRITE_EXTERNAL_STORAGE. On Android 10–12 it requests READ.
    // On Android 13+, Permission.storage is auto-granted (no dialog needed
    // because the Downloads directory is always writable without permission).
    final status = await Permission.storage.request();
    debugPrint('📄 Storage permission: $status');
  }

  Future<String> _getSavePath(String fileName) async {
    if (Platform.isAndroid) {
      const downloadPath = '/storage/emulated/0/Download';
      if (await Directory(downloadPath).exists()) {
        return '$downloadPath/$fileName';
      }
      final extDir = await getExternalStorageDirectory();
      return '${extDir?.path ?? (await getApplicationDocumentsDirectory()).path}/$fileName';
    }
    final docDir = await getApplicationDocumentsDirectory();
    return '${docDir.path}/$fileName';
  }

  // Schedule Report
  void scheduleReport() async {
    if (emailController.text.isEmpty || selectedSchedulePeriods.isEmpty) {
      SnackBarHelper.showSnackbar(
          title: 'Missing Info',
          message: 'Please add email and select schedule period before scheduling.');
      return;
    }

    try {
      isLoading.value = true;

      final token = await _getValidToken();
      final deviceId = selectedDevices.isNotEmpty ? (selectedDevices.first.id ?? 0) : 0;

      final response = await ApiClient().generateReport(
        "en",
        token,
        deviceId,
        fromDate.value,
        toDate.value,
        selectedFormat.value.toLowerCase(),
        selectedTypeId,
        _buildDevicesMap(),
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

  @override
  void onClose() {
    emailController.dispose(); // R2 #8: prevent memory leak on every Reports tab visit
    super.onClose();
  }
}
