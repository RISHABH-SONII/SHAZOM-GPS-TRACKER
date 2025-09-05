import 'package:get/get.dart';

import '../add_alerts_module_controller/add_alerts_module_controller.dart';

class AddAlertsModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddAlertsModuleController(), fenix: true);

    // Get.lazyPut(() => AddAlertsModuleController());
  }
}
