import 'package:get/get.dart';
import 'package:shazomgps/app/modules/forget_password_module/forget_module_controller/forget_module_controller.dart';

class ForgetModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ForgetModuleController());
  }
}
