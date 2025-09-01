import 'package:get/get.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/history_page/history_page_controller.dart';

class HistoryPageBinding implements Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => HistoryPageController());
  }
}