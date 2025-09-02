import 'package:get/get.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/history_page/components/record_page/history_route_record_controller.dart';

class HistoryRouteRecordBinding implements Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => HistoryRouteRecordController());
  }
}