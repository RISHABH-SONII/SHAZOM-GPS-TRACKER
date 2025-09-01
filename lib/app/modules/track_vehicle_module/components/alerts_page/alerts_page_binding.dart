import 'package:get/get.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/alerts_page/alerts_page_controller.dart';

class AlertsPageBinding implements Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => AlertsPageController());
  }
}