import 'package:get/get.dart';

import '../../configure_alerts_controller/configure_alerts_controller.dart';

class ConfigureAlertsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ConfigureAlertsController());
  }
}
