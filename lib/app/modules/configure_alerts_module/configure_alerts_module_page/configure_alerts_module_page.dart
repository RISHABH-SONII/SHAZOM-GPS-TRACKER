import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../add_alerts_module/add_alerts_module_page/add_alerts_module_page.dart';
import '../configure_alerts_controller/configure_alerts_controller.dart';

class ConfigureAlertsModulePage extends StatelessWidget {
  ConfigureAlertsModulePage({super.key});
  final ConfigureAlertsController controller = Get.put(ConfigureAlertsController());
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
          "Configure Alerts",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3), // shadow color
              blurRadius: 8, // soften shadow
              spreadRadius: 2, // extend shadow
              offset: const Offset(0, 4), // move shadow down-right
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: FloatingActionButton(
            onPressed: () {
              Get.to(AddAlertsModulePage());
            },
            backgroundColor: ApplicationColors.lightRed,
            elevation: 0, // we handle shadow via BoxDecoration
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            // Column(
            //   crossAxisAlignment: CrossAxisAlignment.start,
            //   children: [
            //     _searchItem(
            //       'assets/images/colorful_icon/search_icon.png',
            //       "General Settings",
            //       onTap: () {
            //         showSelectionDialog();
            //       },
            //     ),
            //     controller.configureAlertsList.isNotEmpty
            //         ? SizedBox(
            //             height: MediaQuery.of(context).size.height - kToolbarHeight - 40,
            //             child: ListView.builder(
            //               shrinkWrap: true,
            //               itemCount: controller.configureAlertsList.length,
            //               itemBuilder: (context, index) {
            //                 return Padding(
            //                   padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
            //                   child: InkWell(
            //                     onTap: () {},
            //                     child: Row(
            //                       children: [
            //                         Image.asset(
            //                           'assets/images/car_icon.png',
            //                           height: 20,
            //                           width: 20,
            //                         ),
            //                         const SizedBox(
            //                           width: 15,
            //                         ),
            //                         Text(
            //                           controller.configureAlertsList[index],
            //                           style: const TextStyle(fontSize: 14),
            //                         )
            //                       ],
            //                     ),
            //                   ),
            //                 );
            //               },
            //             ),
            //           )
            //         : Center(
            //             child: Column(
            //               mainAxisAlignment: MainAxisAlignment.center,
            //               crossAxisAlignment: CrossAxisAlignment.center,
            //               children: [
            //                 SizedBox(
            //                   height: MediaQuery.of(context).size.height * 0.35,
            //                 ),
            //                 const Center(
            //                     child: Text(
            //                   "Configure Alert Detail is not available",
            //                   style: TextStyle(color: ApplicationColors.lightRed, fontSize: 16),
            //                 )),
            //               ],
            //             ),
            //           )
            //   ],
            // ),
          ],
        ),
      ),
    );
  }

  Widget _searchItem(String icon, String title, {required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: ApplicationColors.greyC4C4,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        minVerticalPadding: 2,
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Image.asset(icon, width: 27, height: 27),
        ),
        minLeadingWidth: 2,
        title: TextField(
          enabled: false,
          controller: controller.searchmainController,
          onChanged: controller.search,
          style: const TextStyle(fontSize: 14, color: Colors.black, letterSpacing: 2.0),
          decoration: InputDecoration(
            hintStyle: TextStyle(fontSize: 14, color: Colors.grey[500], letterSpacing: 1.5),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
          ),
        ),
        trailing: const Icon(Icons.arrow_drop_down, size: 30, color: ApplicationColors.black4240),
        onTap: onTap,
      ),
    );
  }

  Future showSelectionDialog() {
    final controller = Get.put(ConfigureAlertsController());
    controller.isSearch.value = false;
    return Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        child: Container(
          width: Get.width * 0.8,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
          child: Obx(
            () => SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Divider(color: Colors.grey[300], thickness: 2),
                  const SizedBox(height: 10),
                  _buildPasswordField(controller.searchController, controller, "Old Password"),
                  const SizedBox(
                    height: 10,
                  ),
                  SizedBox(
                    height: 400,
                    child: controller.isSearch.value
                        ? ListView.builder(
                            itemCount: controller.filteredList.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
                                child: InkWell(
                                  onTap: () {
                                    controller.searchmainController.text = controller.filteredList[index];
                                    Get.back();
                                  },
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/car_icon.png',
                                        height: 20,
                                        width: 20,
                                      ),
                                      const SizedBox(
                                        width: 15,
                                      ),
                                      Text(
                                        controller.filteredList[index],
                                        style: const TextStyle(fontSize: 14),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        : ListView.builder(
                            itemCount: controller.vehicleNumber.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
                                child: InkWell(
                                  onTap: () {
                                    controller.searchmainController.text = controller.filteredList[index];
                                    Get.back();
                                  },
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/car_icon.png',
                                        height: 20,
                                        width: 20,
                                      ),
                                      const SizedBox(
                                        width: 15,
                                      ),
                                      Text(
                                        controller.vehicleNumber[index],
                                        style: const TextStyle(fontSize: 14),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildPasswordField(
    TextEditingController textController,
    ConfigureAlertsController controller,
    String hint,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          alignment: Alignment.center,
          height: 50,
          decoration: BoxDecoration(
            border: Border.all(
              color: ApplicationColors.lightRed,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: textController,
            onChanged: controller.search,
            style: const TextStyle(fontSize: 14, color: Colors.black, letterSpacing: 2.0),
            decoration: InputDecoration(
              hintText: "Search Vehicle",
              hintStyle: TextStyle(fontSize: 14, color: Colors.grey[500], letterSpacing: 1.5),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}
