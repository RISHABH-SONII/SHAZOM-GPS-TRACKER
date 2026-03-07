import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'report_module_controller.dart';

class ReportModuleScreen extends StatelessWidget {
  final ReportModuleController controller = Get.put(ReportModuleController());

  ReportModuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_ios, size: 22, color: Colors.white),
        ),
        title: Obx(() => Text(
          controller.reportTitle.value,
          style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 20,
              fontFamily: "Poppins-Bold"),
        )),
        backgroundColor: ApplicationColors.lightRed,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _deviceSelector(context),
            const SizedBox(height: 20),
            _typeDropdown(),
            const SizedBox(height: 20),
            _dateSection(context),
            const SizedBox(height: 20),
            _timeSection(context),
            const SizedBox(height: 20),
            _formatDropdown(),
            const SizedBox(height: 20),
            _generateButton(),
            const SizedBox(height: 30),
            _scheduleSection(context),
          ],
        ),
      ),
    );
  }

  Widget _typeDropdown() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Obx(() {
        return DropdownButtonFormField<String>(
          value: controller.selectedTypeName.value,
          decoration: InputDecoration(
            labelText: "Report Type",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: ReportModuleController.reportTypes.keys.map((name) {
            return DropdownMenuItem<String>(
              value: name,
              child: Text(name, style: const TextStyle(fontSize: 13)),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) controller.selectedTypeName.value = val;
          },
        );
      }),
    );
  }

  Widget _formatDropdown() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Obx(() {
        return DropdownButtonFormField<String>(
          value: controller.selectedFormat.value.isEmpty
              ? null
              : controller.selectedFormat.value,
          decoration: InputDecoration(
            labelText: "Format",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: controller.formats.map((opt) {
            return DropdownMenuItem<String>(
              value: opt,
              child: Text(opt, style: const TextStyle(fontSize: 14)),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) controller.selectedFormat.value = val;
          },
        );
      }),
    );
  }

  Widget _dateSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Select Date",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _datePickerField(context, "Date from", true)),
              const SizedBox(width: 10),
              Expanded(child: _datePickerField(context, "Date to", false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _datePickerField(BuildContext context, String label, bool isFrom) {
    return Obx(() {
      final date = isFrom ? controller.fromDate.value : controller.toDate.value;
      return InkWell(
        onTap: () => controller.pickDate(context, isFrom),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          child: Text(date, style: const TextStyle(fontSize: 14)),
        ),
      );
    });
  }

  Widget _timeSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Select Time",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _timePickerField(context, "Time from", true)),
              const SizedBox(width: 10),
              Expanded(child: _timePickerField(context, "Time to", false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timePickerField(BuildContext context, String label, bool isFrom) {
    return Obx(() {
      final currentTime = isFrom ? controller.fromTime.value : controller.toTime.value;

      return InkWell(
        onTap: () async {
          final initialTime = TimeOfDay.now();
          final picked = await showTimePicker(
            context: context,
            initialTime: initialTime,
            builder: (context, child) {
              // Force 12-hour format
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
                child: child!,
              );
            },
          );
          if (picked != null) {
            final formatted = "${picked.hour.toString().padLeft(2,'0')}:${picked.minute.toString().padLeft(2,'0')}:00";
            if (isFrom) {
              controller.fromTime.value = formatted;
            } else {
              controller.toTime.value = formatted;
            }
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12)),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          child: Text(
            currentTime,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      );
    });
  }


  Widget _deviceSelector(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Devices",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => controller.showDeviceSelectionDialog(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
              ),
              child: Obx(() {
                final label = controller.selectedDevices.isEmpty
                    ? "Select Devices"
                    : controller.selectedDevices
                        .map((d) => d.name ?? 'Unknown')
                        .join(', ');
                return Text(
                  label,
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                  overflow: TextOverflow.ellipsis,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _generateButton() {
    return Obx(() {
      final loading = controller.isLoading.value;
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: loading
                ? ApplicationColors.lightRed.withOpacity(0.7)
                : ApplicationColors.lightRed,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: loading ? null : controller.generateReport,
          child: loading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : const Text(
                  "GENERATE REPORT",
                  style: TextStyle(
                      fontFamily: "Poppins-Bold",
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700),
                ),
        ),
      );
    });
  }

  Widget _scheduleSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Schedule Report",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextField(
                controller: controller.emailController,
                decoration: InputDecoration(
                  labelText: "Send to email",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),
              Obx(() {
                final periods = controller.schedulePeriods;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: periods.map((p) {
                    final isSelected =
                        controller.selectedSchedulePeriods.contains(p);
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          backgroundColor: Colors.white,
                          checkmarkColor: Colors.white,
                          label: Center(child: Text(p)),
                          selected: isSelected,
                          onSelected: (_) => controller.toggleSchedulePeriod(p),
                          selectedColor: ApplicationColors.lightRed,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                                color: isSelected
                                    ? ApplicationColors.lightRed
                                    : ApplicationColors.black26,
                                width: 1),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              }),
              const SizedBox(height: 16),
              _timePicker(context),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ApplicationColors.lightRed,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: controller.scheduleReport,
                  child: const Text("SCHEDULE REPORT",
                      style: TextStyle(
                          color: Colors.white,
                          fontFamily: "Poppins-Bold",
                          fontSize: 16)),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _timePicker(BuildContext context) {
    return Obx(() {
      return InkWell(
        onTap: () => controller.pickScheduleTime(context),
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: "Time",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(controller.scheduleTime.value,
              style: const TextStyle(fontSize: 14)),
        ),
      );
    });
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      );
}

// import 'package:flutter/material.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:get/get.dart';
// import 'package:shazomgps/app/modules/report_category_module/report_module/report_module_controller.dart';
// import 'package:shazomgps/app/theme/app_colors.dart';
// import 'package:shazomgps/app/utils/app_extensions.dart';
// import 'package:shazomgps/app/utils/asset_images.dart';
// import 'package:shazomgps/app/utils/snackBar.dart';
//
// class ReportModuleScreen extends StatelessWidget {
//   ReportModuleScreen({super.key});
//
//   final ReportModuleController controller = Get.put(ReportModuleController());
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => FocusScope.of(context).unfocus(),
//       child: Scaffold(
//         backgroundColor: Colors.grey.shade200,
//         appBar: AppBar(
//           foregroundColor: Colors.black,
//           backgroundColor: Colors.white,
//           leading: IconButton(
//             onPressed: Get.back,
//             icon: const Icon(Icons.arrow_back_ios_sharp,
//                 color: Color(0xffF84A67), size: 20),
//           ),
//           title: Obx(() => Text(
//                 controller.reportCategoryName.value,
//                 style: const TextStyle(
//                     fontFamily: 'Poppins-Bold',
//                     fontSize: 20,
//                     color: Colors.black,
//                     fontWeight: FontWeight.w700),
//               )),
//           actions: [
//             IconButton(
//               icon: const FaIcon(FontAwesomeIcons.ellipsisVertical,
//                   size: 16, color: Color(0xffF84A67)),
//               onPressed: () => _showDialogue(context),
//             ),
//           ],
//         ),
//         body: Column(
//           children: [
//             Container(
//               padding:
//                   const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
//               decoration: const BoxDecoration(color: Colors.white, boxShadow: [
//                 BoxShadow(
//                     color: Colors.grey, spreadRadius: 0.5, blurRadius: 10),
//               ]),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   _vehicleSelector(),
//                   10.kh,
//                   _reportPeriodSelector(),
//                   20.kh,
//                   _dateSelector(context),
//                 ],
//               ),
//             ),
//             16.kh,
//             Expanded(
//               child: Obx(() {
//                 if (controller.filteredReports.isEmpty) {
//                   return Center(
//                     child: Text(
//                       "${controller.reportCategoryName} is not available",
//                       style: const TextStyle(
//                         color: ApplicationColors.lightRed,
//                         fontSize: 18,
//                       ),
//                     ),
//                   );
//                 }
//                 return ListView.builder(
//                   padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                   physics: const AlwaysScrollableScrollPhysics(),
//                   shrinkWrap: true,
//                   itemCount: controller.filteredReports.length,
//                   itemBuilder: (context, index) {
//                     final report = controller.filteredReports[index];
//                     return Column(
//                       children: [
//                         _reportCard(report),
//                         14.kh,
//                       ],
//                     );
//                   },
//                 );
//               }),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _vehicleSelector() {
//     return InkWell(
//       borderRadius: BorderRadius.circular(25),
//       onTap: showVehicleSelectionDialog,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(25),
//           border: Border.all(color: Colors.black, width: 0.9),
//         ),
//         child: Row(
//           children: [
//             Image.asset("assets/images/search_icon.png", height: 16, width: 16),
//             8.kw,
//             Expanded(
//               child: Obx(
//                 () {
//                   return Text(
//                     controller.searchEntry.value.isEmpty
//                         ? "Search Vehicle"
//                         : controller.searchEntry.value,
//                     style: const TextStyle(fontSize: 14, color: Colors.black),
//                     overflow: TextOverflow.ellipsis,
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _reportPeriodSelector() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: controller.reportPeriod.map(
//         (period) {
//           return InkWell(
//             onTap: () {
//               if (controller.selectedVehicles.isEmpty) {
//                 SnackBarHelper.showSnackbar(
//                   title: "Select Vehicle",
//                   message: "Please Select Device.",
//                 );
//                 return;
//               }
//               controller.selectedPeriod.value = period;
//               controller.applyReportFilters(); // 🔑 add this
//             },
//             child: Obx(
//               () => Container(
//                 padding:
//                     const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
//                 decoration: BoxDecoration(
//                   color: controller.selectedPeriod == period
//                       ? ApplicationColors.lightRed
//                       : const Color(0xffF84A67).withValues(alpha: 0.4),
//                   borderRadius: BorderRadius.circular(25),
//                 ),
//                 child: Text(
//                   period,
//                   style: TextStyle(
//                       color: controller.selectedPeriod == period
//                           ? ApplicationColors.white
//                           : ApplicationColors.lightRed),
//                 ),
//               ),
//             ),
//           );
//         },
//       ).toList(),
//     );
//   }
//
//   Widget _dateSelector(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//             child: InkWell(
//           onTap: () => pickFromDateTime(context),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Icon(
//                 Icons.calendar_today_outlined,
//                 color: ApplicationColors.lightRed,
//                 size: 30,
//               ),
//               5.kw,
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "From Date",
//                     style: TextStyle(
//                       color: Colors.black,
//                       fontFamily: "Poppins-Regular",
//                       fontSize: 10,
//                     ),
//                   ),
//                   1.5.kh,
//                   Obx(
//                     () => Text(
//                       controller.fromDate.value,
//                       style: const TextStyle(
//                         color: ApplicationColors.darkGreen,
//                         fontFamily: "Poppins-Regular",
//                         fontSize: 10,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   )
//                 ],
//               )
//             ],
//           ),
//         )),
//         Expanded(
//             child: InkWell(
//           onTap: () => pickToDateTime(context),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Icon(
//                 Icons.calendar_today_outlined,
//                 color: ApplicationColors.lightRed,
//                 size: 30,
//               ),
//               5.kw,
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "End Date",
//                     style: TextStyle(
//                       color: Colors.black,
//                       fontFamily: "Poppins-Regular",
//                       fontSize: 10,
//                     ),
//                   ),
//                   1.5.kh,
//                   Obx(
//                     () => Text(
//                       controller.toDate.value,
//                       style: const TextStyle(
//                           color: ApplicationColors.lightRed,
//                           fontFamily: "Poppins-Regular",
//                           fontSize: 10,
//                           fontWeight: FontWeight.w500),
//                     ),
//                   )
//                 ],
//               )
//             ],
//           ),
//         )),
//       ],
//     );
//   }
//
//   Widget _reportCard(ReportEntry report) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(5),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black54.withValues(alpha: 0.35),
//             blurRadius: 8,
//             spreadRadius: 0.25,
//             offset: const Offset(3, 6),
//           )
//         ],
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
//       child: Column(
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       const Icon(Icons.directions_car,
//                           color: ApplicationColors.lightRed, size: 22),
//                       8.kw,
//                       Text(
//                         report.vehicleNumber,
//                         style: const TextStyle(
//                             color: Colors.black,
//                             fontSize: 14,
//                             fontFamily: "Poppins-Bold"),
//                       )
//                     ],
//                   ),
//                   8.kh,
//                   Row(
//                     children: [
//                       const Icon(Icons.access_time_sharp,
//                           size: 18, color: ApplicationColors.lightRed),
//                       4.kw,
//                       Text(
//                         controller.fmt.format(report.timestamp),
//                         style: const TextStyle(
//                             fontSize: 12,
//                             fontFamily: "Poppins-Regular",
//                             color: Colors.black),
//                       ),
//                     ],
//                   )
//                 ],
//               ),
//               Column(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.only(right: 8.0),
//                     child: Icon(Icons.power_settings_new_outlined,
//                         color: report.ignitionStatus == "Ignition On"
//                             ? ApplicationColors.darkGreen
//                             : ApplicationColors.lightBlack,
//                         size: 28),
//                   ),
//                   1.5.kh,
//                   Text(
//                     report.ignitionStatus,
//                     style: const TextStyle(
//                       fontSize: 12,
//                       fontFamily: "Poppins-Regular",
//                       color: Colors.black,
//                     ),
//                   ),
//                 ],
//               )
//             ],
//           ),
//           8.kh,
//           Row(
//             children: [
//               const FaIcon(FontAwesomeIcons.locationDot,
//                   color: ApplicationColors.lightRed, size: 20),
//               4.kw,
//               const Expanded(
//                 child: Text(
//                   "Coimbatore, 641008, Kuniyamuthur, India, Tamil Nadu",
//                   style: TextStyle(
//                     fontSize: 13,
//                     fontFamily: "Poppins-Regular",
//                     color: Colors.black,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ),
//             ],
//           )
//         ],
//       ),
//     );
//   }
//
//   // export option dialogue
//   Future<void> _showDialogue(BuildContext context) {
//     return showDialog(
//       context: context,
//       barrierDismissible: true, // prevent dismiss on tap outside
//       builder: (context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//           titlePadding:
//               const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0),
//           contentPadding:
//               const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//           actionsPadding: const EdgeInsets.only(
//               top: 4.0, left: 16.0, right: 16.0, bottom: 14.0),
//           title: Column(
//             children: [
//               const Text(
//                 "Select Export option",
//                 style: TextStyle(
//                     fontWeight: FontWeight.w500,
//                     fontFamily: "Poppins-Bold",
//                     fontSize: 20),
//               ),
//               10.kh,
//               const Divider(
//                 color: Colors.black,
//                 height: 0.5,
//                 thickness: 1.5,
//               ),
//             ],
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               _listPointOptions("Export to Excel"),
//               _listPointOptions("Export to PDF"),
//             ],
//           ),
//           actions: [
//             GestureDetector(
//               onTap: () => Navigator.pop(context), // close dialog,
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(vertical: 8.0, horizontal: 32.0),
//                 decoration: BoxDecoration(
//                   color: const Color(0xffF84A67),
//                   borderRadius: BorderRadius.circular(5),
//                 ),
//                 child: const Text(
//                   "CANCEL",
//                   style: TextStyle(
//                       fontFamily: "Poppins-Bold",
//                       color: Colors.white,
//                       fontWeight: FontWeight.w700),
//                 ),
//               ),
//             ),
//             GestureDetector(
//               onTap: () {
//                 Navigator.pop(context);
//                 SnackBarHelper.showSnackbar(title: "", message: "Getting Back");
//               }, // close dialog,
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(vertical: 8.0, horizontal: 32.0),
//                 decoration: BoxDecoration(
//                   color: const Color(0xffF84A67),
//                   borderRadius: BorderRadius.circular(5),
//                 ),
//                 child: const Text(
//                   "EXPORT",
//                   style: TextStyle(
//                       fontFamily: "Poppins-Bold",
//                       color: Colors.white,
//                       fontWeight: FontWeight.w700),
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   // Export popup helpers
//   Widget _listPointOptions(String label) {
//     final controller = Get.find<ReportModuleController>();
//     return Obx(() {
//       final isSelected = controller.popupSelectedOption.value == label;
//       return GestureDetector(
//         onTap: () => controller.popupSelectedOption.value = label,
//         child: Container(
//           margin: const EdgeInsets.symmetric(vertical: 6),
//           child: Row(
//             children: [
//               Container(
//                 width: 10,
//                 height: 10,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   border: Border.all(color: const Color(0xffF84A67), width: 2),
//                   color:
//                       isSelected ? const Color(0xffF84A67) : Colors.transparent,
//                 ),
//               ),
//               10.kw,
//               Text(
//                 label,
//                 style: const TextStyle(
//                     color: Colors.black,
//                     fontFamily: "Poppins-Regular",
//                     fontSize: 14,
//                     fontWeight: FontWeight.w200),
//               ),
//             ],
//           ),
//         ),
//       );
//     });
//   }
//
//   // ---- Pickers ----
//   Future<void> pickFromDateTime(BuildContext context) async {
//     final d0 = controller.fromDateTime.value;
//     final DateTime? date = await showDatePicker(
//       context: context,
//       initialDate: d0,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//       helpText: 'Select date',
//     );
//     if (date == null) return;
//
//     final TimeOfDay? time = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.fromDateTime(d0),
//       helpText: 'Select time',
//     );
//     if (time == null) return;
//
//     final dt =
//         DateTime(date.year, date.month, date.day, time.hour, time.minute);
//     controller.fromDateTime.value = dt;
//     controller.fromDate.value = controller.fmt.format(dt);
//     controller.applyReportFilters(); // 🔑 add this
//   }
//
//   Future<void> pickToDateTime(BuildContext context) async {
//     final d0 = controller.toDateTime.value;
//     final DateTime? date = await showDatePicker(
//       context: context,
//       initialDate: d0,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//       helpText: 'Select date',
//     );
//     if (date == null) return;
//
//     final TimeOfDay? time = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.fromDateTime(d0),
//       helpText: 'Select time',
//     );
//     if (time == null) return;
//
//     final dt =
//         DateTime(date.year, date.month, date.day, time.hour, time.minute);
//     controller.toDateTime.value = dt;
//     controller.toDate.value = controller.fmt.format(dt);
//     controller.applyReportFilters(); // 🔑 add this
//   }
//
//   // vehicle selection dialog
//   Future<void> showVehicleSelectionDialog() async {
//     controller.vehicleSearchController.clear();
//     controller.filterVehicles(''); // reset to full list
//
//     // Build a local set of selected ids from persisted selection
//     final initiallySelectedIds =
//         controller.selectedVehicles.map((e) => e.id).toSet();
//
//     const dialogColor = Color(0xffF84A67);
//
//     await Get.dialog(
//       Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 60),
//         child: Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: StatefulBuilder(
//             builder: (context, setState) {
//               // local, mutable set drives check UI
//               final Set<String> selectedIds = initiallySelectedIds;
//
//               return Column(
//                 children: [
//                   // Header
//                   Padding(
//                     padding: const EdgeInsets.all(20),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         GestureDetector(
//                           onTap: () {
//                             setState(() => selectedIds.clear());
//                           },
//                           child: const Text(
//                             'Clear All',
//                             style: TextStyle(
//                               color: dialogColor,
//                               fontSize: 16,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//
//                   // Search
//                   Container(
//                     margin: const EdgeInsets.symmetric(horizontal: 20),
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 16, vertical: 12),
//                     decoration: BoxDecoration(
//                       border: Border.all(color: dialogColor, width: 1.5),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: TextField(
//                       controller: controller.vehicleSearchController,
//                       onChanged: controller.filterVehicles,
//                       decoration: const InputDecoration(
//                         hintText: 'Search',
//                         border: InputBorder.none,
//                         isDense: true,
//                       ),
//                     ),
//                   ),
//                   20.kh,
//
//                   // List (reacts to filtering)
//                   Expanded(
//                     child: Obx(() => ListView.separated(
//                           padding: const EdgeInsets.symmetric(horizontal: 20),
//                           itemCount: controller.filteredVehicles.length,
//                           separatorBuilder: (_, __) => 8.kh,
//                           itemBuilder: (_, i) {
//                             final v = controller.filteredVehicles[i];
//                             final isSelected = selectedIds.contains(v.id);
//
//                             return InkWell(
//                               borderRadius: BorderRadius.circular(8),
//                               onTap: () {
//                                 setState(() {
//                                   if (isSelected) {
//                                     selectedIds.remove(v.id);
//                                   } else {
//                                     selectedIds.add(v.id);
//                                   }
//                                 });
//                               },
//                               child: Container(
//                                 padding:
//                                     const EdgeInsets.symmetric(vertical: 8),
//                                 child: Row(
//                                   children: [
//                                     // square checkbox
//                                     Container(
//                                       width: 24,
//                                       height: 24,
//                                       decoration: BoxDecoration(
//                                         border: Border.all(
//                                             color: isSelected
//                                                 ? dialogColor
//                                                 : Colors.grey.shade600,
//                                             width: 2),
//                                         borderRadius: BorderRadius.circular(4),
//                                         color: isSelected
//                                             ? dialogColor
//                                             : Colors.transparent,
//                                       ),
//                                     ),
//                                     16.kw,
//                                     Expanded(
//                                       child: Text(
//                                         v.displayText,
//                                         style: const TextStyle(
//                                             fontSize: 14,
//                                             fontWeight: FontWeight.w500,
//                                             color: Colors.black87),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         )),
//                   ),
//
//                   // Buttons
//                   Padding(
//                     padding: const EdgeInsets.all(20),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: SizedBox(
//                             height: 44,
//                             child: ElevatedButton(
//                               onPressed: () => Get.back(),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: dialogColor,
//                                 foregroundColor: Colors.white,
//                                 shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(28)),
//                                 elevation: 0,
//                               ),
//                               child: const Text('CANCEL',
//                                   style: TextStyle(
//                                       fontSize: 15,
//                                       fontWeight: FontWeight.w600,
//                                       letterSpacing: 1)),
//                             ),
//                           ),
//                         ),
//                         16.kw,
//                         Expanded(
//                           child: SizedBox(
//                             height: 44,
//                             child: ElevatedButton(
//                               onPressed: () {
//                                 // Persist chosen items
//                                 final chosen = controller.availableVehicles
//                                     .where((v) => selectedIds.contains(v.id))
//                                     .toList();
//                                 controller.selectedVehicles.assignAll(chosen);
//
//                                 // Update pill text
//                                 controller.searchEntry.value =
//                                     chosen.map((e) => e.number).join(', ');
//
//                                 controller.applyReportFilters();
//
//                                 // controller.s =
//                                 //     chosen.map((e) => e.number).join(', ');
//
//                                 Get.back();
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: dialogColor,
//                                 foregroundColor: Colors.white,
//                                 shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(28)),
//                                 elevation: 0,
//                               ),
//                               child: const Text('Apply',
//                                   style: TextStyle(
//                                       fontSize: 15,
//                                       fontWeight: FontWeight.w600)),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//         ),
//       ),
//       barrierDismissible: true,
//     );
//   }
// }
