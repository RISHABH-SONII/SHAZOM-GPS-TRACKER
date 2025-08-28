import 'package:get/get.dart';

import '../rulers_module_controller/rulers_module_controller.dart';

class RulersModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => RulersModuleController());
  }
}
