import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/general_settings_module/general_settings_module_page/general_settings_module_page.dart';

import '../../../theme/app_colors.dart';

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
                      onTap: () {},
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/configure_alert.png',
                      "Configure Alerts",
                      onTap: () {},
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/expense.png',
                      "Expense",
                      onTap: () {},
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/driver.png',
                      "Drivers",
                      onTap: () {},
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/notification.png',
                      "Reminders",
                      onTap: () {},
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/group.png',
                      "Groups",
                      onTap: () {},
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/geofence.png',
                      "Geofences",
                      onTap: () {},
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
}
