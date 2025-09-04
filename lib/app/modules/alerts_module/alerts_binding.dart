import 'package:get/get.dart';

import 'alerts_controller.dart';

class ConfigureAlertsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ConfigureAlertsController());
  }
}
