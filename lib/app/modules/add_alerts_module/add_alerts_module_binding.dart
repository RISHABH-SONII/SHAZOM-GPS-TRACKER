import 'package:get/get.dart';

import '../../networking/api_client.dart';
import 'add_alerts_module_controller.dart';

class AddAlertsModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddAlertsModuleController>(
        () => AddAlertsModuleController());
  }
}
