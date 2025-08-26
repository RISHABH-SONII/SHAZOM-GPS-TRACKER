import 'package:get/get.dart';

import '../home_screen_module_controller/home_screen_module_controller.dart';

class HomeScreenModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeScreenModuleController());
  }
}
