import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/playback_page/playback_page_controller.dart';
import 'package:table_calendar/table_calendar.dart';

class PlaybackPageScreen extends StatelessWidget {
  PlaybackPageScreen({super.key});
  final controller = Get.put(PlaybackPageController());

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
            preferredSize: const Size(double.infinity, 50), child: _timeSpeedInfoBar()),
      ),
      body: Stack(children: [
        Expanded(
          child: Obx(
            () => Center(
              child: controller.isLoading.value
                  ? const CircularProgressIndicator()
                  : _mapWidget(),
            ),
          ),
        ),
        _sheet()
      ]),
      // bottomNavigationBar: _sheet(),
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
      initialChildSize: 0.4,
      minChildSize: 0.1,
      maxChildSize: 0.8,
      builder: (context, scrollController) {
        return Container(
            decoration: const BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                children: [
                  _bottomRow(context),
                  Obx(() => TableCalendar(
                        firstDay: DateTime.utc(2000, 1, 1),
                        lastDay: DateTime.now(), // Prevent future date selection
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
                            color: Colors.pink, // 🔥 pink selection
                            shape: BoxShape.circle,
                          ),
                          todayDecoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.pink,
                            shape: BoxShape.rectangle,
                          ),
                        ),
                        headerStyle: const HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          titleTextStyle: TextStyle(color: Colors.white, fontSize: 16),
                          leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
                          rightChevronIcon:
                              Icon(Icons.chevron_right, color: Colors.white),
                        ),
                        daysOfWeekStyle: const DaysOfWeekStyle(
                          weekdayStyle: TextStyle(color: Colors.white),
                          weekendStyle: TextStyle(color: Colors.white),
                        ),
                      )),
                  Container(
                    margin: const EdgeInsets.all(8),
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (controller.isPlaying.value) {
                          controller.resetPlayback();
                        } else {
                          controller.getPlayBackHistory();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink,
                        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: Obx(
                        () => Text(
                          controller.isPlaying.value ? 'STOP' : 'OK',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ));
      },
    );
  }

  Widget _bottomRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // // Start datetime (take available space)
          // Expanded(child: _dateTimeWidget(context, true)),
          //
          // // Separator
          // const Padding(
          //   padding: EdgeInsets.symmetric(horizontal: 8.0),
          //   child: Text(
          //     "To",
          //     style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          //   ),
          // ),
          //
          // Expanded(child: _dateTimeWidget(context, false)),
          //
          // const SizedBox(width: 10),
          //
          // _circlePlayButton(),
          //
          // const SizedBox(width: 10),
          _speedDropdown(),
          const SizedBox(width: 10),
          _rightPlayButton(),
        ],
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
              controller.getPlayBackHistory();
            }
          },
        ),
      ),
    );
  }

  Widget _speedDropdown() {
    return Obx(
      () => DropdownButton<int>(
        dropdownColor: Colors.black,
        value: controller.playbackSpeed.value,
        underline: const SizedBox(),
        iconEnabledColor: Colors.white,
        style: const TextStyle(color: Colors.white),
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
            child: Text("${speed}x"),
          );
        }).toList(),
      ),
    );
  }

  Widget _rightPlayButton() {
    return Obx(
      () => IconButton(
        icon: Icon(!controller.isPlaying.value ? Icons.play_arrow_rounded : Icons.pause,
            color: !controller.isPlaying.value ? Colors.white : Colors.white, size: 32),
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
}
