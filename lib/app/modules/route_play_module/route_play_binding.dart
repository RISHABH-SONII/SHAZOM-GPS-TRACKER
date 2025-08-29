import 'package:get/get.dart';
import 'package:shazomgps/app/modules/route_play_module/route_play_controller.dart';

class RoutePlayBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => RoutePlayController());
  }
}
