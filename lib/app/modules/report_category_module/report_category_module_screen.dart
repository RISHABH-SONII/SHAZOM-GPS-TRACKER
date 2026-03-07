import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/report_category_module/report_category_module_controller.dart';
import 'package:shazomgps/app/routes/app_pages.dart';

class ReportCategoryModuleScreen extends StatelessWidget {
  ReportCategoryModuleScreen({super.key});

  final ReportCategoryModuleController controller =
      Get.put(ReportCategoryModuleController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        // Only show back button when this screen is pushed as a standalone
        // route (not embedded as a tab inside DashBoard's IndexedStack).
        leading: Navigator.canPop(context)
            ? InkWell(
                onTap: Get.back,
                child: const Icon(Icons.arrow_back_ios, size: 22, color: Colors.black),
              )
            : null,
        automaticallyImplyLeading: false,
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
              child: Obx(() {
                // Show loading indicator
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Show error message
                if (controller.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading reports',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.red.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: controller.refreshReports,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                // Show empty state
                if (controller.reportTypes.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No reports available',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Show grid of report types
                return RefreshIndicator(
                  onRefresh: controller.refreshReports,
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: controller.reportTypes.length,
                    itemBuilder: (context, index) {
                      final reportType = controller.reportTypes[index];
                      // Map report titles to asset paths
                      String getReportIcon(String title) {
                        switch (title.toLowerCase()) {
                          case 'events':
                            return 'assets/images/report_icons/events.png';
                          case 'engine hours daily':
                            return 'assets/images/report_icons/engine_hours.png';
                          case 'expenses':
                            return 'assets/images/report_icons/expanses.png';
                          case 'fuel fillings':
                            return 'assets/images/report_icons/fuel_fillings.png';
                          case 'fuel level':
                            return 'assets/images/report_icons/fuel_level.png';
                          case 'fuel thefts':
                            return 'assets/images/report_icons/fuel_theft.png';
                          case 'general information':
                            return 'assets/images/report_icons/general_info.png';
                          case 'ignition on/off':
                            return 'assets/images/report_icons/ignition_off_onn.png';
                          case 'temperature':
                            return 'assets/images/report_icons/temperature.png';
                          case 'travel sheet':
                            return 'assets/images/report_icons/travel_sheet.png';
                          case 'travel sheet custom':
                            return 'assets/images/report_icons/travel_sheetCustom.png';
                          case 'work hours daily':
                            return 'assets/images/report_icons/work_hours.png';
                          default:
                            return 'assets/images/report_icons/general_info.png'; // fallback icon
                        }
                      }
                      return GestureDetector(
                        onTap: () {
                          Get.toNamed(Routes.dashBoardReportScreen, arguments: {
                            "reportCategory": reportType.title,
                            "reportId": reportType.id,
                          });
                        },
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                spreadRadius: 1,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                getReportIcon(reportType.title),
                                height: 50,
                                width: 50,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                reportType.title,
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: "Poppins-Regular",
                                  color: Colors.black,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                          // Center(
                          //   child: Text(
                          //     reportType.title,
                          //     textAlign: TextAlign.center,
                          //     maxLines: 3,
                          //     overflow: TextOverflow.ellipsis,
                          //     style: const TextStyle(
                          //       fontFamily: "Poppins-Regular",
                          //       color: Colors.black,
                          //       fontSize: 16,
                          //       fontWeight: FontWeight.w600,
                          //       height: 1.3,
                          //     ),
                          //   ),
                          // ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
