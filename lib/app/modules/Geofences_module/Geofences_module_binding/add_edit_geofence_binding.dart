import 'package:get/get.dart';

import '../Geofences_module_controller/add_edit_geofence_controller.dart';

class AddEditGeofenceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddEditGeofenceController>(() => AddEditGeofenceController());
  }
}
