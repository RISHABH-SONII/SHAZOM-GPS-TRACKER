import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lottie/lottie.dart' as lottie;
import 'package:shazomgps/app/modules/track_vehicle_module/track_vehicle_controller.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

class TrackPage extends StatelessWidget {
  final TrackController controller = Get.put(TrackController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    // ── Capture initial camera position OUTSIDE the Obx closure so that
    //    GetX does NOT subscribe the Obx to cameraPosition changes.
    //
    //    Background: _animateCamera() updates cameraPosition.value on every
    //    GPS tick (every 2 seconds) to keep the observable "in sync".
    //    But GoogleMap only reads initialCameraPosition ONCE at creation —
    //    all later camera moves happen imperatively via mapController.animateCamera().
    //    Having cameraPosition.value inside the Obx was causing a full map
    //    rebuild every 2 seconds for no reason.
    final initialCamPos = controller.cameraPosition.value;

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // Google Map
            // This Obx now subscribes only to the properties that legitimately
            // need to trigger a map widget update:
            //   • markers        — vehicle position dot, updates every 2 s
            //   • polylines      — route tail
            //   • geofenceCircles — geofence ring
            //   • mapType        — normal / satellite / hybrid / terrain
            //   • trafficEnabled — traffic overlay toggle
            //   • isSheetVisible — bottom-sheet padding (infrequent, user gesture)
            // cameraPosition is intentionally excluded (see note above).
            Obx(() {
              return GoogleMap(
                circles: controller.geofenceCircles.value,
                buildingsEnabled: true,
                indoorViewEnabled: true,
                trafficEnabled: controller.trafficEnabled.value,
                compassEnabled: true,
                mapToolbarEnabled: true,
                mapType: controller.mapType.value,
                initialCameraPosition: initialCamPos, // snapshot, not reactive
                markers: controller.markers.toSet(),
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                zoomGesturesEnabled: true,
                onMapCreated: controller.onMapCreated,
                polylines: controller.polylines,
                onCameraMove: (position) =>
                    controller.zoomLevel.value = position.zoom,
                onCameraMoveStarted: controller.onCameraMoveStartedHandler,
                onTap: (_) {
                  controller.stopFollowing();
                  if (controller.showMapOptions.value) {
                    controller.showMapOptions.value = false;
                  }
                },
                padding: EdgeInsets.only(
                  bottom: controller.isSheetVisible.value
                      ? MediaQuery.of(context).size.height * 0.45
                      : 0,
                ),
              );
            }),

            // Custom App Bar
            _buildAppBar(context),

            // Map control buttons
            _buildMapControls(),

            // Map options tray (two rows, horizontal scroll)
            Obx(() => controller.showMapOptions.value
                ? _buildMapOptionsTray(context)
                : const SizedBox.shrink()),

            // Bottom Sheet
            Obx(() => controller.isSheetVisible.value
                ? _buildBottomSheet(context)
                : _buildExpandButton()),
          ],
        ),
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Positioned(
      top: 40,
      left: 10,
      child: GestureDetector(
        onTap: Get.back,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
      ),
    );
  }

  Widget _buildMapControls() {
    return Stack(children: [
      Positioned(
        top: 60,
        right: 20,
        child: Column(
          children: [
            GestureDetector(
              onTap: controller.switchMapType,
              child: Container(
                width: 45,
                height: 45,
                decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey,
                        offset: Offset(0, 0),
                        spreadRadius: 1,
                        blurRadius: 1,
                      )
                    ]),
                child: Obx(
                  () => Icon(
                      controller.mapType.value == MapType.normal
                          ? Icons.layers_outlined
                          : Icons.map,
                      color: Colors.grey[700],
                      size: 22),
                ),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: controller.toggleTraffic,
              child: Container(
                width: 45,
                height: 45,
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey,
                        offset: Offset(0, 0),
                        spreadRadius: 1,
                        blurRadius: 1,
                      )
                    ]),
                child: Obx(
                  () => Image.asset(
                    controller.trafficEnabled.value
                        ? 'assets/images/colorful_icon/traffic-light (2).png'
                        : 'assets/images/colorful_icon/traffic-light (1).png',
                    height: 22,
                  ),
                ),
              ),
            ),
            //power button removed from here
          ],
        ),
      ),
      Positioned(
          bottom: 300,
          right: 20,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.grey,
                        offset: Offset(0, 0),
                        spreadRadius: 1,
                        blurRadius: 1,
                      )
                    ]),
                child: IconButton(
                  icon: const Icon(Icons.keyboard_arrow_up_sharp,
                      color: Colors.black, size: 28),
                  // Up = previous
                  onPressed: () => controller.changeVehicle(
                      -1), // or controller.goToMyLocation if you add it
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              // Zoom In
              Container(
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.grey,
                        offset: Offset(0, 0),
                        spreadRadius: 1,
                        blurRadius: 1,
                      )
                    ]),
                child: IconButton(
                  icon: const Icon(Icons.keyboard_arrow_down_sharp,
                      color: Colors.black, size: 28),
                  // Down = next
                  onPressed: () => controller.changeVehicle(1),
                ),
              ),
            ],
          )),
      Positioned(
        bottom: 300,
        left: 20,
        child: Column(
          children: [
            // My Location / Focus Vehicle (choose what you want)
            Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.grey,
                      offset: Offset(0, 0),
                      spreadRadius: 1,
                      blurRadius: 1,
                    )
                  ]),
              child: IconButton(
                icon: const Icon(Icons.my_location,
                    color: Colors.black, size: 16),
                onPressed: controller.toggleGeofence,
                // or controller.goToMyLocation if you add it
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            // Zoom In
            Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.grey,
                      offset: Offset(0, 0),
                      spreadRadius: 1,
                      blurRadius: 1,
                    )
                  ]),
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.black, size: 16),
                onPressed: controller.zoomIn,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            // Zoom Out
            Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.grey,
                      offset: Offset(0, 0),
                      spreadRadius: 1,
                      blurRadius: 1,
                    )
                  ]),
              child: IconButton(
                icon: const Icon(Icons.remove, color: Colors.black, size: 16),
                onPressed: controller.zoomOut,
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildMapOptionsTray(BuildContext context) {
    return Positioned(
      top: 100, // under your app bar
      left: 0,
      right: 75,
      child: IgnorePointer(
        ignoring: false,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black26, blurRadius: 12, spreadRadius: 1)
              ],
            ),
            child: SizedBox(
              height: 88, // enough for two rows of cards
              child: GridView.builder(
                scrollDirection: Axis.horizontal, // horizontal scroll
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1, // two rows
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.32, // square-ish
                ),
                itemCount: controller.mapOptionCards.length,
                itemBuilder: (_, i) {
                  final item = controller.mapOptionCards[i];
                  final isType = item['kind'] == 'type';
                  return Obx(
                    () {
                      final bool selected = isType
                          ? controller.mapType.value == item['value']
                          : controller.activeOverlay.value == item['value'];

                      return _mapOptionCard(
                        label: item['label'],
                        thumb: item['thumb'],
                        selected: selected,
                        onTap: () {
                          controller.onMapOptionTap(item);
                          if (isType) controller.showMapOptions.value = false;
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _mapOptionCard({
    required String label,
    required String thumb,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 90,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? Colors.orange : const Color(0xFFE5E5E5),
            width: selected ? 2 : 1,
          ),
          boxShadow: const [
            BoxShadow(
                color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(10), topLeft: Radius.circular(10)),
              child: Image.asset(
                thumb,
                width: 90,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 90,
                  height: 60,
                  color: const Color(0xFFF0F0F0),
                  alignment: Alignment.center,
                  child: const Icon(Icons.map, size: 22),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.orange : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // extra
  Widget _extraRow({
    required String title,
    required String value,
    required Color color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.black.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _sensorRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[700]),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black.withValues(alpha: 0.65),
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.black,
            // color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildExtraDetailsSection() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ===== STATISTICS =====
          const Text(
            "Statistics",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),

          _extraRow(
            title: "Stop Duration",
            value: controller.stopDuration.value,
            color: Colors.red,
          ),
          const Divider(),

          _extraRow(
            title: "Idle Duration",
            value: controller.idleDuration.value,
            color: Colors.orange,
          ),
          const Divider(),

          _extraRow(
            title: "Today Distance",
            value: "${controller.todayDistance.value} km",
            color: Colors.green,
          ),

          const SizedBox(height: 18),

          /// ===== SENSORS =====

          const Text(
            "Sensors",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),

          _sensorRow(
            icon: Icons.key,
            title: "Ignition",
            value: controller.ignitionStatus.value,
          ),

          const Divider(),
          _sensorRow(
            icon: Icons.battery_charging_full,
            title: "Vehicle Battery",
            value: controller.vehicleBattery.value,
          ),
          const Divider(),
          _sensorRow(
            icon: Icons.speed,
            title: "Mileage",
            value: "${controller.mileage.value} km",
          ),
          const Divider(),
          _sensorRow(
            icon: Icons.network_cell,
            title: "GSM",
            value: controller.gsmSignal.value,
          ),

          const Divider(),
          _sensorRow(
            icon: Icons.satellite_alt,
            title: "Satellite",
            value: controller.satelliteCount.value,
          ),
          Divider(),
          _sensorRow(
            icon: Icons.eco,
            title: "ECO Score",
            value: controller.ecoScore.value,
          ),
        ],
      ),
    );
  }

  //expand button on map for bottomsheet expand
  Widget _buildExpandButton() {
    return Positioned(
      bottom: 20,
      left: 0,
      right: 0,
      child: Center(
        child: GestureDetector(
          onTap: () {
            controller.isSheetVisible.value = true;
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 6),
              ],
            ),
            child: const Icon(
              Icons.keyboard_arrow_up,
              size: 28,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSheet(BuildContext context) {
    return DraggableScrollableSheet(
      controller: controller.sheetController,
      initialChildSize: 0.40,
      minChildSize: 0.25,
      maxChildSize: 0.85,
      builder: (context, scrollController) {
        return NotificationListener<DraggableScrollableNotification>(
          onNotification: (notification) {
            //
            if (notification.extent >= 0.50) {
              controller.showExtraDetails.value = true;
            } else {
              controller.showExtraDetails.value = false;
            }

            //  CLOSE when pulled down
            if (notification.extent <= 0.26) {
              controller.sheetController
                  .animateTo(
                0.25,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              )
                  .then((_) {
                controller.isSheetVisible.value = false;
                controller.showExtraDetails.value = false;
              });
            }

            return true;
          },
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 10),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: [
                          _buildVehicleInfoCard(),
                          const SizedBox(height: 20),
                          Obx(() => _buildLocationInfo(
                              controller.currentAddress.value)),
                          const Divider(),
                          Obx(() => _buildTimeDisplay(
                                controller.deviceTime.value,
                                controller.serverTime.value,
                              )),
                          Obx(() {
                            if (!controller.showExtraDetails.value) {
                              return const SizedBox.shrink();
                            }

                            return _buildExtraDetailsSection();
                          }),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ),

                // Speedometer
                Positioned(
                  top: -55,
                  left: MediaQuery.of(context).size.width / 2 - 52,
                  child: Obx(() => _buildSpeedometer(
                      context, controller.currentSpeed.value)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVehicleInfoCard() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(0.5),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.directions_car,
                          color: Colors.red, size: 18),
                    ),
                    const SizedBox(width: 4),
                    Obx(
                      () => Text(
                        controller.vehicleName.value,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Obx(
                  () {
                    final digits =
                        controller.odoMeterValue.value.toString().split('');
                    return _odoMeter(digits);
                  },
                ),
              ],
            ),
            Column(
              children: [
                Row(
                  children: [
                    Image.asset(
                      "assets/images/colorful_icon/spped_meter.png",
                      height: 12,
                      width: 22,
                    ),
                    const SizedBox(width: 4),
                    Obx(
                      () => Text(
                        '${controller.distanceTraveled.toStringAsFixed(2)} km',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 6,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: ApplicationColors.offwhiteColorE5,
                      ),
                      padding: const EdgeInsets.all(4),
                      margin: const EdgeInsets.only(right: 3),
                      child: Image.asset(
                        "assets/images/ice.png",
                        width: 13,
                        color: ApplicationColors.redColor,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: ApplicationColors.offwhiteColorE5,
                      ),
                      padding: const EdgeInsets.all(5),
                      margin: const EdgeInsets.only(right: 3),
                      child: Image.asset(
                        "assets/images/satelite.png",
                        width: 13,
                        color: ApplicationColors.greenColor370,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: ApplicationColors.offwhiteColorE5,
                      ),
                      padding: const EdgeInsets.all(5),
                      margin: const EdgeInsets.only(right: 3),
                      // margin: EdgeInsets.only(right: 7),
                      child: Image.asset(
                        "assets/images/battery.png",
                        width: 13,
                        color: ApplicationColors.redColor67,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: ApplicationColors.offwhiteColorE5,
                      ),
                      padding: const EdgeInsets.all(5),
                      margin: const EdgeInsets.only(right: 3),
                      child: Image.asset(
                        "assets/images/key.png",
                        width: 13,
                        color: ApplicationColors.redColor67,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: ApplicationColors.offwhiteColorE5,
                      ),
                      padding: const EdgeInsets.all(5),
                      margin: const EdgeInsets.only(right: 3),
                      child: Image.asset(
                        "assets/images/battery.png",
                        width: 13,
                        color: ApplicationColors.redColor67,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationInfo(String address) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset("assets/images/current_location.png",
            height: 15, width: 15),
        const SizedBox(
          width: 8,
        ),
        Expanded(
          child: Text(
            address,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                fontWeight: FontWeight.w600),
            maxLines: 3,
            textAlign: TextAlign.start,
          ),
        ),
      ],
    );
  }

  Widget _odoMeter(List<String> digits) {
    return SizedBox(
      height: 20,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: Axis.horizontal,
        itemCount: digits.length,
        itemBuilder: (context, index) {
          return Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  digits[index],
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2), // very soft
            offset: const Offset(0, 2), // downward shadow
            blurRadius: 1, // smooth spread
            spreadRadius: 2, // no extra size
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: controller.actionButtons
              .map((button) => _buildActionButton(
                  button['icon'], button['status'], button['label']))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String status, String label) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Colors.black, size: 20),
            const SizedBox(height: 5),
            Text(
              status,
              style: const TextStyle(fontSize: 12, color: Colors.black),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(fontSize: 8, color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        const SizedBox(
          width: 20,
        ),
      ],
    );
  }

  Widget _buildTimeDisplay(String deviceTime, String serverTime) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2), // very soft
            offset: const Offset(0, 2), // downward shadow
            blurRadius: 1, // smooth spread
            spreadRadius: 2, // no extra size
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  deviceTime,
                  style: const TextStyle(
                      color: Colors.red,
                      fontSize: 15,
                      fontWeight: FontWeight.w600),
                ),
                Text(
                  'Device Time',
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          // const SizedBox(
          //   height: 30,
          //   width: 10,
          //   child: VerticalDivider(),
          // ),
          // Expanded(
          //   child: Column(
          //     children: [
          //       Text(
          //         serverTime,
          //         style: const TextStyle(color: Colors.red, fontSize: 11),
          //       ),
          //       const Text(
          //         'Server Time',
          //         style: TextStyle(color: Colors.black, fontSize: 10),
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicators(BuildContext context) {
    return SizedBox(
      height: 124,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _firstIndicatorCard(),
            const SizedBox(width: 10),
            _secondIndicatorCard(context),
            const SizedBox(width: 10),
            _thirdIndicatorCard(),
          ],
        ),
      ),
    );
  }

  Widget _firstIndicatorCard() {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Container(
        width: 388,
        // fixed width for scrollable effect
        height: 120,
        // fixed height so content is visible
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              offset: const Offset(0, 2),
              blurRadius: 1,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_on, color: ApplicationColors.redColor67),
                const SizedBox(height: 5),
                Text("${controller.distanceTraveled.toStringAsFixed(2)} km",
                    style: const TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        color: Colors.black)),
              ],
            ),
            // const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: controller.statusIndicators
                    .map((status) => Padding(
                          padding: const EdgeInsets.only(bottom: 4.0),
                          child: _buildFirstIndicatorContent(
                              status['label'], status['time'], status['color']),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _secondIndicatorCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Container(
        width: 388,
        height: 120,
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              offset: const Offset(0, 2),
              blurRadius: 1,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: lottie.Lottie.asset(
                'assets/images/126757-car-fuel.json',
                height: 60,
              ),
            ),
            // const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  rowIcon3(
                    image: 'assets/images/fast_mileage.png',
                    context: context,
                    val: "15 km/ltr",
                    name: "Fuel Mileage",
                  ),
                  const SizedBox(height: 10),
                  rowIcon3(
                    val: "0.00 ltr",
                    context: context,
                    name: "Fuel Consumption",
                    image: 'assets/images/gas-pump.png',
                  ),
                  const SizedBox(height: 10),
                  rowIcon3(
                    val: "0.00 INR",
                    context: context,
                    name: "Fuel Cost",
                    image: 'assets/images/currency.png',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thirdIndicatorCard() {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Container(
        width: 388,
        // fixed width for scrollable effect
        height: 120,
        // fixed height so content is visible
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              offset: const Offset(0, 2),
              blurRadius: 1,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xffb3ecff)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      "assets/images/avgspeedicon.png",
                      height: 35,
                      width: 35,
                    ),
                    const SizedBox(
                      width: 6,
                    ),
                    const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Avg Speed"),
                        Text("0.0"),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xffffb3b3)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      "assets/images/maxspeedicon.png",
                      height: 35,
                      width: 35,
                    ),
                    const SizedBox(width: 6),
                    const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Max Speed"),
                        Text("0.0"),
                      ],
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildFirstIndicatorContent(String label, String time, Color color) {
    return Row(
      children: [
        const SizedBox(
          width: 50,
        ),
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            "$label :",
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
        Text(
          time,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      height: 60,
      padding: const EdgeInsets.only(left: 16, right: 16),
      decoration: const BoxDecoration(
        color: Colors.black,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: controller.bottomNavItems
            .map((item) => _buildBottomNavItem(
                item['icon'], item['label'], item['color'], item['isSelected']))
            .toList(),
      ),
    );
  }

  Widget _buildBottomNavItem(
      String image, String label, Color color, bool isSelected) {
    return GestureDetector(
      onTap: () => controller.onBottomNavItemPressed(label),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 6),
          Image.asset(
            image,
            height: 20,
            width: 20,
            color: Colors.white,
          ),
          // Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedometer(BuildContext context, double currentSpeed) {
    return Container(
      width: 105,
      height: 105,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade50,
            Colors.white,
            Colors.blue.shade50,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 15,
            spreadRadius: 2,
          ),
          const BoxShadow(
            color: Colors.white,
            blurRadius: 10,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    shape: BoxShape.circle,
                  ),
                  // height: height *0.22,
                  // width: width *0.22,
                  height: 103,
                  width: 103,
                  child: SfRadialGauge(
                    axes: <RadialAxis>[
                      RadialAxis(
                        minimum: 0,
                        maximum: 200,
                        labelOffset: 12,
                        axisLineStyle: const AxisLineStyle(
                            thicknessUnit: GaugeSizeUnit.factor,
                            thickness: 0.03),
                        majorTickStyle: const MajorTickStyle(
                          length: 3,
                          thickness: 2,
                          color: Colors.black,
                        ),
                        minorTickStyle: const MinorTickStyle(
                          length: 1,
                          thickness: 2,
                          color: Colors.grey,
                        ),
                        axisLabelStyle: const GaugeTextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 8,
                        ),
                        pointers: <GaugePointer>[
                          NeedlePointer(
                              value: currentSpeed,
                              needleLength: 0.55,
                              enableAnimation: true,
                              animationType: AnimationType.ease,
                              needleStartWidth: 1,
                              needleEndWidth: 3,
                              needleColor: ApplicationColors.redColor,
                              knobStyle: const KnobStyle(knobRadius: 0.05))
                        ],
                        ranges: <GaugeRange>[
                          GaugeRange(
                            startValue: 0,
                            endValue: 200,
                            sizeUnit: GaugeSizeUnit.factor,
                            startWidth: 0.03,
                            endWidth: 0.03,
                            gradient: const SweepGradient(
                              colors: <Color>[
                                ApplicationColors.greenColor,
                                ApplicationColors.yellowColorD21,
                                ApplicationColors.redColor
                              ],
                              stops: <double>[0.0, 0.5, 1],
                            ),
                          ),
                        ],
                        annotations: <GaugeAnnotation>[
                          GaugeAnnotation(
                              widget: Container(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text(
                                      currentSpeed.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const Text(
                                      'kmph',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                ),
                              ),
                              angle: 90,
                              positionFactor: 0.75),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Center dot
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionContainer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            offset: const Offset(0, 2),
            blurRadius: 1,
            spreadRadius: 2,
          ),
        ],
      ),
      child: SizedBox(
        height: 200, // enough to fit 2 rows
        child: GridView.builder(
          scrollDirection: Axis.horizontal, // ✅ scroll sideways
          itemCount: controller.optionContainer.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // ✅ two rows
            mainAxisSpacing: 0.5,
            crossAxisSpacing: 0.5,
            childAspectRatio: 1.25, // square-ish items
          ),
          itemBuilder: (context, index) {
            final Map<String, dynamic> item = controller.optionContainer[index];
            return _buildOption(item["label"], item['image']);
          },
        ),
      ),
    );
  }

  Widget _buildOption(String label, String image) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 55,
          width: 55,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset(image, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 1.5),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  rowIcon3({
    String? name,
    String? val,
    String? image,
    BuildContext? context,
    Function()? onTap,
  }) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Image.asset(
                image ?? "",
                height: 22,
              ),
              const SizedBox(width: 6),
              SizedBox(
                // width: MediaQuery.of(context!).size.width * 0.34,
                child: Text(
                  '$name :',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins-Regular',
                    color: Colors.black,
                    fontSize: 13,
                  ),
                ),
              )
            ],
          ),
        ),
        Text(
          ' $val',
          style: const TextStyle(
            fontFamily: 'Poppins-Regular',
            color: Colors.black,
            fontSize: 13,
          ),
        )
      ],
    );
  }
}

