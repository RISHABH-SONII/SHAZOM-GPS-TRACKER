import 'package:get/get.dart';

import '../location_module_controller/location_module_controller.dart';

class LocationModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LocationModuleController());
  }
}
