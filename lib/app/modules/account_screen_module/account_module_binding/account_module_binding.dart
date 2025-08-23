import 'package:get/get.dart';

import '../account_module_controller/account_module_controller.dart';

class DashBoardBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AccountController());
  }
}
