import 'package:get/get.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/events_page/events_page_controller.dart';

class EventsPageBinding implements Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => EventsPageController());
  }
}