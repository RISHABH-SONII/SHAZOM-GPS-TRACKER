import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';

class MaintenanceSummaryPage extends StatelessWidget {
  const MaintenanceSummaryPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        titleSpacing: 6,
        leading: InkWell(
          onTap: () {
            Get.back();
          },
          child:
              const Icon(Icons.arrow_back_ios, size: 24, color: Colors.white),
        ),
        title: const Text(
          "Maintenance Summary",
          style: TextStyle(
              fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }
}
