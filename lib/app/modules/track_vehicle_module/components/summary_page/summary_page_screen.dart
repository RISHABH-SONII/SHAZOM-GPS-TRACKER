import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/summary_page/summary_page_controller.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

class SummaryPageScreen extends StatelessWidget {
  SummaryPageScreen({super.key});

  final SummaryPageController controller = Get.put(SummaryPageController());

  Future<DateTime?> _pickDate(
      BuildContext context, DateTime initialDate) async {
    return await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            useMaterial3: true,
            colorScheme: const ColorScheme.light(
              primary: ApplicationColors.lightRed,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: ApplicationColors.lightRed,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
  }

  // Force 12-hour picker (AM/PM)
  Future<TimeOfDay?> _pickTime(
      BuildContext context, TimeOfDay initialTime) async {
    return await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        final mq =
            MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false);
        return MediaQuery(
          data: mq,
          child: Theme(
            data: Theme.of(context).copyWith(
              useMaterial3: true,
              colorScheme: const ColorScheme.light(
                primary: ApplicationColors.lightRed,
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: Colors.black,
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: ApplicationColors.lightRed,
                ),
              ),
            ),
            child: child!,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back, size: 24, color: Colors.white),
        ),
        title: Text(
          "${controller.deviceName}",
          style: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      body: Obx(
          () {
            return Stack(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          // --------- FROM ---------
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("From:"),
                              Obx(() => InkWell(
                                onTap: () async {
                                  final pickedDate = await _pickDate(
                                      context, controller.fromDate.value);
                                  if (pickedDate != null) {
                                    controller.fromDate.value = pickedDate;
                                  }
                                },
                                child: _pill(controller
                                    .formatDateForUI(controller.fromDate.value)),
                              )),
                              Obx(() => InkWell(
                                onTap: () async {
                                  final initial = controller.fromTime.value ??
                                      const TimeOfDay(hour: 0, minute: 0);
                                  final pickedTime =
                                  await _pickTime(context, initial);
                                  if (pickedTime != null) {
                                    controller.fromTime.value = pickedTime;
                                  }
                                },
                                child: _pill(controller.formatTimeForUI(
                                    context, controller.fromTime.value)),
                              )),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // --------- TO ---------
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("To:     "),
                              Obx(() => InkWell(
                                onTap: () async {
                                  final pickedDate = await _pickDate(
                                      context, controller.toDate.value);
                                  if (pickedDate != null) {
                                    controller.toDate.value = pickedDate;
                                  }
                                },
                                child: _pill(controller
                                    .formatDateForUI(controller.toDate.value)),
                              )),
                              Obx(() => InkWell(
                                onTap: () async {
                                  final initial = controller.toTime.value ??
                                      const TimeOfDay(hour: 23, minute: 59);
                                  final pickedTime =
                                  await _pickTime(context, initial);
                                  if (pickedTime != null) {
                                    controller.toTime.value = pickedTime;
                                  }
                                },
                                child: _pill(controller.formatTimeForUI(
                                    context, controller.toTime.value)),
                              )),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // --------- SUBMIT ---------
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ApplicationColors.lightRed,
                              foregroundColor: ApplicationColors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5)),
                            ),
                            onPressed: () async {
                              if (controller.deviceId != null) {
                                controller.validateAndSubmit(
                                    deviceId: controller.deviceId!);
                              } else {
                                SnackBarHelper.showSnackbar(
                                    title: "Oops", message: "Device not found");
                              }
                            },
                            child: const Text("SHOW SUMMARY",
                                style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: ApplicationColors.black26),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              "Distance sum:",
                              style: TextStyle(
                                color: ApplicationColors.lightRed,
                                fontFamily: "Poppins-Regular",
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 24,
                          ),
                          Expanded(
                            child: Obx(
                                  () => Text(
                                controller.distanceSum.value,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: "Poppins-Regular",
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: ApplicationColors.black26),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              "Top speed:",
                              style: TextStyle(
                                color: ApplicationColors.lightRed,
                                fontFamily: "Poppins-Regular",
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 24,
                          ),
                          Expanded(
                            child: Obx(
                                  () => Text(
                                controller.topSpeedDeviceData.value,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: "Poppins-Regular",
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: ApplicationColors.black26),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              "Move duration",
                              style: TextStyle(
                                color: ApplicationColors.lightRed,
                                fontFamily: "Poppins-Regular",
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 24,
                          ),
                          Expanded(
                            child: Obx(
                                  () => Text(
                                controller.moveDuration.value,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: "Poppins-Regular",
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: ApplicationColors.black26),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              "Stop duration:",
                              style: TextStyle(
                                color: ApplicationColors.lightRed,
                                fontFamily: "Poppins-Regular",
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 24,
                          ),
                          Expanded(
                            child: Obx(
                                  () => Text(
                                controller.stopDuration.value,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: "Poppins-Regular",
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: ApplicationColors.black26),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              "Fuel consumption:",
                              style: TextStyle(
                                color: ApplicationColors.lightRed,
                                fontFamily: "Poppins-Regular",
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 24,
                          ),
                          Expanded(
                            child: Obx(
                                  () => Text(
                                "${controller.fuelConsumptionDeviceData.value} Ltr",
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: "Poppins-Regular",
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: ApplicationColors.black26, height: 20),
                  ],
                ),

                // Loader overlay
                if (controller.isLoading.value)
                  Container(
                    color: Colors.black.withOpacity(0.4),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: ApplicationColors.lightRed,
                      ),
                    ),
                  ),
              ],
            );
          }
      ),
    );
  }

  // small pill widget reused for date/time display
  Widget _pill(String text) {
    return Container(
      width: 125,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: ApplicationColors.greyC4C4.withOpacity(0.25),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      child: Text(
        text,
        style: const TextStyle(color: Colors.black),
        textAlign: TextAlign.center,
      ),
    );
  }
}
