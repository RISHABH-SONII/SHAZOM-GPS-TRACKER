import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/report_category_module/report_category_module_controller.dart';
import 'package:shazomgps/app/routes/app_pages.dart';

class ReportCategoryModuleScreen extends StatelessWidget {
  ReportCategoryModuleScreen({super.key});

  final ReportCategoryModuleController controller = Get.put(ReportCategoryModuleController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          "Reports",
          style: TextStyle(
            fontFamily: 'Poppins-Bold',
            fontSize: 20,
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                ),
                itemCount: controller.reportOptions.length,
                itemBuilder: (context, index) {
                  final item = controller.reportOptions[index];
                  return GestureDetector(
                    onTap: () {
                      Get.toNamed(Routes.dashBoardReportScreen,arguments: {
                        "reportCategory":item['label']??"",
                      });
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.asset(
                            item['image'],
                            height: 55,
                            width: 55,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            item['label'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontFamily: "Poppins-Regular",
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
