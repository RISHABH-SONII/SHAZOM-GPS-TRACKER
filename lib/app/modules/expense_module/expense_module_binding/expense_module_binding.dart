import 'package:get/get.dart';

import '../expense_module_controller/expense_module_controller.dart';

class ConfigureAlertsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ExpenseModuleController());
  }
}
