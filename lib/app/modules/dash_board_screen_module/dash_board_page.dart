import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/dash_board_screen_module/dash_board_controller.dart';

import '../location_module/location_module_controller/location_module_controller.dart';

class DashBoardPage extends StatelessWidget {
  DashBoardPage({super.key});

  final DashBoardController controller = Get.put(DashBoardController());
  final LocationModuleController locationModuleController = Get.put(LocationModuleController());
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        extendBody: true, // Important for proper curved bar display
        body: Obx(() {
          return IndexedStack(
            index: controller.currentIndex.value,
            children: controller.screens,
          );
        }),
        bottomNavigationBar: Obx(() {
          return Container(
            decoration: BoxDecoration(boxShadow: [
              BoxShadow(color: Colors.grey.withValues(alpha: 0.55), blurRadius: 10, spreadRadius: 10, offset: const Offset(0, 10)),
            ]),
            child: CurvedNavigationBar(
              index: controller.currentIndex.value,
              height: 65,
              backgroundColor: Colors.transparent,
              color: Colors.white,
              buttonBackgroundColor: Colors.black,
              animationDuration: const Duration(milliseconds: 300),
              items: const [
                Icon(Icons.dashboard, size: 28, color: Colors.red),
                Icon(Icons.location_on, size: 28, color: Colors.red),
                Icon(Icons.directions_car, size: 28, color: Colors.red),
                Icon(Icons.my_library_books_rounded, size: 28, color: Colors.red),
                Icon(Icons.settings, size: 28, color: Colors.red),
              ],
              onTap: (index) {
                if (index == 1) {
                  locationModuleController.loadVehicles();
                }
                controller.currentIndex.value = index;
              },
            ),
          );
        }),
      ),
    );
  }
}
