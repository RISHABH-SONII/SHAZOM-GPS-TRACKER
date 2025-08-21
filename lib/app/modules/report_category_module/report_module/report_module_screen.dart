import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/report_category_module/report_module/report_module_controller.dart';
import 'package:shazomgps/app/routes/app_pages.dart';
import 'package:shazomgps/app/utils/asset_images.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

class ReportModuleScreen extends StatelessWidget {
  ReportModuleScreen({super.key});

  final ReportModuleController controller = Get.put(ReportModuleController());

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.grey.shade200,
        appBar: AppBar(
          leading: GestureDetector(
            onTap: () {
              Get.back();
            },
            child: const Icon(
              Icons.arrow_back_ios_sharp,
              color: Color(0xffF84A67),
              size: 20,
            ),
          ),
          actions: [
            IconButton(
              icon: const FaIcon(FontAwesomeIcons.ellipsisVertical,
                  size: 16, color: Color(0xffF84A67)), // three dot menu
              onPressed: () {
                controller.showPopupMenu.value =
                    !controller.showPopupMenu.value;
              },
            ),
          ],
          backgroundColor: Colors.transparent,
          title: Obx(
            () => Text(
              controller.reportName.value,
              style: const TextStyle(
                fontFamily: 'Poppins-Bold',
                fontSize: 20,
                color: Colors.black,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        body: Stack(
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 8.0,horizontal: 16.0),
              decoration: const BoxDecoration(color: Colors.white, boxShadow: [
                BoxShadow(
                  color: Colors.black54,
                  spreadRadius: 10,
                  blurRadius: 10,
                  offset: Offset(0, 10),
                )
              ]),
              child: Column(
                children: [
                  TextFormField(
                    decoration: InputDecoration(
                      hintText: "Search Vehicle",
                      hintStyle: const TextStyle(
                        color: Colors.black54,
                        fontFamily: "Poppins-Regular",
                        fontSize: 12,
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 12, right: 8),
                        child: SizedBox(
                          height: 16,  // smaller size
                          width: 16,
                          child: Image.asset(
                            "assets/images/search_icon.png",
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 24,  // controls padding space
                        minHeight: 24,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(color: Colors.black26, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: const BorderSide(color: Color(0xffF84A67), width: 1.5),
                      ),
                    ),

                  )
                ],
              ),
            ),
            const Center(child: Text("Report data")),

            //popup widgets
            Obx(
              () => controller.showPopupMenu.value
                  ? Container(
                      color: Colors.black54.withValues(alpha: 0.5),
                      // dim background
                      child: Center(
                        child: Container(
                          width: 300,
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                "Select Export option",
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontFamily: "Poppins-Bold",
                                  fontSize: 20,
                                ),
                              ),
                              const Divider(color: Colors.black, thickness: 2),
                              _listPointOptions("Export to Excel"),
                              _listPointOptions("Export to PDF"),
                              const SizedBox(height: 5),
                              _popUpActionButtons(),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  //popup widgets
  Widget _listPointOptions(String label) {
    return Obx(
      () {
        bool isSelected = controller.popupSelectedOption.value == label;
        return GestureDetector(
          onTap: () {
            controller.popupSelectedOption.value = label;
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Color(0xffF84A67), width: 2),
                    color: isSelected ? Color(0xffF84A67) : Colors.transparent,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black,
                    fontFamily: "Poppins-Regular",
                    fontSize: 14,
                    fontWeight: FontWeight.w200,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _popUpActionButtons() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              controller.showPopupMenu.value = false;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color(0xffF84A67),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text(
                "CANCEL",
                style: TextStyle(
                    fontFamily: "Poppins-Bold",
                    color: Colors.white,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () {
              controller.showPopupMenu.value = false;
              SnackBarHelper.showSnackbar(title: "", message: "Getting Back");
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color(0xffF84A67),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text(
                "EXPORT",
                style: TextStyle(
                    fontFamily: "Poppins-Bold",
                    color: Colors.white,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
