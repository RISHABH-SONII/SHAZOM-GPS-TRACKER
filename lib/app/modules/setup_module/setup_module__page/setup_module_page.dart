import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../driver_setup_module/driver_setup_module_page/driver_setup_module_page.dart';
import '../../groups_setup_module/groups_setup_module_page/groups_setup_module_page.dart';
import '../setup_module_controller/setup_module_controller.dart';

class SetupModulePage extends StatelessWidget {
  final SetupModuleController controller = Get.put(SetupModuleController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ApplicationColors.white,
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        titleSpacing: 6,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_ios, size: 24, color: Colors.white),
        ),
        title: const Text(
          "Setup",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: 5,
              ),
              color: Colors.grey.shade200,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 15, top: 5),
                    child: Text(
                      "Units",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.save),
                        onPressed: () => controller.saveData(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 15,
            ),
            Obx(() => _buildDropdown(
                  "Units of distance",
                  controller.distanceUnits,
                  controller.selectedDistanceUnit,
                )),
            const SizedBox(
              height: 10,
            ),
            Obx(() => _buildDropdown(
                  "Units of Capacity",
                  controller.capacityUnits,
                  controller.selectedCapacityUnit,
                )),
            const SizedBox(
              height: 10,
            ),
            Obx(() => _buildDropdown(
                  "Units of Altitude",
                  controller.altitudeUnits,
                  controller.selectedAltitudeUnit,
                )),
            const SizedBox(height: 16),
            _buildSectionTitle("Time"),
            const SizedBox(
              height: 15,
            ),
            Obx(() => _buildDropdown(
                  "Weekdays",
                  controller.weekdays,
                  controller.selectedWeekday,
                )),
            const SizedBox(
              height: 10,
            ),
            Obx(() => _buildDropdown(
                  "TimeZone",
                  controller.timezones,
                  controller.selectedTimezone,
                )),
            const SizedBox(height: 16),
            _buildSectionTitle("Objects"),
            const SizedBox(
              height: 10,
            ),
            ListTile(
              title: const Text(
                "Groups",
                style: const TextStyle(fontWeight: FontWeight.w400),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 15),
              onTap: () {
                Get.to(const GroupsSetupModulePage());
              }, // Navigate to Groups screen
            ),
            ListTile(
              title: const Text(
                "Driver",
                style: const TextStyle(fontWeight: FontWeight.w400),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 15),
              onTap: () {
                Get.to(const DriverSetupModulePage());
              }, // Navigate to Driver screen
            ),
            const SizedBox(
              height: 50,
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),
      color: Colors.grey.shade200,
      child: Padding(
        padding: const EdgeInsets.only(left: 15),
        child: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    RxString selectedValue,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: Colors.grey.shade100.withOpacity(0.8),
            ),
            child: DropdownButton<String>(
              style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w500),
              value: selectedValue.value,
              isExpanded: true,
              underline: const SizedBox(),
              items: items.map((value) {
                return DropdownMenuItem(value: value, child: Text(value));
              }).toList(),
              onChanged: (newValue) {
                if (newValue != null) {
                  selectedValue.value = newValue;
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
