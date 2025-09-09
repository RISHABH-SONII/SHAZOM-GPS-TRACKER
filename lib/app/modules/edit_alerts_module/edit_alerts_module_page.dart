import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/theme/app_colors.dart' show ApplicationColors;

import 'edit_alerts_module_controller.dart';

class EditAlertsModulePage extends StatelessWidget {
  EditAlertsModuleController controller = Get.put(EditAlertsModuleController());
  EditAlertsModulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        titleSpacing: 6,
        leading: InkWell(
          onTap: (){
            Get.back(result: true);
          },
          child:
              const Icon(Icons.arrow_back_ios, size: 24, color: Colors.white),
        ),
        title: const Text(
          "Edit Alert",
          style: TextStyle(
              fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      body: Obx(
        () => Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _titleWithBadge('Name', required: true),
                  const SizedBox(height: 10),
                  _styledTextField(
                    controller: controller.nameController,
                    hintText: 'Enter alert name',
                    errorText: controller.nameError.value.isEmpty
                        ? null
                        : controller.nameError.value,
                  ),
                  const SizedBox(height: 16),
                  _titleWithBadge('Type', required: true),
                  const SizedBox(height: 10),
                  Obx(() => DropdownButtonFormField<String>(
                        value: controller.selectedType.value,
                        items: controller.alertTypes
                            .map((t) => DropdownMenuItem<String>(
                                  value: t,
                                  child: Text(
                                      t.replaceAll('_', ' ').toUpperCase()),
                                ))
                            .toList(),
                        onChanged: (v) {
                          controller.selectedType.value = v;
                          controller.typeController.text = v ?? '';
                        },
                        decoration: InputDecoration(
                          hintText: 'Select alert type',
                          border: const OutlineInputBorder(),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey.shade400),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(
                                color: ApplicationColors.lightRed, width: 2),
                          ),
                          errorText: controller.typeError.value.isEmpty
                              ? null
                              : controller.typeError.value,
                        ),
                        iconEnabledColor: ApplicationColors.lightRed,
                      )),
                  const SizedBox(height: 10),
                  Obx(() => controller.selectedType.value != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _titleWithBadge('Duration', required: true),
                            const SizedBox(height: 10),
                            _styledTextField(
                              controller: controller.durationController,
                              hintText: 'Enter duration value',
                              keyboardType: TextInputType.number,
                              maxLength: 7,
                              errorText: controller.durationError.value.isEmpty
                                  ? null
                                  : controller.durationError.value,
                            ),
                            const SizedBox(height: 10),
                          ],
                        )
                      : const SizedBox.shrink()),
                  const SizedBox(height: 16),
                  _titleWithBadge('Devices', required: true),
                  const SizedBox(height: 6),
                  _styledTextField(
                    controller: controller.deviceSearchController,
                    hintText: 'Search devices',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    onChanged: controller.filterDevices,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 240),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Obx(() {
                      // Force rebuild by accessing both lists
                      final filtered = controller.filteredDevices;
                      final selected = controller.selectedDevices;

                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final device = filtered[index];
                          return Obx(() {
                            final isSelected =
                                selected.any((d) => d.id == device.id);
                            return CheckboxListTile(
                              key: ValueKey('device_${device.id}'),
                              title: Text(device.name ?? 'Unknown'),
                              value: isSelected,
                              activeColor: ApplicationColors.lightRed,
                              checkColor: Colors.white,
                              onChanged: (checked) {
                                if (checked == true) {
                                  if (!selected.any((d) => d.id == device.id)) {
                                    controller.selectedDevices.add(device);
                                  }
                                } else {
                                  controller.selectedDevices
                                      .removeWhere((d) => d.id == device.id);
                                }
                                controller.devicesError.value = '';
                              },
                            );
                          });
                        },
                      );
                    }),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          // Select ALL devices across the list
                          controller.selectedDevices
                              .assignAll(controller.availableDevices);
                          controller.devicesError.value = '';
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: ApplicationColors.lightRed,
                        ),
                        child: const Text('Select All'),
                      ),
                      TextButton(
                        onPressed: () {
                          // Uncheck ALL devices and clear selected container
                          controller.selectedDevices.clear();
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: ApplicationColors.lightRed,
                        ),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  // Selected devices pills container
                  Obx(() {
                    final selected = controller.selectedDevices;
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(top: 4, bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: selected.isEmpty
                          ? const Text(
                              'No devices selected',
                              style: TextStyle(color: Colors.grey),
                            )
                          : Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: selected
                                  .map((d) => Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: ApplicationColors.lightRed
                                              .withOpacity(0.1),
                                          border: Border.all(
                                              color:
                                                  ApplicationColors.lightRed),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          d.name ?? 'Device',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ))
                                  .toList(),
                            ),
                    );
                  }),
                  if (controller.devicesError.value.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        controller.devicesError.value,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  const Divider(),
                  const SizedBox(height: 8),
                  _titleWithBadge('Notifications', required: false),
                  SwitchListTile(
                    title: const Text('Sound Notifications'),
                    value: controller.soundNotification.value,
                    activeColor: ApplicationColors.lightRed,
                    onChanged: (v) => controller.soundNotification.value = v,
                  ),
                  SwitchListTile(
                    title: const Text('Push Notifications'),
                    value: controller.pushEnabled.value,
                    activeColor: ApplicationColors.lightRed,
                    onChanged: (v) => controller.pushEnabled.value = v,
                  ),
                  SwitchListTile(
                    title: const Text('Email Notifications'),
                    value: controller.emailEnabled.value,
                    activeColor: ApplicationColors.lightRed,
                    onChanged: (v) => controller.emailEnabled.value = v,
                  ),
                  if (controller.emailEnabled.value)
                    _styledTextField(
                      controller: controller.emailController,
                      hintText: 'Emails (separate with ;)',
                      errorText: controller.emailError.value.isEmpty
                          ? null
                          : controller.emailError.value,
                    ),
                  if (controller.emailEnabled.value)
                    Text(
                        'You can enter multiple emails separated by semicolons (;). ex: user@example.com;user1@example.com',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600)),
                  const SizedBox(height: 16),
                  // Update button with change detection
                  Obx(() => SizedBox(
                        height: 60,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:  controller.hasChanges.value
                                  ? controller.editAlert
                                  : null, // Disable if no changes
                          style: ElevatedButton.styleFrom(
                            backgroundColor: controller.hasChanges.value
                                ? ApplicationColors.lightRed
                                : Colors.grey.shade400, // Grey when disabled
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                              controller.hasChanges.value
                                  ? 'Update Alert'
                                  : 'No Changes',
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w600)),
                        ),
                      )),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _titleWithBadge(String title, {required bool required}) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: required
                ? ApplicationColors.lightRed.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            required ? 'Required' : 'Optional',
            style: TextStyle(
              fontSize: 11,
              color: required ? ApplicationColors.lightRed : Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _styledTextField({
    required TextEditingController controller,
    String? hintText,
    String? errorText,
    Widget? prefixIcon,
    ValueChanged<String>? onChanged,
    TextInputType? keyboardType,
    int? maxLength,
  }) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      maxLength: maxLength,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon,
        errorText: errorText,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: ApplicationColors.lightRed, width: 2),
        ),
        border: const OutlineInputBorder(),
        counterText: maxLength != null ? '' : null, // Hide counter
      ),
    );
  }
}
