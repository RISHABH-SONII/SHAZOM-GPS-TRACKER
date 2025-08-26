import 'package:get/get.dart';

import '../../account_screen_module/account_module_controller/account_module_controller.dart';

class AppSettingsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AccountController());
  }
}
