import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data_models/send_command_data_model/send_command_data_model.dart';
import '../../../theme/app_colors.dart';
import '../send_command_controller/send_command_controller.dart';

class SendCommandScreen extends StatelessWidget {
  final SendCommandController controller = Get.put(SendCommandController());

  SendCommandScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),

            onPressed: () {
              // debugPrint("canPop => ${Get.key.currentState?.canPop()}");
              // debugPrint("isDialogOpen => ${Get.isDialogOpen}");
              // debugPrint("isBottomSheetOpen => ${Get.isBottomSheetOpen}");
              Get.back();


          }
        ),
        title: const Text(
          'Send Command',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Tab Bar
            Container(
              color: ApplicationColors.lightRed.withOpacity(0.01),
              child: Obx(() => Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => controller.changeTab(0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: controller.selectedTab.value == 0 ? Colors.teal : Colors.transparent,
                                  width: 3.5,
                                ),
                              ),
                            ),
                            child: Text(
                              'GPRS',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => controller.changeTab(1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: controller.selectedTab.value == 1 ? Colors.teal : Colors.transparent,
                                  width: 3.5,
                                ),
                              ),
                            ),
                            child: Text(
                              'SMS',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )),
            ),

            // Content
            Obx(
              () => controller.isLoadingFetching.value
                  ? Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Devices Section
                          Text(
                            'Devices',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Obx(() => Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                              ),
                              decoration: BoxDecoration(
                                color: ApplicationColors.lightRed.withOpacity(0.04),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<DevicesGprs>(
                                  iconDisabledColor: ApplicationColors.appColors0,
                                  iconEnabledColor: ApplicationColors.appColors0,
                                  value: controller.selectedDevice.value,
                                  isExpanded: true,
                                  items: controller.devices.map((DevicesGprs deviceName) {
                                    return DropdownMenuItem<DevicesGprs>(
                                      value: deviceName,
                                      child: Text(
                                        "${deviceName.value}",
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (DevicesGprs? newValue) {
                                    if (newValue != null) {
                                      controller.selectDevice(newValue);
                                    }
                                  },
                                ),
                              ))),

                          const SizedBox(height: 25),

                          // Type Section
                          Text(
                            'Type',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Obx(() => Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                ),
                                decoration: BoxDecoration(
                                  color: ApplicationColors.lightRed.withOpacity(0.04),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: controller.selectedTab.value == 1
                                      ? DropdownButton<SmsTemplates>(
                                          iconDisabledColor: ApplicationColors.appColors0,
                                          iconEnabledColor: ApplicationColors.appColors0,
                                          value: controller.selectedcommandSMSTypes.value,
                                          isExpanded: true,
                                          items: controller.commandSMSTypes.map((SmsTemplates type) {
                                            return DropdownMenuItem<SmsTemplates>(
                                              value: type,
                                              child: Text(
                                                "${type.title}",
                                                style: const TextStyle(fontSize: 14),
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (SmsTemplates? newValue) {
                                            if (newValue != null) {
                                              controller.selectSMSType(newValue);
                                            }
                                          },
                                        )
                                      : DropdownButton<Commands>(
                                          iconDisabledColor: ApplicationColors.appColors0,
                                          iconEnabledColor: ApplicationColors.appColors0,
                                          value: controller.selectedCommandType.value,
                                          isExpanded: true,
                                          items: controller.commandTypes.map((Commands type) {
                                            return DropdownMenuItem<Commands>(
                                              value: type,
                                              child: Text(
                                                "${type.value}",
                                                style: const TextStyle(fontSize: 14),
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (Commands? newValue) {
                                            if (newValue != null) {
                                              controller.selectCommandType(newValue);
                                            }
                                          },
                                        ),
                                ),
                              )),

                          const SizedBox(height: 25),

                          // Message Section
                          Text(
                            'Message',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: controller.messege,
                            cursorColor: ApplicationColors.lightRed,
                            decoration: const InputDecoration(
                              focusedBorder: UnderlineInputBorder(
                                borderSide: BorderSide(
                                  color: ApplicationColors.lightRed,
                                ),
                              ),
                            ),
                            onChanged: (value) => controller.updateMessage(value),
                          ),
                          const SizedBox(height: 20),

                          // Send Button
                          Obx(() => SizedBox(
                                width: double.infinity,
                                height: 45,
                                child: ElevatedButton(
                                  onPressed: controller.isLoading.value ? null : controller.sendCommand,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ApplicationColors.lightRed,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),
                                  child: controller.isLoading.value
                                      ? const SizedBox(
                                          height: 30,
                                          width: 30,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text(
                                          'SEND COMMAND',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              )),
                        ],
                      ),
                    )
                  : const Padding(
                      padding: EdgeInsets.only(top: 50),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: ApplicationColors.lightRed, strokeWidth: 3),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
