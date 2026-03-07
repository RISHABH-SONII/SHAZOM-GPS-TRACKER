import 'package:get/get.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_controller.dart';

class VehicleInfoBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => VehicleInfoController());
  }
}
