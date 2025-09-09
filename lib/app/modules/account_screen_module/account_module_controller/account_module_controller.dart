import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/app_settings_module/app_settings_module_page/app_settings_module_page.dart';

import '../../../routes/app_pages.dart';
import '../../../services/notification_permission_service.dart';
import '../../../utils/SharedPrefHelper.dart';
import '../../support_tickets_module/support_tickets_module_page/support_tickets_module_page.dart';

class AccountController extends GetxController {
  // Observables
  var name = "mtdemo1".obs;
  var userId = "mtdemo1".obs;
  var mobile = "1234567890".obs;
  var version = "99.38.164".obs;

  // Actions
  void goToAppSettings() {
    Get.to(const AppSettingsModulePage());
  }

  void openLiveSupport() {
    Get.to(SupportTicketsModulePage());
  }

  void signOut() async {
    Get.snackbar("Logout", "Signing out...");

    try {
      // Stop notification service before logout
      if (Get.isRegistered<NotificationPermissionService>()) {
        final notificationService = NotificationPermissionService.to;
        notificationService.stopService();
        debugPrint(
            'AccountController: Notification service stopped for logout');
      }

      // Clear user session data
      await SharedPrefHelper.saveLoginStatus(false);
      await SharedPrefHelper.saveToken('');

      // Navigate to login screen and clear navigation stack
      Get.offAllNamed(Routes.loginScreen);

      Get.snackbar("Success", "Logged out successfully");
    } catch (e) {
      debugPrint('AccountController: Error during logout: $e');
      Get.snackbar("Error", "Failed to logout properly");
    }
  }
}
