import 'package:get/get.dart';
import 'package:shazomgps/app/modules/dash_board_screen_module/dash_board_controller.dart';

import '../../services/notification_permission_service.dart';

class DashBoardBinding implements Bindings {
  @override
  void dependencies() {
    // Initialize notification service globally (only after login)
    Get.put(NotificationPermissionService(), permanent: true);

    Get.lazyPut(() => DashBoardController());
  }
}
