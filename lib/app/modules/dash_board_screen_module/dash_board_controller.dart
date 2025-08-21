import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/report_category_module/report_category_module_screen.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_page.dart';

class DashBoardController extends GetxController{
  var currentIndex = 2.obs;
  final List<Widget> screens = [
    Center(child: Text("Dashboard")),
    Center(child: Text("Location")),
    VehicleInfoPage(),
    ReportCategoryModuleScreen(),
    Center(child: Text("Settings")),
  ];

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }
}