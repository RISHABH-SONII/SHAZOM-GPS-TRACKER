import 'package:get/get.dart';

import '../send_command_controller/send_command_controller.dart';

class SendCommandBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SendCommandController());
  }
}
