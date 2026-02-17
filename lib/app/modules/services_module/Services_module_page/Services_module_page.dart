import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../Services_module_controller/Service_module_controller.dart';


class ServicesModulePage extends StatelessWidget {
  final ServicesModuleController controller = Get.put(ServicesModuleController());

  ServicesModulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f8f8),
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        titleSpacing: 6,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_ios, size: 24, color: Colors.white),
        ),
        title: const Text(
          "Services",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.serviceList.isEmpty) {
          return Center(
            child: controller.isLoading.value
                ? const CircularProgressIndicator(color: ApplicationColors.lightRed)
                : const Text(
              'No Service data found',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          );
        } else {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.serviceList.length,
            itemBuilder: (context, index) {
              final service = controller.serviceList[index];
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: ApplicationColors.greyC4C4),
                ),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  onTap: () {
                    controller.serviceDetails(service);
                    _showServiceBottomSheet(context);
                  },
                  title: Text(
                    service.name ?? '',
                    style: const TextStyle(fontSize: 15, color: ApplicationColors.lightRed),
                  ),
                  subtitle: Row(
                    children: [
                      const Icon(Icons.access_time, size: 13),
                      const SizedBox(width: 5),
                      Text(
                        '${service.createdAt ?? ''}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: ApplicationColors.lightRed, size: 23),
                        onPressed: () {}, // Add edit logic here
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: ApplicationColors.lightRed, size: 23),
                        onPressed: () => controller.removeService(service.id ?? ''),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          controller.clearServiceData();
          _showServiceBottomSheet(context);
        },
        backgroundColor: ApplicationColors.lightRed,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showServiceBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.35,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Close & Save buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, size: 28),
                      onPressed: () => Get.back(),
                    ),
                    IconButton(
                      icon: const Icon(Icons.save_outlined, size: 28),
                      onPressed: () {
                        controller.addService(
                          controller.nameController.text,
                          controller.detailsController.text,
                        );
                      },
                    ),
                  ],
                ),
              ),
              // Name field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Obx(() => TextField(
                  controller: controller.nameController,
                  decoration: InputDecoration(
                    labelText: "Name (Required)",
                    errorText: controller.nameError.value,
                  ),
                )),
              ),
              const SizedBox(height: 10),
              // Details field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Obx(() => TextField(
                  controller: controller.detailsController,
                  decoration: InputDecoration(
                    labelText: "Details",
                    errorText: controller.detailsError.value,
                  ),
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
