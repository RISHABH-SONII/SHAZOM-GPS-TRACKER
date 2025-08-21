import 'package:get/get.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/track_vehicle_controller.dart';

class TrackBinding implements Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => TrackController());
  }
}