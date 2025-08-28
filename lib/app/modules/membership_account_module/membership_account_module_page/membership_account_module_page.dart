import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/membership_account_module/membership_account_module_controller/membership_account_module_controller.dart';

import '../../../theme/app_colors.dart';

class MembershipAccountModulePage extends StatelessWidget {
  MembershipAccountModulePage({super.key});
  final MembershipAccountModuleController controller = MembershipAccountModuleController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        titleSpacing: 6,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_ios, size: 24, color: Colors.white),
        ),
        title: const Text(
          "Membership",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(
            height: 50,
          ),
          Obx(() => infoWidget("Email : ", controller.email.value)),
          const SizedBox(
            height: 30,
          ),
          Obx(() => infoWidget("Devices limit : ", controller.deviceLimit.value)),
          const SizedBox(
            height: 30,
          ),
          Obx(() => infoWidget("Plan : ", controller.plam.value)),
        ],
      ),
    );
  }

  Widget infoWidget(String title, String name) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text(title), Text(name)],
      ),
    );
  }
}
