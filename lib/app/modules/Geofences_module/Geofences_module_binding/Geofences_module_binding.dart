import 'package:get/get.dart';

import '../Geofences_module_controller/Geofences_module_controller.dart';

class GeofencesModuleBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => GeofencesModuleController());
  }
}
