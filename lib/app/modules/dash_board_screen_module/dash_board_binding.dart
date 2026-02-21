import 'package:get/get.dart';

import '../../services/notification_permission_service.dart';
import '../account_screen_module/account_module_controller/account_module_controller.dart';
import '../home_screen_module/home_screen_module_controller/home_screen_module_controller.dart';
import '../location_module/location_module_controller/location_module_controller.dart';
import '../report_category_module/report_category_module_controller.dart';
import '../vehicle_info_module/vehicle_info_controller.dart';
import 'dash_board_controller.dart';

class DashBoardBinding implements Bindings {
  @override
  void dependencies() {
    // Notification service — permanent, survives tab switches and back-presses.
    Get.put(NotificationPermissionService(), permanent: true);

    // Dashboard controller itself.
    Get.lazyPut(() => DashBoardController());

    // ── Tab controllers — all lazy so they are only created when their tab is
    //    first opened, but registered here so Get.find() never fails regardless
    //    of which tab the user opens first.
    //    fenix: true lets GetX recreate a controller if it was previously
    //    disposed (e.g. after a hot-restart or deep navigation pop).
    Get.lazyPut(() => HomeScreenModuleController(),  fenix: true);
    Get.lazyPut(() => LocationModuleController(),    fenix: true);
    Get.lazyPut(() => VehicleInfoController(),       fenix: true);
    Get.lazyPut(() => ReportCategoryModuleController(), fenix: true);
    Get.lazyPut(() => AccountController(),           fenix: true);
  }
}
