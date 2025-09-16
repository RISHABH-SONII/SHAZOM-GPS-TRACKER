import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lottie/lottie.dart' as lottie;
import 'package:shazomgps/app/modules/track_vehicle_module/components/playback_page/playback_page_controller.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:isolate';
import 'package:shazomgps/app/modules/track_vehicle_module/components/playback_page/playback_isolate.dart';

class PlaybackPageScreen extends StatefulWidget {
  final int? deviceId;
  final String? vehicleName;
  
  PlaybackPageScreen({super.key, this.deviceId, this.vehicleName});

  @override
  State<PlaybackPageScreen> createState() => _PlaybackPageScreenState();
}

class _PlaybackPageScreenState extends State<PlaybackPageScreen> {
  final controller = Get.put(PlaybackPageController());
  bool _hasShownInitialCalendar = false;

  @override
  void initState() {
    super.initState();
    
    // Set deviceId and vehicleName immediately if provided
    if (widget.deviceId != null) {
      controller.deviceId = widget.deviceId;
      print("PlaybackPageScreen - Device ID set from widget: ${widget.deviceId}");
    }
    if (widget.vehicleName != null) {
      controller.vehicleName.value = widget.vehicleName!;
      print("PlaybackPageScreen - Vehicle name set from widget: ${widget.vehicleName}");
    }
    
    // Show calendar bottom sheet after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasShownInitialCalendar) {
        _hasShownInitialCalendar = true;
        _showCalendarBottomSheet(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(
            Icons.arrow_back_ios,
            size: 24,
          ),
        ),
        title: Obx(
          () => Text(
            controller.vehicleName.value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ),
        bottom: PreferredSize(
            preferredSize: const Size(double.infinity, 50),
            child: _timeSpeedInfoBar()),
      ),
      body: Stack(children: [
        Obx(
          () => Center(
            child: controller.isLoading.value
                ? lottie.Lottie.asset(
                    'assets/images/map_search.json',
                  )
                : _mapWidget(),
          ),
        ),
        _sheet()
      ]),
    );
  }

  Widget _mapWidget() {
    return Obx(
      () => GoogleMap(
        onMapCreated: controller.onMapCreated,
        initialCameraPosition: controller.initialPosition,
        markers: controller.markers.value,
        polylines: controller.polylines.value,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
      ),
    );
  }

  Widget _timeSpeedInfoBar() {
    return Obx(
      () => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          border: Border(
            bottom: BorderSide(color: Colors.grey[300]!, width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Current Time
            Expanded(
              child: Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    "Time: ${controller.currentTime.value}",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Current Speed
            Row(
              children: [
                const Icon(Icons.speed, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  "Speed: ${controller.currentSpeed.value.toStringAsFixed(1)} km/h",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.1,
      maxChildSize: 0.7,
      builder: (context, scrollController) {
        return Container(
            decoration: const BoxDecoration(
              color: Color(0xff28282b),
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Column(
              children: [
                // Fixed bottom row at the top
                _bottomRow(context),
                // Scrollable content below
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      children: [
                        // Replace calendar with dummy list
                        _dummyListWidget(),
                      ],
                    ),
                  ),
                ),
              ],
            ));
      },
    );
  }

  // Add dummy list widget to replace calendar
  Widget _dummyListWidget() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent History',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 200,
            child: ListView.builder(
              itemCount: 5, // Dummy data count
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[600]!, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.history,
                        color: Colors.pink,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trip ${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Duration: ${(index + 1) * 2}h ${(index + 1) * 15}m',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${(index + 1) * 15} km',
                        style: const TextStyle(
                          color: Colors.pink,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Add method to show calendar bottom sheet
  void _showCalendarBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Color(0xff28282b),
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Date',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            // Calendar
            Expanded(
              child: Obx(() => TableCalendar(
                    firstDay: DateTime.utc(2000, 1, 1),
                    lastDay: DateTime.now(),
                    focusedDay: controller.focusedDay.value,
                    selectedDayPredicate: (day) {
                      return isSameDay(controller.selectedDate.value, day);
                    },
                    onDaySelected: (selected, focused) {
                      controller.updateSelectedDate(selected);
                    },
                    calendarStyle: CalendarStyle(
                      defaultTextStyle: const TextStyle(color: Colors.white),
                      weekendTextStyle: const TextStyle(color: Colors.white),
                      outsideTextStyle: const TextStyle(color: Colors.grey),
                      selectedDecoration: const BoxDecoration(
                        color: Colors.pink,
                        shape: BoxShape.circle,
                      ),
                      todayDecoration: const BoxDecoration(
                        color: Colors.transparent,
                      ),
                    ),
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                      titleTextStyle: TextStyle(color: Colors.white, fontSize: 16),
                      leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
                      rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
                    ),
                    daysOfWeekStyle: const DaysOfWeekStyle(
                      weekdayStyle: TextStyle(color: Colors.white),
                      weekendStyle: TextStyle(color: Colors.white),
                    ),
                  )),
            ),
            // OK Button
            Container(
              margin: const EdgeInsets.all(16),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close the bottom sheet
                  // Selection is already updated in the calendar
                  // Then call API
                  controller.getPlayBackHistory(deviceId: controller.deviceId);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'OK',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Column(
        children: [
          // _enhancedInfoSection(),
          // const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Speed control section
              _speedControlSection(),
              // Play button section
              _playControlSection(),
            ],
          ),
          // Date list widget
          _dateListWidget(),
        ],
      ),
    );
  }

  Widget _enhancedInfoSection() {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Time info with bold design
            _boldInfoItem(
              icon: Icons.access_time,
              value: controller.currentTime.value,
              color: Colors.pink,
            ),
            // Divider
            Container(
              height: 30,
              width: 1,
              color: Colors.pink.withOpacity(0.3),
            ),
            // Speed info with bold design
            _boldInfoItem(
              icon: Icons.speed,
              value: "${controller.currentSpeed.value.toStringAsFixed(1)} km/h",
              color: Colors.pink,
            ),
          ],
        ),
      ),
    );
  }

  Widget _boldInfoItem({
    required IconData icon,
    required String value,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: color,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: color.withOpacity(0.5),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _speedControlSection() {
    return Obx(
      () => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Vehicle name with bold design
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.directions_car, color: Colors.pink, size: 20),
              const SizedBox(width: 8),
              Text(
                controller.vehicleName.value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.pink.withOpacity(0.5),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          const SizedBox(width: 16),
          // Divider
          Container(
            height: 30,
            width: 1,
            color: Colors.pink.withOpacity(0.3),
          ),
          const SizedBox(width: 16),
          // Speed control with bold design
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.speed, color: Colors.pink, size: 20),
              const SizedBox(width: 8),
              Text(
                "Speed:",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.pink.withOpacity(0.5),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _speedDropdown(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _playControlSection() {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: controller.isPlaying.value
                ? [Colors.red, Colors.red.shade700]
                : [Colors.pink, Colors.pink.shade600],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: (controller.isPlaying.value ? Colors.red : Colors.pink)
                  .withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IconButton(
          icon: Icon(
            controller.isPlaying.value ? Icons.pause : Icons.play_arrow_rounded,
            color: Colors.white,
            size: 28,
          ),
          onPressed: () {
            if (controller.isPlaying.value) {
              controller.stopPlayback();
            } else {
              controller.startPlayback();
            }
          },
        ),
      ),
    );
  }

  Widget _speedDropdown() {
    return Obx(
      () => DropdownButton<int>(
        dropdownColor: Colors.black87,
        value: controller.playbackSpeed.value,
        underline: const SizedBox(),
        iconEnabledColor: Colors.pink,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        onChanged: (value) {
          if (value != null) {
            controller.playbackSpeed.value = value;
          }
          if (controller.isPlaying.value) {
            controller.stopPlayback();
            controller.startPlayback();
          }
        },
        items: controller.playbackSpeeds.map((speed) {
          return DropdownMenuItem(
            value: speed,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: speed == controller.playbackSpeed.value
                    ? Colors.pink.withOpacity(0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                "${speed}x",
                style: TextStyle(
                  color: speed == controller.playbackSpeed.value
                      ? Colors.pink
                      : Colors.white,
                  fontWeight: speed == controller.playbackSpeed.value
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _dateTimeWidget(BuildContext context, bool isStart) {
    return GestureDetector(
      onTap: () => controller.pickDateTime(context, isStart),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isStart ? controller.startDate.value : controller.endDate.value,
            style: const TextStyle(color: Colors.white, fontSize: 11),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            isStart ? controller.startTime.value : controller.endTime.value,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _circlePlayButton() {
    return Obx(
      () => Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: IconButton(
          icon: Icon(controller.isPlaying.value ? Icons.stop : Icons.play_arrow,
              color: controller.isPlaying.value ? Colors.red : Colors.black),
          onPressed: () {
            if (controller.isPlaying.value) {
              controller.resetPlayback();
            } else {
              controller.getPlayBackHistory(deviceId: controller.deviceId);
            }
          },
        ),
      ),
    );
  }

  Widget _rightPlayButton() {
    return Obx(
      () => IconButton(
        icon: Icon(
            !controller.isPlaying.value
                ? Icons.play_arrow_rounded
                : Icons.pause,
            color: !controller.isPlaying.value ? Colors.white : Colors.white,
            size: 32),
        onPressed: () {
          if (controller.isPlaying.value) {
            controller.stopPlayback();
          } else {
            controller.startPlayback();
          }
        },
      ),
    );
  }

  Widget _dateListWidget() {
    return Obx(
      () => Container(
        margin: const EdgeInsets.only(top: 16),
        height: 50,
        child: controller.dateList.isEmpty
            ? Row(
                children: [
                  // Show message when no dates available
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[600]!, width: 1),
                      ),
                      child: const Text(
                        'Select a date from calendar to view history',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Calendar icon
                  GestureDetector(
                    onTap: () => _showCalendarBottomSheet(context),
                    child: Container(
                      width: 50,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[600]!, width: 1),
                      ),
                      child: const Icon(
                        Icons.calendar_today,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: controller.dateList.length + 1, // +1 for calendar icon
                itemBuilder: (context, index) {
                  if (index == controller.dateList.length) {
                    // Calendar icon at the end - now opens bottom sheet
                    return Container(
                      margin: const EdgeInsets.only(left: 8),
                      child: GestureDetector(
                        onTap: () => _showCalendarBottomSheet(context), // Updated to show bottom sheet
                        child: Container(
                          width: 50,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[600]!, width: 1),
                          ),
                          child: const Icon(
                            Icons.calendar_today,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    );
                  }

                  final date = controller.dateList[index];

                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        // Update selection immediately for instant UI feedback
                        controller.updateSelectedDate(date);
                        // Then call API
                        controller.getPlayBackHistory(deviceId: controller.deviceId);
                      },
                      child: Obx(() {
                        // Check if this date is selected by comparing with selectedDate - now inside Obx
                        final isSelected = controller.selectedDate.value.day == date.day &&
                            controller.selectedDate.value.month == date.month &&
                            controller.selectedDate.value.year == date.year;

                        return Container(
                          width: 60,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.pink : Colors.grey[800],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? Colors.pink : Colors.grey[600]!,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _getDayAbbreviation(date.weekday),
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.grey[400],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.grey[400],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  );
                },
              ),
      ),
    );
  }

  String _getDayAbbreviation(int weekday) {
    switch (weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }
}

