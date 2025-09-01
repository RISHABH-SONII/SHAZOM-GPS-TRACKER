import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/playback_page/playback_page_controller.dart';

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
      ),
      body: Column(children: [
        _timeSpeedInfoBar(),
        Expanded(
          child: Obx(
            () => Center(
              child: controller.isLoading.value
                  ? const CircularProgressIndicator()
                  : _mapWidget(),
            ),
          ),
        ),
      ]),
      bottomNavigationBar: _bottomRow(context),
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

  Widget _bottomRow(BuildContext context) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              color: Colors.black26,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Start datetime (take available space)
            Expanded(child: _dateTimeWidget(context, true)),

            // Separator
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                "To",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),

            Expanded(child: _dateTimeWidget(context, false)),

            const SizedBox(width: 10),

            _circlePlayButton(),

            const SizedBox(width: 10),

            _speedDropdown(),

            const SizedBox(width: 10),

            _rightPlayButton(),
          ],
        ),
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
