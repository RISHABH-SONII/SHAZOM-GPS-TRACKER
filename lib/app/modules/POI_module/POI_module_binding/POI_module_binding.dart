import 'package:get/get.dart';

import '../POI_module_controller/POI_module_controller.dart';

class PoiModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PoiModuleController());
  }
}
