import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/report_category_module/report_module/report_module_controller.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'package:shazomgps/app/utils/app_extensions.dart';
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
                controller.reportCategoryName.value,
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
              onPressed: () => _showDialogue(context),
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              padding:
                  const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
              decoration: const BoxDecoration(color: Colors.white, boxShadow: [
                BoxShadow(
                    color: Colors.grey, spreadRadius: 0.5, blurRadius: 10),
              ]),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _vehicleSelector(),
                  10.kh,
                  _reportPeriodSelector(),
                  20.kh,
                  _dateSelector(context),
                ],
              ),
            ),
            16.kh,
            Expanded(
              child: Obx(() {
                if (controller.filteredReports.isEmpty) {
                  return Center(
                    child: Text(
                      "${controller.reportCategoryName} is not available",
                      style: const TextStyle(
                        color: ApplicationColors.lightRed,
                        fontSize: 18,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  physics: const AlwaysScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: controller.filteredReports.length,
                  itemBuilder: (context, index) {
                    final report = controller.filteredReports[index];
                    return Column(
                      children: [
                        _reportCard(report),
                        14.kh,
                      ],
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vehicleSelector() {
    return InkWell(
      borderRadius: BorderRadius.circular(25),
      onTap: showVehicleSelectionDialog,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.black, width: 0.9),
        ),
        child: Row(
          children: [
            Image.asset("assets/images/search_icon.png", height: 16, width: 16),
            8.kw,
            Expanded(
              child: Obx(
                () {
                  return Text(
                    controller.searchEntry.value.isEmpty
                        ? "Search Vehicle"
                        : controller.searchEntry.value,
                    style: const TextStyle(fontSize: 14, color: Colors.black),
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportPeriodSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: controller.reportPeriod.map(
        (period) {
          return InkWell(
            onTap: () {
              if (controller.selectedVehicles.isEmpty) {
                SnackBarHelper.showSnackbar(
                  title: "Select Vehicle",
                  message: "Please Select Device.",
                );
                return;
              }
              controller.selectedPeriod.value = period;
              controller.applyReportFilters(); // 🔑 add this
            },
            child: Obx(
              () => Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
                decoration: BoxDecoration(
                  color: controller.selectedPeriod == period
                      ? ApplicationColors.lightRed
                      : const Color(0xffF84A67).withValues(alpha: 0.4),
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
    );
  }

  Widget _dateSelector(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: InkWell(
          onTap: () => pickFromDateTime(context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                color: ApplicationColors.lightRed,
                size: 30,
              ),
              5.kw,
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
                  1.5.kh,
                  Obx(
                    () => Text(
                      controller.fromDate.value,
                      style: const TextStyle(
                        color: ApplicationColors.darkGreen,
                        fontFamily: "Poppins-Regular",
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        )),
        Expanded(
            child: InkWell(
          onTap: () => pickToDateTime(context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                color: ApplicationColors.lightRed,
                size: 30,
              ),
              5.kw,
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
                  1.5.kh,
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
    );
  }

  Widget _reportCard(ReportEntry report) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black54.withValues(alpha: 0.35),
            blurRadius: 8,
            spreadRadius: 0.25,
            offset: const Offset(3, 6),
          )
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.directions_car,
                          color: ApplicationColors.lightRed, size: 22),
                      8.kw,
                      Text(
                        report.vehicleNumber,
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                            fontFamily: "Poppins-Bold"),
                      )
                    ],
                  ),
                  8.kh,
                  Row(
                    children: [
                      const Icon(Icons.access_time_sharp,
                          size: 18, color: ApplicationColors.lightRed),
                      4.kw,
                      Text(
                        controller.fmt.format(report.timestamp),
                        style: const TextStyle(
                            fontSize: 12,
                            fontFamily: "Poppins-Regular",
                            color: Colors.black),
                      ),
                    ],
                  )
                ],
              ),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Icon(Icons.power_settings_new_outlined,
                        color: report.ignitionStatus == "Ignition On"
                            ? ApplicationColors.darkGreen
                            : ApplicationColors.lightBlack,
                        size: 28),
                  ),
                  1.5.kh,
                  Text(
                    report.ignitionStatus,
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: "Poppins-Regular",
                      color: Colors.black,
                    ),
                  ),
                ],
              )
            ],
          ),
          8.kh,
          Row(
            children: [
              const FaIcon(FontAwesomeIcons.locationDot,
                  color: ApplicationColors.lightRed, size: 20),
              4.kw,
              const Expanded(
                child: Text(
                  "Coimbatore, 641008, Kuniyamuthur, India, Tamil Nadu",
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: "Poppins-Regular",
                    color: Colors.black,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // export option dialogue
  Future<void> _showDialogue(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true, // prevent dismiss on tap outside
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          titlePadding:
              const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          actionsPadding: const EdgeInsets.only(
              top: 4.0, left: 16.0, right: 16.0, bottom: 14.0),
          title: Column(
            children: [
              const Text(
                "Select Export option",
                style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontFamily: "Poppins-Bold",
                    fontSize: 20),
              ),
              10.kh,
              const Divider(
                color: Colors.black,
                height: 0.5,
                thickness: 1.5,
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _listPointOptions("Export to Excel"),
              _listPointOptions("Export to PDF"),
            ],
          ),
          actions: [
            GestureDetector(
              onTap: () => Navigator.pop(context), // close dialog,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 32.0),
                decoration: BoxDecoration(
                  color: const Color(0xffF84A67),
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
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                SnackBarHelper.showSnackbar(title: "", message: "Getting Back");
              }, // close dialog,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 32.0),
                decoration: BoxDecoration(
                  color: const Color(0xffF84A67),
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
          ],
        );
      },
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
              10.kw,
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

  // ---- Pickers ----
  Future<void> pickFromDateTime(BuildContext context) async {
    final d0 = controller.fromDateTime.value;
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: d0,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select date',
    );
    if (date == null) return;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(d0),
      helpText: 'Select time',
    );
    if (time == null) return;

    final dt =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    controller.fromDateTime.value = dt;
    controller.fromDate.value = controller.fmt.format(dt);
    controller.applyReportFilters(); // 🔑 add this
  }

  Future<void> pickToDateTime(BuildContext context) async {
    final d0 = controller.toDateTime.value;
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: d0,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select date',
    );
    if (date == null) return;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(d0),
      helpText: 'Select time',
    );
    if (time == null) return;

    final dt =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    controller.toDateTime.value = dt;
    controller.toDate.value = controller.fmt.format(dt);
    controller.applyReportFilters(); // 🔑 add this
  }

  // vehicle selection dialog
  Future<void> showVehicleSelectionDialog() async {
    controller.vehicleSearchController.clear();
    controller.filterVehicles(''); // reset to full list

    // Build a local set of selected ids from persisted selection
    final initiallySelectedIds =
        controller.selectedVehicles.map((e) => e.id).toSet();

    const dialogColor = Color(0xffF84A67);

    await Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 60),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              // local, mutable set drives check UI
              final Set<String> selectedIds = initiallySelectedIds;

              return Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() => selectedIds.clear());
                          },
                          child: const Text(
                            'Clear All',
                            style: TextStyle(
                              color: dialogColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: dialogColor, width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: controller.vehicleSearchController,
                      onChanged: controller.filterVehicles,
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  20.kh,

                  // List (reacts to filtering)
                  Expanded(
                    child: Obx(() => ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: controller.filteredVehicles.length,
                          separatorBuilder: (_, __) => 8.kh,
                          itemBuilder: (_, i) {
                            final v = controller.filteredVehicles[i];
                            final isSelected = selectedIds.contains(v.id);

                            return InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    selectedIds.remove(v.id);
                                  } else {
                                    selectedIds.add(v.id);
                                  }
                                });
                              },
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    // square checkbox
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: isSelected
                                                ? dialogColor
                                                : Colors.grey.shade600,
                                            width: 2),
                                        borderRadius: BorderRadius.circular(4),
                                        color: isSelected
                                            ? dialogColor
                                            : Colors.transparent,
                                      ),
                                    ),
                                    16.kw,
                                    Expanded(
                                      child: Text(
                                        v.displayText,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black87),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )),
                  ),

                  // Buttons
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: () => Get.back(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: dialogColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28)),
                                elevation: 0,
                              ),
                              child: const Text('CANCEL',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1)),
                            ),
                          ),
                        ),
                        16.kw,
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: () {
                                // Persist chosen items
                                final chosen = controller.availableVehicles
                                    .where((v) => selectedIds.contains(v.id))
                                    .toList();
                                controller.selectedVehicles.assignAll(chosen);

                                // Update pill text
                                controller.searchEntry.value =
                                    chosen.map((e) => e.number).join(', ');

                                controller.applyReportFilters();

                                // controller.s =
                                //     chosen.map((e) => e.number).join(', ');

                                Get.back();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: dialogColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28)),
                                elevation: 0,
                              ),
                              child: const Text('Apply',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}
