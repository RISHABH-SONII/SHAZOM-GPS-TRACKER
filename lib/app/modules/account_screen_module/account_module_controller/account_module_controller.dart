import 'package:get/get.dart';
import 'package:shazomgps/app/modules/app_settings_module/app_settings_module_page/app_settings_module_page.dart';

import '../../support_tickets_module/support_tickets_module_page/support_tickets_module_page.dart';

class AccountController extends GetxController {
  // Observables
  var name = "mtdemo1".obs;
  var userId = "mtdemo1".obs;
  var mobile = "1234567890".obs;
  var version = "99.38.164".obs;

  // Actions
  void goToAppSettings() {
    Get.to(const AppSettingsModulePage());
  }

  void openLiveSupport() {
    Get.to( SupportTicketsModulePage());
  }

  void signOut() {
    Get.snackbar("Logout", "Signing out...");
    // TODO: clear session, navigate to login
  }
}
