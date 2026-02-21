import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../services/notification_permission_service.dart';

class DashBoardController extends GetxController {
  // The currently visible tab index.  Default = 2 (Vehicle List).
  final currentIndex = 2.obs;

  // ── Lifecycle ────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _startNotificationService();
  }

  @override
  void onClose() {
    _stopNotificationService();
    super.onClose();
  }

  // ── Tab switching ────────────────────────────────────────────────────────

  void switchTab(int index) => currentIndex.value = index;

  // ── Notification service ─────────────────────────────────────────────────

  void _startNotificationService() {
    try {
      NotificationPermissionService.to.startService();
      debugPrint('DashBoardController: Notification service started');
    } catch (e) {
      debugPrint('DashBoardController: Failed to start notification service: $e');
    }
  }

  void _stopNotificationService() {
    try {
      if (Get.isRegistered<NotificationPermissionService>()) {
        NotificationPermissionService.to.stopService();
        debugPrint('DashBoardController: Notification service stopped');
      }
    } catch (e) {
      debugPrint('DashBoardController: Failed to stop notification service: $e');
    }
  }
}
