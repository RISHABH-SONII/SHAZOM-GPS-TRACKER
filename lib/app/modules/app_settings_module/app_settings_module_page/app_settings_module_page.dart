import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/alerts_module/alerts_module_page.dart';
import 'package:shazomgps/app/modules/app_settings_module/app_settings_module_page/support_dialog.dart';
import 'package:shazomgps/app/modules/driver_setup_module/driver_setup_module_page/driver_setup_module_page.dart';
import 'package:shazomgps/app/modules/general_settings_module/general_settings_module_page/general_settings_module_page.dart';
import 'package:shazomgps/app/modules/groups_setup_module/groups_setup_module_page/groups_setup_module_page.dart';
import 'package:shazomgps/app/routes/app_pages.dart';

import '../../../theme/app_colors.dart';
import '../../Geofences_module/Geofences_module_page/Geofences_module_page.dart';
import '../../expense_module/expense_module_page/expense_module_page.dart';
import '../../maintenance_summary_module/maintenance_summary_page/maintenance_summary_page.dart';
import '../../membership_account_module/membership_account_module_page/membership_account_module_page.dart';
import '../../send_command_module/send_command_page/send_command_page.dart';
import '../../setup_module/setup_module__page/setup_module_page.dart';
import '../../tools_module/tools_module_page/tools_module_page.dart';
import '../app_settings_controller/app_settings_controller.dart';

class AppSettingsModulePage extends StatelessWidget {
  const AppSettingsModulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f8f8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(
            Icons.arrow_back_ios,
            size: 24,
          ),
        ),
        title: const Text(
          "App Setting",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            // Settings Card
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _settingsItem(
                      'assets/images/colorful_icon/general_settings.png',
                      "General Settings",
                      onTap: () {
                        Get.to(GeneralSettingsModulePage());
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/reset-password.png',
                      "Change Password",
                      onTap: () {
                        showSelectionDialog("Password");
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/configure_alert.png',
                      "Alerts",
                      onTap: () {
                      Get.toNamed(Routes.alertListScreen);
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/expense.png',
                      "Expense",
                      onTap: () {
                        Get.to(ExpenseModulePage());
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/settings_tools.png',
                      "Tools",
                      onTap: () {
                        Get.to(ToolsModulePage());
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/setup.png',
                      "Setup",
                      onTap: () {
                        Get.to(SetupModulePage());
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/driver.png',
                      "Drivers",
                      onTap: () {
                        Get.to(const DriverSetupModulePage());
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/command.png',
                      "Send Command",
                      onTap: () {
                        Get.to(SendCommandScreen());
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/profile.png',
                      "Account",
                      onTap: () {
                        Get.to(MembershipAccountModulePage());
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/predictive.png',
                      "Maintenance Summary",
                      onTap: () {
                        Get.to(const MaintenanceSummaryPage());
                      },
                    ),
                    _settingsItem(
                      'assets/images/telephone-call.png',
                      "Support number",
                      onTap: () {
                        Get.dialog(
                          SupportDialogWidget(
                            type: "call",
                          ),
                          barrierDismissible: true,
                        );
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/mail.png',
                      "Support Email",
                      onTap: () {
                        Get.dialog(
                          SupportDialogWidget(
                            type: "email",
                          ),
                          barrierDismissible: true,
                        );
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/notification.png',
                      "Reminders",
                      onTap: () {},
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/group.png',
                      "Groups",
                      onTap: () {
                        Get.to(const GroupsSetupModulePage());
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/geofence.png',
                      "Geofences",
                      onTap: () {
                        Get.to(GeofencesModulePage());
                      },
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/share_app.png',
                      "Share app",
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _settingsItem(String icon, String title, {required VoidCallback onTap}) {
    return ListTile(
      minVerticalPadding: 10,
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Padding(
        padding: const EdgeInsets.only(left: 5),
        child: Image.asset(icon, width: 27, height: 27),
      ),
      title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.black54.withOpacity(0.7))),
      trailing: Icon(Icons.arrow_right, size: 30, color: ApplicationColors.lightRed),
      onTap: onTap,
    );
  }

  Future showSelectionDialog(String title) {
    final controller = Get.put(AppSettingsController());
    return Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        child: Container(
          width: Get.width * 0.8,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Text(
                  'Change ${title.toLowerCase()}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Divider(color: Colors.grey[300], thickness: 2),
                const SizedBox(height: 10),

                // Old password
                _buildPasswordField(controller.oldPasswordController, controller, "Old Password", controller.oldPasswordError.value),

                const SizedBox(height: 10),

                // New password
                _buildPasswordField(controller.passwordController, controller, "New Password", controller.passwordError.value),

                const SizedBox(height: 10),

                // Confirm password
                _buildPasswordField(controller.confirmPasswordController, controller, "Confirm Password", controller.confirmPasswordError.value),

                const SizedBox(height: 20),

                // Buttons
                Row(
                  children: [
                    // Cancel
                    // Expanded(
                    //   child: SizedBox(
                    //     height: 40,
                    //     child: ElevatedButton(
                    //       onPressed: () => Get.back(),
                    //       style: ElevatedButton.styleFrom(
                    //         backgroundColor: ApplicationColors.lightRed,
                    //         foregroundColor: Colors.white,
                    //         shape: RoundedRectangleBorder(
                    //           borderRadius: BorderRadius.circular(5),
                    //         ),
                    //         elevation: 0,
                    //       ),
                    //       child: const Text(
                    //         'CANCEL',
                    //         style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    // const SizedBox(width: 12),
                    // OK
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () {
                            if (controller.validateFields()) {
                              Get.back();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ApplicationColors.lightRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Change password',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildPasswordField(
    TextEditingController textController,
    AppSettingsController controller,
    String hint,
    String errorText,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          alignment: Alignment.center,
          height: 50,
          decoration: BoxDecoration(
            border: Border.all(
              color: errorText.isEmpty ? ApplicationColors.lightRed : ApplicationColors.lightRed,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: textController,
            obscureText: controller.isPasswordVisible.value,
            style: const TextStyle(fontSize: 14, color: Colors.black, letterSpacing: 2.0),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(fontSize: 14, color: Colors.grey[500], letterSpacing: 1.5),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              suffixIcon: IconButton(
                icon: Icon(
                  controller.isPasswordVisible.value ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: controller.togglePasswordVisibility,
              ),
            ),
          ),
        ),
        if (errorText.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 8),
            child: Text(
              errorText,
              style: const TextStyle(color: Colors.red, fontSize: 11),
            ),
          ),
      ],
    );
  }
}
