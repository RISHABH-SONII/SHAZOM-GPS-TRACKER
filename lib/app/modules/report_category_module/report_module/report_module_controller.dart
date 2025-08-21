import 'package:get/get.dart';

class ReportModuleController extends GetxController{
  final RxString reportName = "".obs;
  final RxBool showPopupMenu = false.obs;
  var popupSelectedOption = "".obs;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments["reportCategory"];
    if(args == "" || args.isEmpty){
      reportName.value = "N/A";
    }else{
      reportName.value = args;
    }
  }
}