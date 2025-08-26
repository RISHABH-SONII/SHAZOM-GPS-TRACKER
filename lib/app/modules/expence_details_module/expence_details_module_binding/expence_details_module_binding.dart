import 'package:get/get.dart';

import '../expence_details_module_cotroller/expence_details_module_controller.dart';

class ExpenceDetailsModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ExpenceDetailsModuleController());
  }
}
