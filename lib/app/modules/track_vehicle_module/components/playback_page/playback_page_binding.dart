import 'package:get/get.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/playback_page/playback_page_controller.dart';

class PlaybackPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PlaybackPageController());
  }
}
