import 'package:get/get.dart';
import 'package:shazomgps/app/modules/report_category_module/report_category_module_controller.dart';

class ReportCategoryModuleBinding implements Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => ReportCategoryModuleController());
  }
}