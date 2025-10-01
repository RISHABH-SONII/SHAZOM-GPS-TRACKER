import 'package:get/get.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/services_page/more_page_controller.dart';

class ServicePageBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => MorePageController());
  }
}
