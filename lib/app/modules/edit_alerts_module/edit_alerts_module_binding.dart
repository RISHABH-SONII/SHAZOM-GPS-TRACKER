import 'package:get/get.dart';

import 'edit_alerts_module_controller.dart';

class EditAlertsModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditAlertsModuleController>(() => EditAlertsModuleController());
  }
}
