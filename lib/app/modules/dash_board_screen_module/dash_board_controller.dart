import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/report_category_module/report_category_module_screen.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_page.dart';

import '../../services/notification_permission_service.dart';
import '../account_screen_module/account_module_page/account_module_page.dart';
import '../home_screen_module/home_screen_module_page/home_screen_module_page.dart';
import '../location_module/location_module_page/location_module_page.dart';

class DashBoardController extends GetxController {
  var currentIndex = 2.obs;
  final List<Widget> screens = [
    HomeScreenModulePage(),
    LocationModulePage(),
    VehicleInfoPage(),
    ReportCategoryModuleScreen(),
    AccountModulePage()
  ];

  @override
  void onInit() {
    super.onInit();

    // Start notification permission service after dashboard loads (user is authenticated)
    _startNotificationService();
  }

  @override
  void onClose() {
    // Stop notification service when dashboard is disposed
    _stopNotificationService();
    super.onClose();
  }

  /// Start the notification permission service
  /// This will begin monitoring permission status and showing snackbars if needed
  void _startNotificationService() {
    try {
      final notificationService = NotificationPermissionService.to;
      notificationService.startService();
      debugPrint('DashBoardController: Notification service started');
    } catch (e) {
      debugPrint(
          'DashBoardController: Failed to start notification service: $e');
    }
  }

  /// Stop the notification permission service
  void _stopNotificationService() {
    try {
      if (Get.isRegistered<NotificationPermissionService>()) {
        final notificationService = NotificationPermissionService.to;
        notificationService.stopService();
        debugPrint('DashBoardController: Notification service stopped');
      }
    } catch (e) {
      debugPrint(
          'DashBoardController: Failed to stop notification service: $e');
    }
  }
}
