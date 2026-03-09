import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../account_module_controller/account_module_controller.dart';

class AccountModulePage extends StatelessWidget {
  const AccountModulePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AccountController());

    return Scaffold(
      backgroundColor: const Color(0xfff8f8f8),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),

            // Profile Card
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16, top: 8),
                child: Stack(
                  alignment: Alignment.centerLeft,
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(width: 90),
                            Text("Account",
                                style:
                                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 30),
                        Obx(() => title("Name: ", controller.name.value)),
                        // const SizedBox(height: 22),
                        // Obx(() => title("User ID: ", controller.userId.value)),
                        // const SizedBox(height: 22),
                        // Obx(() => title("Mobile Number: ", controller.mobile.value)),
                      ],
                    ),
                    const Positioned(
                      top: -35,
                      left: 10,
                      child: CircleAvatar(
                        radius: 35,
                        backgroundImage:
                            AssetImage("assets/images/colorful_icon/profile.png"),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Settings Card
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/images/colorful_icon/setting_icon.png',
                            width: 43, height: 43),
                        const SizedBox(width: 8),
                        const Text("Settings",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // _settingsItem(
                    //   'assets/images/colorful_icon/app_settings.png',
                    //   "App Settings",
                    //   onTap: controller.goToAppSettings,
                    // ),
                    _settingsItem(
                      'assets/images/team.png',
                      "Support Email",
                      onTap: controller.goToSupportEmail,
                    ),
                    _settingsItem(
                      'assets/images/telephone-call.png',
                      "Support Number",
                      onTap: controller.goToSupportNumber,
                    ),
                    _settingsItem(
                      'assets/images/colorful_icon/logout.png',
                      "Sign Out",
                      onTap: controller.signOut,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Version text
            Center(
              child: Obx(() => Text(
                    "version ${controller.version.value}",
                    style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                        fontSize: 12),
                  )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsItem(String icon, String title, {required VoidCallback onTap}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Image.asset(icon, width: 27, height: 27),
      title: Text(title,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.black54.withOpacity(0.7))),
      trailing:
          const Icon(Icons.arrow_right, size: 30, color: ApplicationColors.lightRed),
      onTap: onTap,
    );
  }

  Widget title(String title, String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                fontWeight: FontWeight.w400, fontSize: 13, color: Colors.grey.shade500)),
        Text(name,
            style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Colors.black54.withOpacity(0.6))),
      ],
    );
  }
}
