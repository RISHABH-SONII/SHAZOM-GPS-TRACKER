import 'package:get/get.dart';

import '../membership_account_module_controller/membership_account_module_controller.dart';

class MembershipAccountModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => MembershipAccountModuleController());
  }
}
