import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

import '../add_alerts_module_controller/add_alerts_module_controller.dart';

class AddAlertsModulePage extends StatelessWidget {
  final AddAlertsModuleController controller = Get.put(AddAlertsModuleController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        titleSpacing: 6,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(
            color: Colors.white,
            Icons.arrow_back_ios,
            size: 24,
          ),
        ),
        title: const Text(
          "Add Alert",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 10,
            ),
            Obx(() => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: controller.nameController,
                    decoration: InputDecoration(
                      labelText: "Name (Required)",
                      errorText: controller.nameError.value,
                    ),
                  ),
                )),
            const SizedBox(height: 20),

            // Devices Section
            Padding(
              padding: const EdgeInsets.all(0.0),
              child: Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: ApplicationColors.lightRed.withOpacity(0.03),
                  ),
                  height: 40,
                  width: double.infinity,
                  child: const Text(
                    "Devices",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  )),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                      child: InkWell(
                    onTap: () {
                      controller.selectAllDevices();
                    },
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), color: ApplicationColors.white9F9, boxShadow: const [
                        BoxShadow(
                            color: ApplicationColors.greyC4C4, //
                            blurRadius: 1,
                            offset: Offset(0, 2))
                      ]),
                      child: const Text("SELECT ALL"),
                    ),
                  )),
                  const SizedBox(width: 15),
                  Expanded(
                      child: InkWell(
                    onTap: () {
                      controller.deselectAllDevices();
                    },
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), color: ApplicationColors.white9F9, boxShadow: [
                        const BoxShadow(
                            color: ApplicationColors.greyC4C4, //
                            blurRadius: 1,
                            offset: Offset(0, 2))
                      ]),
                      child: const Text("DESELECT ALL"),
                    ),
                  )),
                ],
              ),
            ),

            const SizedBox(height: 15),
            Obx(
              () => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: ApplicationColors.greyC4C4.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  height: 100,
                  child: ListView.builder(
                    itemCount: controller.selectedDevices.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                        child: Row(
                          children: [
                            Text(
                              "${controller.selectedDevices[index]}",
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Device list
            Obx(() => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  child: Container(
                    alignment: Alignment.center,
                    height: 60,
                    decoration: BoxDecoration(
                      color: ApplicationColors.lightRed.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(8), // 🔥 radius = 5
                    ),
                    child: DropdownButtonFormField<String>(
                      value: controller.selectedDevices.isEmpty ? null : controller.selectedDevices.first, // show first selected
                      decoration: const InputDecoration(
                        hintText: "Select Device",
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: controller.devices.map((d) {
                        return DropdownMenuItem<String>(
                          value: d,
                          child: Text(d),
                        );
                      }).toList(),
                      onChanged: (val) {
                        controller.selectedDevices.clear();
                        if (val != null) {
                          controller.selectedDevices.add(val);
                        }
                      },
                    ),
                  ),
                )),

            Obx(() => controller.deviceError.value != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    child: Text(controller.deviceError.value!, style: const TextStyle(color: Colors.red)),
                  )
                : const SizedBox.shrink()),
            const Divider(
              color: ApplicationColors.greyC4C4,
              thickness: 2,
            ),
            const SizedBox(height: 5),

            // Notifications
            Obx(() => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  child: SizedBox(
                    height: 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: controller.soundNotification.value,
                          onChanged: (v) => controller.soundNotification.value = v ?? false,
                        ),
                        const Text(
                          "Sound Notification",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                )),
            Obx(() => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  child: SizedBox(
                    height: 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: controller.pushNotification.value,
                          onChanged: (v) => controller.pushNotification.value = v ?? false,
                        ),
                        const Text(
                          "Push Notification",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                )),
            Obx(() => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  child: SizedBox(
                    height: 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: controller.emailNotification.value,
                          onChanged: (v) => controller.emailNotification.value = v ?? false,
                        ),
                        const Text(
                          "Email Notification",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                )),

            // Email Field

            Obx(() => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  child: TextField(
                    controller: controller.emailController,
                    enabled: true,
                    decoration: InputDecoration(
                      labelStyle: const TextStyle(color: Colors.black87),
                      labelText: "Email",
                      errorText: controller.emailError.value,
                    ),
                  ),
                )),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              child: Text(
                "For multiple emails separate them via semicolon ex.: user@example.com,user1@example.com",
                style: TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 15),

            // Save Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: InkWell(
                onTap: controller.saveAlert,
                child: Center(
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: ApplicationColors.lightRed,
                    ),
                    width: 170,
                    height: 45,
                    child: const Text(
                      "SAVE",
                      style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