// Widget _buildBottomSheet(BuildContext context) {
//   return DraggableScrollableSheet(
//     initialChildSize: 0.4,
//     minChildSize: 0.32,
//     maxChildSize: 0.7,
//     builder: (context, scrollController) {
//       return Container(
//         decoration: const BoxDecoration(
//           color: Colors.transparent,
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(20),
//             topRight: Radius.circular(20),
//           ),
//         ),
//         child: SingleChildScrollView(
//           controller: scrollController,
//           child: Padding(
//             padding: const EdgeInsets.only(top: 80),
//             child: Container(
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.only(
//                   topLeft: Radius.circular(20),
//                   topRight: Radius.circular(20),
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black12,
//                     blurRadius: 10,
//                     spreadRadius: 2,
//                   ),
//                 ],
//               ),
//               child: Stack(
//                 clipBehavior: Clip.none,
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 10),
//                     child: Column(
//                       children: [
//                         // Space for speedometer (half overlapping)
//                         const SizedBox(height: 10),
//                         // Vehicle info card
//                         _buildVehicleInfoCard(),
//                         const SizedBox(height: 20),
//                         // Location info
//                         Obx(
//                           () => _buildLocationInfo(
//                               controller.currentAddress.value),
//                         ),
//                         const SizedBox(height: 4.5),
//                         const Divider(),
//                         const SizedBox(height: 8),
//                         // Action buttons
//                         // _buildActionButtons(),
//                         // const SizedBox(height: 6),
//                         // const Divider(),
//                         // const SizedBox(height: 10),
//                         // Time display
//                         Obx(
//                           () => _buildTimeDisplay(controller.deviceTime.value,
//                               controller.serverTime.value),
//                         ),
//                         const SizedBox(height: 6),
//                         // const Divider(),
//                         // const SizedBox(height: 10),
//                         // _buildStatusIndicators(context),
//                         // const SizedBox(height: 6),
//                         // const Divider(),
//                         // const SizedBox(height: 10),
//                         // _buildOptionContainer(),
//                         // const SizedBox(height: 30),
//                       ],
//                     ),
//                   ),
//                   Positioned(
//                     top: -58,
//                     // Position it at the top of bottom sheet minus half height
//                     left: MediaQuery.of(context).size.width / 2 - 50,
//                     // Center horizontally
//                     child: Obx(() => _buildSpeedometer(
//                         context, controller.currentSpeed.value)),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       );
//     },
//   );
// }
