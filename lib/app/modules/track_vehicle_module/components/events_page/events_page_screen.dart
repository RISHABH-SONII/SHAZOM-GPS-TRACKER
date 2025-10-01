import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/events_page/events_page_controller.dart';

import '../../../../theme/app_colors.dart';
import '../../../../utils/snackBar.dart';

class EventsPageScreen extends StatelessWidget {
  EventsPageScreen({super.key});

  final EventsPageController controller = Get.put(EventsPageController());

  Future<DateTime?> _pickDate(BuildContext context, DateTime initialDate) async {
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
  Future<TimeOfDay?> _pickTime(BuildContext context, TimeOfDay initialTime) async {
    return await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        final mq = MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false);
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
      body: Obx(() {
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
                                  final pickedDate =
                                      await _pickDate(context, controller.fromDate.value);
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
                                  final pickedTime = await _pickTime(context, initial);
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
                                  final pickedDate =
                                      await _pickDate(context, controller.toDate.value);
                                  if (pickedDate != null) {
                                    controller.toDate.value = pickedDate;
                                  }
                                },
                                child: _pill(
                                    controller.formatDateForUI(controller.toDate.value)),
                              )),
                          Obx(() => InkWell(
                                onTap: () async {
                                  final initial = controller.toTime.value ??
                                      const TimeOfDay(hour: 23, minute: 59);
                                  final pickedTime = await _pickTime(context, initial);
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
                            controller.validateAndSubmit(deviceId: controller.deviceId!);
                          } else {
                            SnackBarHelper.showSnackbar(
                                title: "Oops", message: "Device not found");
                          }
                        },
                        child: const Text("SHOW EVENTS",
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
                const Divider(color: ApplicationColors.black26),

                Expanded(
                  child: Obx(() {
                    if (controller.data.isEmpty) {
                      return const Center(child: Text("No Event's found"));
                    }
                    // Outer loop for HistoryModel
                    return ListView.builder(
                      itemCount: controller.data.length,
                      itemBuilder: (context, outerIndex) {
                        final history = controller.data[outerIndex];

                        // filter only events
                        final events = history.items.where((e) => e.status == 5).toList();

                        if (events.isEmpty) {
                          return const SizedBox(); // no event in this history
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const ClampingScrollPhysics(),
                          itemCount: events.length,
                          itemBuilder: (context, index) {
                            final outerItem = events[index];

                            return InkWell(
                              onTap: () {
                                // if (outerItem.innerItems.isNotEmpty) {
                                //   Get.toNamed(Routes.historyRouteRecordScreen,
                                //       arguments: {
                                //         'id': controller.deviceId,
                                //         'name': controller.deviceName,
                                //         'innerItems': outerItem.innerItems,
                                //         'topSpeed': outerItem.topSpeed,
                                //         'fuelConsumption': outerItem.fuelConsumption,
                                //         'startTime': outerItem.show,
                                //         'stopTime': outerItem.left,
                                //         'routeLength': outerItem.distance,
                                //         'duration': outerItem.time,
                                //         'status': outerItem.status,
                                //         'distanceSum': history.deviceData.distanceSum,
                                //         'topSpeedDeviceData': history.deviceData.topSpeed,
                                //         'moveDuration': history.deviceData.moveDuration,
                                //         'stopDuration': history.deviceData.stopDuration,
                                //         'engineHours': history.deviceData.engineHours,
                                //         'engineIdle': history.deviceData.engineIdle,
                                //         'engineWork': history.deviceData.engineWork,
                                //         'fuelConsumptionDeviceData':
                                //             history.deviceData.fuelConsumption,
                                //       });
                                // }
                              },
                              child: Container(
                                margin: EdgeInsets.only(
                                  left: 8,
                                  right: 8,
                                  top: 6,
                                  bottom: index == events.length - 1 ? 12 : 6,
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14.0, vertical: 8.0),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withValues(alpha: 0.15),
                                      blurRadius: 0.5,
                                      spreadRadius: 0.5,
                                    )
                                  ],
                                  border: Border.all(
                                      color: Colors.grey.withValues(alpha: 0.10)),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Top Row: icon + time
                                          Row(
                                            children: [
                                              _getContainer(outerItem.status),
                                              const SizedBox(width: 12),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    outerItem.show,
                                                    style: const TextStyle(fontSize: 14),
                                                  ),
                                                  if (outerItem.time != null) ...[
                                                    const SizedBox(height: 0.5),
                                                    Text(
                                                      "Duration : ${outerItem.time}",
                                                      style:
                                                          const TextStyle(fontSize: 10),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),

                                          // 🔹 Event Message
                                          if (outerItem.message != null &&
                                              outerItem.message!.isNotEmpty) ...[
                                            Row(
                                              children: [
                                                const Icon(Icons.info_outline,
                                                    color: Colors.black54, size: 14),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    outerItem.message!,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),

                                    // Right side button/status
                                    Text(
                                      getButtonName(outerItem.status),
                                      style: const TextStyle(
                                        color: ApplicationColors.lightRed,
                                        fontSize: 10,
                                        fontFamily: "Poppins-Bold",
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  }),
                )
                // Expanded(
                //   child: Obx(() {
                //     if (controller.data.isEmpty) {
                //       return const Center(child: Text("No history found"));
                //     }
                //     return ListView.builder(
                //       itemCount: controller.data.length,
                //       itemBuilder: (context, index) {
                //         final outer = controller.data[index];
                //         return InkWell(
                //           onTap: () {
                //             if (outer.innerItems.isNotEmpty) {
                //               Get.toNamed(Routes.historyRouteRecordScreen,arguments: {
                //                 'id' : controller.deviceId,
                //                 'name' : controller.deviceName,
                //                 'innerItems' : outer.innerItems,
                //                 'topSpeed': outer.topSpeed,
                //                 'fuelConsumption': outer.fuelConsumption,
                //                 'startTime' : outer.show,
                //                 'stopTime' : outer.left,
                //                 'routeLength' : outer.distance,
                //                 'duration' : outer.time,
                //                 'status' : outer.status,
                //                 'distanceSum' : outer.deviceData.distanceSum,
                //                 'topSpeedDeviceData' : outer.deviceData.topSpeed,
                //                 'moveDuration' : outer.deviceData.moveDuration,
                //                 'stopDuration' : outer.deviceData.stopDuration,
                //                 'engineHours' : outer.deviceData.engineHours,
                //                 'engineIdle' : outer.deviceData.engineIdle,
                //                 'engineWork' : outer.deviceData.engineWork,
                //                 'fuelConsumptionDeviceData' : outer.deviceData.fuelConsumption,
                //               });
                //             }
                //           },
                //           child: Container(
                //             margin: EdgeInsets.only(
                //                 left: 8,right: 8, top: 6,bottom: index == controller.data.length - 1 ? 12 : 6),
                //             padding: const EdgeInsets.symmetric(
                //                 horizontal: 14.0, vertical: 8.0),
                //             width: double.infinity,
                //             decoration: BoxDecoration(
                //               boxShadow: [
                //                 BoxShadow(
                //                   color: Colors.grey.withValues(alpha: 0.25),
                //                 )
                //               ],
                //               borderRadius: BorderRadius.circular(5),
                //             ),
                //             child: Row(
                //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //               children: [
                //                 Row(
                //                   children: [
                //                     outer.items.status == 3 || outer.items.status == 4
                //                         ? Padding(
                //                             padding: const EdgeInsets.only(
                //                                 left: 4.0),
                //                             child: Image.asset(
                //                                 getImage(outer.items.status),
                //                                 height: 20,
                //                                 width: 20),
                //                           )
                //                         : getContainer(outer.items.status),
                //                     const SizedBox(width: 12),
                //                     outer.items.time == null
                //                         ? Padding(
                //                             padding: const EdgeInsets.only(
                //                                 top: 4.0, bottom: 4.0),
                //                             child: Text(outer.items.show),
                //                           )
                //                         : Column(
                //                             crossAxisAlignment:
                //                                 CrossAxisAlignment.start,
                //                             children: [
                //                               Text(
                //                                 outer.items.show,
                //                                 style: const TextStyle(
                //                                   fontSize: 14,
                //                                 ),
                //                               ),
                //                               const SizedBox(height: 0.5),
                //                               Text(
                //                                 "Duration : ${outer.items.time == null ? '' : outer.items.time.toString()}",
                //                                 style: const TextStyle(
                //                                   fontSize: 10,
                //                                 ),
                //                               ),
                //                             ],
                //                           ),
                //                   ],
                //                 ),
                //                 Text(getButtonName(outer.items.status),style: const TextStyle(color: ApplicationColors.lightRed,fontSize: 10,fontFamily: "Poppins-Bold"),),
                //               ],
                //             ),
                //           ),
                //         );
                //       },
                //     );
                //   }),
                // ),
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
      }),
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

  Widget _getContainer(int status) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: status == 1
            ? const Color(0xFF4CAF50) // Green for drive
            : status == 2
                ? const Color(0xFFF44336) // Red for stop
                : status == 5
                    ? const Color(0xFF9C27B0) // Purple for event
                    : const Color(0xFF607D8B), // Blue-grey for default
        borderRadius: BorderRadius.circular(50),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      width: 25,
      height: 25,
      child: status == 1
          ? const Icon(
              Icons.directions_car,
              color: Colors.white,
              size: 16,
            )
          : status == 2
              ? const Icon(
                  Icons.stop,
                  color: Colors.white,
                  size: 16,
                )
              : status == 5
                  ? const Icon(
                      Icons.notifications_active,
                      color: Colors.white,
                      size: 16,
                    )
                  : const Icon(
                      Icons.info_outline,
                      color: Colors.white,
                      size: 16,
                    ),
    );
  }

  String getImage(int status) {
    switch (status) {
      case 3:
        return "assets/images/green-flag.png";
      default:
        return "assets/images/red-flag.png";
    }
  }

  String getButtonName(int status) {
    switch (status) {
      case 1:
        return "DRIVE";
      case 2:
        return "STOP";
      case 3:
        return "START";
      case 4:
        return "END";
      case 5:
        return "EVENT";
      default:
        return '';
    }
  }
}
