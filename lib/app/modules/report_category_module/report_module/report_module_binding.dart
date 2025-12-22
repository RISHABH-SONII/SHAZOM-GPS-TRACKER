import 'package:get/get.dart';
import 'package:shazomgps/app/modules/report_category_module/report_module/report_module_controller.dart';

class ReportModuleBinding implements Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => ReportModuleController());
  }
}