import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/report_category_module/report_module/report_module_controller.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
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
          foregroundColor: Colors.black,
          backgroundColor: Colors.white,
          leading: IconButton(
            onPressed: Get.back,
            icon: const Icon(Icons.arrow_back_ios_sharp,
                color: Color(0xffF84A67), size: 20),
          ),
          title: Obx(() => Text(
                controller.reportName.value,
                style: const TextStyle(
                    fontFamily: 'Poppins-Bold',
                    fontSize: 20,
                    color: Colors.black,
                    fontWeight: FontWeight.w700),
              )),
          actions: [
            IconButton(
              icon: const FaIcon(FontAwesomeIcons.ellipsisVertical,
                  size: 16, color: Color(0xffF84A67)),
              onPressed: () => controller.showPopupMenu.toggle(),
            ),
          ],
        ),
        body: Stack(
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              decoration: const BoxDecoration(color: Colors.white, boxShadow: [
                BoxShadow(
                    color: Colors.grey, spreadRadius: 0.5, blurRadius: 10),
              ]),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Whole pill is tappable
                  InkWell(
                    borderRadius: BorderRadius.circular(25),
                    onTap: controller.showVehicleSelectionDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 6.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Colors.black, width: 0.9),
                      ),
                      child: Row(
                        children: [
                          Image.asset("assets/images/search_icon.png",
                              height: 18, width: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: controller.searchTextFieldController,
                              readOnly: true,
                              showCursor: false,
                              enableInteractiveSelection: false,
                              decoration: const InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                hintText: "Search Vehicle",
                                hintStyle: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10,
                                  fontFamily: "Poppin-Regular",
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: controller.reportPeriod.map(
                      (period) {
                        return InkWell(
                          onTap: () {
                            controller.selectedPeriod.value = period;
                          },
                          child: Obx(
                            () => Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 4.0, horizontal: 16.0),
                              decoration: BoxDecoration(
                                color: controller.selectedPeriod == period
                                    ? ApplicationColors.lightRed
                                    : const Color(0xffF84A67)
                                        .withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Text(
                                period,
                                style: TextStyle(
                                    color: controller.selectedPeriod == period
                                        ? ApplicationColors.white
                                        : ApplicationColors.lightRed),
                              ),
                            ),
                          ),
                        );
                      },
                    ).toList(),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: InkWell(
                        onTap: () => controller.pickFromDateTime(context),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              color: ApplicationColors.lightRed,
                              size: 30,
                            ),
                            const SizedBox(
                              width: 5,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "From Date",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontFamily: "Poppins-Regular",
                                    fontSize: 10,
                                  ),
                                ),
                                const SizedBox(
                                  height: 1.5,
                                ),
                                Obx(
                                  () => Text(
                                    controller.fromDate.value,
                                    style: const TextStyle(
                                        color: ApplicationColors.darkGreen,
                                        fontFamily: "Poppins-Regular",
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500),
                                  ),
                                )
                              ],
                            )
                          ],
                        ),
                      )),
                      Expanded(
                          child: InkWell(
                        onTap: () => controller.pickToDateTime(context),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              color: ApplicationColors.lightRed,
                              size: 30,
                            ),
                            const SizedBox(
                              width: 5,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "End Date",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontFamily: "Poppins-Regular",
                                    fontSize: 10,
                                  ),
                                ),
                                const SizedBox(
                                  height: 1.5,
                                ),
                                Obx(
                                  () => Text(
                                    controller.toDate.value,
                                    style: const TextStyle(
                                        color: ApplicationColors.lightRed,
                                        fontFamily: "Poppins-Regular",
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500),
                                  ),
                                )
                              ],
                            )
                          ],
                        ),
                      )),
                    ],
                  )
                ],
              ),
            ),



            // Export popup overlay
            Obx(() => controller.showPopupMenu.value
                ? Container(
                    color: Colors.black54.withOpacity(0.5),
                    child: Center(
                      child: Container(
                        width: 300,
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 16),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "Select Export option",
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontFamily: "Poppins-Bold",
                                  fontSize: 20),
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
                : const SizedBox()),
          ],
        ),
      ),
    );
  }

  // Export popup helpers
  Widget _listPointOptions(String label) {
    final controller = Get.find<ReportModuleController>();
    return Obx(() {
      final isSelected = controller.popupSelectedOption.value == label;
      return GestureDetector(
        onTap: () => controller.popupSelectedOption.value = label,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xffF84A67), width: 2),
                  color:
                      isSelected ? const Color(0xffF84A67) : Colors.transparent,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                    color: Colors.black,
                    fontFamily: "Poppins-Regular",
                    fontSize: 14,
                    fontWeight: FontWeight.w200),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _popUpActionButtons() {
    final controller = Get.find<ReportModuleController>();
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => controller.showPopupMenu.value = false,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: const Color(0xffF84A67),
                  borderRadius: BorderRadius.circular(5)),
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
                  color: const Color(0xffF84A67),
                  borderRadius: BorderRadius.circular(5)),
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
