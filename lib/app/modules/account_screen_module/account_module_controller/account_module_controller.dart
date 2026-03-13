import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/app_settings_module/app_settings_module_page/app_settings_module_page.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../routes/app_pages.dart';
import '../../../services/notification_permission_service.dart';
import '../../../utils/SharedPrefHelper.dart';

class AccountController extends GetxController {
  // Observables
  var name = "mtdemo1".obs;
  // var userId = "mtdemo1".obs;
  // var mobile = "1234567890".obs;
  var version = "1.0.1".obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      name.value = SharedPrefHelper.getUsername() ?? '';
      // final packageInfo = await PackageInfo.fromPlatform();
      // version.value = packageInfo.version;
    } catch (e) {
      debugPrint('AccountController: Error loading user data: $e');
    }
  }

  // Actions
  void goToAppSettings() {
    Get.to(const AppSettingsModulePage());
  }

  Future<void> goToSupportEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'accounts@shazcom.net',
      query: Uri.encodeFull('subject=Support Request'),
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      throw 'Could not launch email';
    }
  }

  Future<void> goToSupportNumber() async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: '+6799990433',
    );

    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      throw 'Could not launch dialer';
    }
  }

  void signOut() async {
    try {
      // Stop notification service before logout
      if (Get.isRegistered<NotificationPermissionService>()) {
        final notificationService = NotificationPermissionService.to;
        notificationService.stopService();
        debugPrint('AccountController: Notification service stopped for logout');
      }

      // Clear user session data
      await SharedPrefHelper.saveLoginStatus(false);
      await SharedPrefHelper.saveToken('');
      // Clear FCM submission flag so the token re-registers on next login
      await SharedPrefHelper.clearFcmTokenSubmitted();

      // Navigate to login screen and clear navigation stack
      Get.offAllNamed(Routes.loginScreen);
    } catch (e) {
      debugPrint('AccountController: Error during logout: $e');
    }
  }

  void deleteAccount() async {
    try {
      if (Get.isRegistered<NotificationPermissionService>()) {
        final notificationService = NotificationPermissionService.to;
        notificationService.stopService();
        debugPrint('AccountController: Notification service stopped for logout');
      }

      // Clear user session data
      await SharedPrefHelper.saveLoginStatus(false);
      await SharedPrefHelper.saveToken('');
      // Clear FCM submission flag so the token re-registers on next login
      await SharedPrefHelper.clearFcmTokenSubmitted();

      // Navigate to login screen and clear navigation stack
      Get.offAllNamed(Routes.loginScreen);
    } catch (e) {
      debugPrint("AccountController: Error during account deletion: $e");
    }
  }
}
