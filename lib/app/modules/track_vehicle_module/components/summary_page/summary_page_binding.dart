import 'package:get/get.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/summary_page/summary_page_controller.dart';

class SummaryPageBinding implements Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => SummaryPageController());
  }
}