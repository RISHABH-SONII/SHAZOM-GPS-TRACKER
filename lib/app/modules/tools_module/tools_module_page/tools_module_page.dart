import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/POI_module/POI_module_page/POI_module_page.dart';

import '../../../theme/app_colors.dart';
import '../../Geofences_module/Geofences_module_page/Geofences_module_page.dart';
import '../../configure_alerts_module/configure_alerts_module_page/configure_alerts_module_page.dart';
import '../../rulers_module/rulers_module_page/rulers_module_page.dart';
import '../../send_command_module/send_command_page/send_command_page.dart';
import '../../show_point_module/show_point_page/show_point_page.dart';

class ToolsModulePage extends StatelessWidget {
  const ToolsModulePage({super.key});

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
          "Tools",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 15,
            ),
            _buildDropdown(
              "Notifications",
              " Alert",
              () {
                Get.to(ConfigureAlertsModulePage());
              },
            ),
            const SizedBox(
              height: 10,
            ),
            _buildDropdown(
              "Map Objects",
              " Geofencing",
              () {
                Get.to(GeofencesModulePage());
              },
            ),
            const SizedBox(
              height: 15,
            ),
            _buildDropdown(
              "Map Utilities",
              " Ruler",
              () {
                Get.to(RulersModulePage());
              },
            ),
            const SizedBox(
              height: 10,
            ),
            _buildDropdown(
              "Commands",
              " GPRS commands",
              () {
                Get.to(SendCommandScreen());
              },
            ),
            const SizedBox(
              height: 50,
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String title, VoidCallback onntap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w400),
              ),
              InkWell(
                onTap: onntap,
                child: Container(
                    height: 47,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey.shade200,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.w400),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                        )
                      ],
                    )),
              ),
            ],
          ),
        ),
        if (label == "Map Objects")
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    Get.to(PoiModulePage());
                  },
                  child: Container(
                      height: 47,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade200,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            " POI",
                            style: TextStyle(fontWeight: FontWeight.w400),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          )
                        ],
                      )),
                ),
              ],
            ),
          ),
        if (label == "Map Utilities")
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    Get.to(ShowPointPage());
                  },
                  child: Container(
                      height: 47,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade200,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            " Show Point",
                            style: TextStyle(fontWeight: FontWeight.w400),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          )
                        ],
                      )),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
