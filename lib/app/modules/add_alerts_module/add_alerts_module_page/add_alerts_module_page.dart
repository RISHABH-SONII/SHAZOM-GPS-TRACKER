import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

import '../../../data_models/vehicleList/vehicle_response_model.dart' as item;
import '../add_alerts_module_controller/add_alerts_module_controller.dart';

class AddAlertsModulePage extends StatelessWidget {
  final AddAlertsModuleController controller =
      Get.put(AddAlertsModuleController());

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
          style: TextStyle(
              fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 10,
            ),
            Obx(
              () => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: controller.nameController,
                  decoration: InputDecoration(
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontFamily: "Poppins-ExtraLight",
                      fontWeight: FontWeight.w400,
                    ),
                    labelText: "Name (Required)",
                    errorText: controller.nameError.value,
                    disabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    border: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    errorBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            // Devices Section
            Padding(
              padding: const EdgeInsets.all(0.0),
              child: Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 18),
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.10),
                      blurRadius: 0.5,
                      spreadRadius: 0.5,
                    )
                  ],
                  borderRadius: BorderRadius.circular(5),
                ),
                height: 50,
                width: double.infinity,
                child: const Text(
                  "Devices",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: 15),

            InkWell(
              onTap: () => showVehicleSelectionDialog(),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                child: Obx(
                  () => Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14.0, vertical: 8.0),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.15),
                          blurRadius: 0.5,
                          spreadRadius: 0.5,
                        )
                      ],
                      border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.10)),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (controller.selectedVehicles.isEmpty)
                          const Text(
                            "Select devices",
                            style: TextStyle(color: Colors.grey),
                          )
                        else
                          Expanded(
                            child: Text(
                              controller.selectedVehicles
                                  .map((vehicle) => vehicle.name ?? 'Unnamed')
                                  .join(', '),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // select and deselect buttons row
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
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: ApplicationColors.white9F9
                              .withValues(alpha: 0.95),
                          boxShadow: const [
                            BoxShadow(
                              color: ApplicationColors.greyC4C4, //
                              blurRadius: 1.5,
                              offset: Offset(0, 0),
                            )
                          ],
                        ),
                        child: const Text("SELECT ALL"),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                      child: InkWell(
                    onTap: () {
                      controller.deselectAllDevices();
                    },
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color:
                            ApplicationColors.white9F9.withValues(alpha: 0.95),
                        boxShadow: const [
                          BoxShadow(
                            color: ApplicationColors.greyC4C4, //
                            blurRadius: 1.5,
                            offset: Offset(0, 0),
                          )
                        ],
                      ),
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
                    itemCount: controller.selectedVehicles.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 5, horizontal: 10),
                        child: Row(
                          children: [
                            Text(
                              "${controller.selectedVehicles[index].name}",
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
            // Obx(() => Padding(
            //       padding:
            //           const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            //       child: Container(
            //         alignment: Alignment.center,
            //         height: 60,
            //         decoration: BoxDecoration(
            //           color: ApplicationColors.lightRed.withOpacity(0.03),
            //           borderRadius: BorderRadius.circular(8), // 🔥 radius = 5
            //         ),
            //         child: DropdownButtonFormField<item.Items>(
            //           value: controller.selectedDevice.first,
            //           // show first selected
            //           decoration: const InputDecoration(
            //             hintText: "Select Device",
            //             border: InputBorder.none,
            //             enabledBorder: InputBorder.none,
            //             focusedBorder: InputBorder.none,
            //             errorBorder: InputBorder.none,
            //             focusedErrorBorder: InputBorder.none,
            //             isDense: true,
            //             contentPadding:
            //                 EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            //           ),
            //           items: controller.allDeviceList.map((d) {
            //             return DropdownMenuItem<item.Items>(
            //               value: d,
            //               child: Text("${d.name}"),
            //             );
            //           }).toList(),
            //           onChanged: (val) {
            //             controller.selectedDevice.value = val;
            //           },
            //         ),
            //       ),
            //     )),

            Obx(() => controller.deviceError.value != null
                ? Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    child: Text(controller.deviceError.value!,
                        style: const TextStyle(color: Colors.red)),
                  )
                : const SizedBox.shrink()),
            const Divider(
              color: ApplicationColors.greyC4C4,
              thickness: 2,
            ),
            const SizedBox(height: 5),

            // Notifications
            Obx(() => Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  child: SizedBox(
                    height: 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: controller.soundNotification.value,
                          onChanged: (v) =>
                              controller.soundNotification.value = v ?? false,
                        ),
                        const Text(
                          "Sound Notification",
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                )),
            Obx(() => Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  child: SizedBox(
                    height: 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: controller.pushNotification.value,
                          onChanged: (v) =>
                              controller.pushNotification.value = v ?? false,
                        ),
                        const Text(
                          "Push Notification",
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                )),
            Obx(() => Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  child: SizedBox(
                    height: 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: controller.emailNotification.value,
                          onChanged: (v) =>
                              controller.emailNotification.value = v ?? false,
                        ),
                        const Text(
                          "Email Notification",
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                )),

            // Email Field

            Obx(
              () => Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                child: TextField(
                  controller: controller.emailController,
                  enabled: true,
                  decoration: InputDecoration(
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontFamily: "Poppins-ExtraLight",
                      fontWeight: FontWeight.w400,
                    ),
                    labelText: "Email",
                    errorText: controller.emailError.value,
                    disabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    border: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    errorBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 8,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              child: Text(
                "For multiple emails separate them via semicolon ex.: user@example.com,user1@example.com",
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 15),

            // Save Button
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8.0),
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
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w600),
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

  Future<void> showVehicleSelectionDialog() async {
    // Build a local set of selected ids from persisted selection
    final initiallySelectedIds =
        controller.selectedVehicles.map((e) => e.id).toSet();

    const dialogColor = Color(0xffF84A67);

    await Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 60),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              // local, mutable set drives check UI
              final Set<int?> selectedIds = initiallySelectedIds;

              return Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() => selectedIds.clear());
                          },
                          child: const Text(
                            'Clear All',
                            style: TextStyle(
                              color: dialogColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: dialogColor, width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: controller.vehicleSearchController,
                      onChanged: controller.filterVehicles,
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // List (reacts to filtering)
                  Expanded(
                    child: Obx(() => ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: controller.filteredVehicles.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final v = controller.filteredVehicles[i];
                            final isSelected = selectedIds.contains(v.id);

                            return InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    selectedIds.remove(v.id);
                                  } else {
                                    selectedIds.add(v.id);
                                  }
                                });
                              },
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    // square checkbox
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: isSelected
                                                ? dialogColor
                                                : Colors.grey.shade600,
                                            width: 2),
                                        borderRadius: BorderRadius.circular(4),
                                        color: isSelected
                                            ? dialogColor
                                            : Colors.transparent,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Text(
                                        v.name ?? 'Unnamed Device',
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black87),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )),
                  ),

                  // Buttons
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: () => Get.back(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: dialogColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28)),
                                elevation: 0,
                              ),
                              child: const Text('CANCEL',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: () {
                                // Persist chosen items
                                final chosen = controller.availableVehicles
                                    .where((v) => selectedIds.contains(v.id))
                                    .toList();
                                controller.selectedVehicles.assignAll(chosen);
                                Get.back();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: dialogColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28)),
                                elevation: 0,
                              ),
                              child: const Text('Apply',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}
