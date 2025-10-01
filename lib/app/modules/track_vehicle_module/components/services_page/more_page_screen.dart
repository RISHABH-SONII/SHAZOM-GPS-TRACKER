import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/send_command_module/send_command_page/send_command_page.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

class MorePageScreen extends StatelessWidget {
  const MorePageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back, size: 24, color: Colors.white),
        ),
        title: const Text(
          "More",
          style:
              TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              width: double.infinity,
              height: 190,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.20),
                    blurRadius: 0.5,
                    spreadRadius: 0.5,
                  )
                ],
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                borderRadius: BorderRadius.circular(5),
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  GestureDetector(
                    onTap: () => Get.to(SendCommandScreen()),
                    child: const ListTile(
                      titleTextStyle: TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                          fontFamily: "Poppins-Regular"),
                      title: Text("Command"),
                      trailing: Icon(Icons.arrow_forward_ios, size: 14),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      dense: true,
                    ),
                  ),
                  const Divider(color: Colors.grey),
                  const ListTile(
                    titleTextStyle: TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Poppins-Regular"),
                    title: Text("Alert notification"),
                    trailing: Icon(Icons.arrow_forward_ios, size: 14),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    dense: true,
                  ),
                  const Divider(color: Colors.grey),
                  const ListTile(
                    titleTextStyle: TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Poppins-Regular"),
                    title: Text("Geofence set"),
                    trailing: Icon(Icons.arrow_forward_ios, size: 14),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    dense: true,
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 16,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.20),
                    blurRadius: 0.5,
                    spreadRadius: 0.5,
                  )
                ],
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                borderRadius: BorderRadius.circular(5),
              ),
              child: ListView(
                shrinkWrap: true,
                children: const [
                  ListTile(
                    titleTextStyle: TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Poppins-Regular"),
                    title: Text("Service"),
                    trailing: Icon(Icons.arrow_forward_ios, size: 14),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    dense: true,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
