import 'package:get/get.dart';
import 'package:shazomgps/app/modules/login_screen_module/login_screen_controller.dart';

class LoginScreenBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => LoginScreenController(),
      fenix: true,
    );
  }
}
