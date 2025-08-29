import 'package:get/get.dart';

import '../show_point_controller/show_point_controller.dart';

class ShowPointBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ShowPointController());
  }
}
