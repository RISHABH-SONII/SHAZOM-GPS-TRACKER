import 'package:get/get.dart';

import '../setup_module_controller/setup_module_controller.dart';

class SetupModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SetupModuleController());
  }
}
