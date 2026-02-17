import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:retrofit/http.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/history_page/components/record_page/history_route_record_controller.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

class HistoryRouteRecordScreen extends StatelessWidget {
  HistoryRouteRecordScreen({super.key});

  final HistoryRouteRecordController controller =
      Get.put(HistoryRouteRecordController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        leading: InkWell(
          onTap: (){
            Get.back();
          },
          child: const Icon(Icons.arrow_back, size: 24, color: Colors.white),
        ),
        title: Text(
          controller.deviceName ?? '',
          style: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 16, color: Colors.white),
        ),
      ),
      body: Stack(
        children: [
          // Google Map
          Obx(() {
            if (controller.cameraPosition.value == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return GoogleMap(
              buildingsEnabled: true,
              indoorViewEnabled: true,
              trafficEnabled:false,
              compassEnabled: true,
              mapToolbarEnabled: true,
              mapType: controller.mapType.value,
              initialCameraPosition: controller.cameraPosition.value!,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              onMapCreated: controller.onMapCreated,
              markers: controller.markers.toSet(),
              polylines: controller.polylines.toSet(),

            );
          }),

          // Bottom Sheet
          Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: controller.status == 1
                  ? _buildDriveBottomSheet(context)
                  : controller.status == 2
                      ? _buildParkingBottomSheet(context)
                      : controller.status == 3
                          ? _buildStartBottomSheet(context)
                          : controller.status == 4
                              ? _buildEndBottomSheet(context)
                              : _buildEndBottomSheet(context)),
        ],
      ),
    );
  }

  Widget _buildStartBottomSheet(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(
                left: 16, right: 16, top: 12.0, bottom: 4.0),
            child: Obx(
              () => Text(
                controller.startAddress.value,
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const Divider(
            color: ApplicationColors.greyC4C4,
            thickness: 0.25,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildThirdRowItems(
                    label: "Fuel consumption",
                    value: controller.fuelConsumption == null
                        ? '-'
                        : controller.fuelConsumption.toString(),
                  ),
                ),
                Expanded(
                  child: _buildThirdRowItems(
                    label: "Stop duration",
                    value: controller.stopDuration == null
                        ? '-'
                        : controller.stopDuration.toString(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 4,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _buildSecondRowItems(
                    label: "Driver",
                    value: controller.driver == null
                        ? '-'
                        : controller.driver.toString()),
                SizedBox(
                  width: Get.width * 0.08,
                ),
                _buildSecondRowItems(
                    label: "Latitude",
                    value: controller.latitude == null
                        ? '-'
                        : "${controller.latitude.toString()}°"),
                SizedBox(
                  width: Get.width * 0.08,
                ),
                _buildSecondRowItems(
                    label: "Longitude",
                    value: controller.longitude == null
                        ? '-'
                        : "${controller.longitude.toString()}°"),
                SizedBox(
                  width: Get.width * 0.08,
                ),
                _buildSecondRowItems(
                    label: "Altitude",
                    value: controller.altitude == null
                        ? '-'
                        : "${controller.altitude.toString()}.0m"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParkingBottomSheet(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(
                left: 16, right: 16, top: 12.0, bottom: 4.0),
            child: Obx(
              () => Text(
                controller.startAddress.value,
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const Divider(
            color: ApplicationColors.greyC4C4,
            thickness: 0.25,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _buildSecondRowItems(
                    label: "Driver",
                    value: controller.driver == null
                        ? '-'
                        : controller.driver.toString()),
                SizedBox(
                  width: Get.width * 0.08,
                ),
                _buildSecondRowItems(
                    label: "Latitude",
                    value: controller.latitude == null
                        ? '-'
                        : "${controller.latitude.toString()}°"),
                SizedBox(
                  width: Get.width * 0.08,
                ),
                _buildSecondRowItems(
                    label: "Longitude",
                    value: controller.longitude == null
                        ? '-'
                        : "${controller.longitude.toString()}°"),
                SizedBox(
                  width: Get.width * 0.08,
                ),
                _buildSecondRowItems(
                    label: "Altitude",
                    value: controller.altitude == null
                        ? '-'
                        : "${controller.altitude.toString()}.0m"),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildThirdRowItems(
                    label: "Fuel consumption",
                    value: controller.fuelConsumption == null
                        ? '-'
                        : controller.fuelConsumption.toString(),
                  ),
                ),
                const SizedBox(
                  width: 12,
                ),
                Expanded(
                  child: _buildThirdRowItems(
                    label: "Duration",
                    value: controller.duration == null
                        ? '-'
                        : controller.duration.toString(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 4,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                    child: Obx(
                  () => _buildStartSectionItems(
                      startLabel: "Start",
                      startTime: controller.startTime == null
                          ? '-'
                          : controller.startTime.toString(),
                      startLocation: controller.startAddress.value),
                )),
                const SizedBox(
                  width: 12,
                ),
                Expanded(
                  child: Obx(
                    () => _buildEndSectionItems(
                        endLabel: "Stop",
                        endTime: controller.stopTime == null
                            ? '-'
                            : controller.stopTime.toString(),
                        endLocation: controller.endAddress.value),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDriveBottomSheet(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Fuel consumption :",
            style: TextStyle(
                color: Colors.black.withValues(alpha: 0.65),
                fontSize: 12,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(
            height: 2,
          ),
          Text(
            controller.fuelConsumption == null
                ? '-'
                : controller.fuelConsumption.toString(),
            style: const TextStyle(
                color: Colors.black, fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(
            height: 6,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSecondRowItems(
                  label: "Driver",
                  value: controller.driver == null
                      ? '-'
                      : controller.driver.toString()),
              _buildSecondRowItems(
                  label: "Top speed",
                  value: controller.topSpeed == null
                      ? '-'
                      : "${controller.topSpeed.toString()} km"),
              _buildSecondRowItems(
                  label: "Route Length",
                  value: controller.routeLength == null ||
                          controller.routeLength == 0
                      ? '-'
                      : "${controller.routeLength} km"),
              _buildSecondRowItems(
                  label: "Duration",
                  value: controller.duration == null
                      ? '-'
                      : controller.duration.toString()),
            ],
          ),
          const SizedBox(
            height: 12,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                  child: Obx(
                () => _buildStartSectionItems(
                    startLabel: "Start",
                    startTime: controller.startTime == null
                        ? '-'
                        : controller.startTime.toString(),
                    startLocation: controller.startAddress.value),
              )),
              const SizedBox(
                width: 22,
              ),
              Expanded(
                child: Obx(
                  () => _buildEndSectionItems(
                      endLabel: "Stop",
                      endTime: controller.stopTime == null
                          ? '-'
                          : controller.stopTime.toString(),
                      endLocation: controller.endAddress.value),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildEndBottomSheet(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(
                left: 16, right: 16, top: 12.0, bottom: 4.0),
            child: Obx(
              () => Text(
                controller.endAddress.value,
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const Divider(
            color: ApplicationColors.greyC4C4,
            thickness: 0.25,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildSecondRowItems(
                    label: "Fuel consumption",
                    value: controller.fuelConsumption == null
                        ? '-'
                        : controller.fuelConsumption.toString(),
                  ),
                ),
                const SizedBox(
                  width: 14,
                ),
                Expanded(
                  child: _buildSecondRowItems(
                    label: "Stop duration",
                    value: controller.stopDuration == null
                        ? '-'
                        : controller.stopDuration.toString(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 4,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildThirdRowItems(
                      label: "Route Length:",
                      value: controller.distanceSum == null
                          ? '-'
                          : controller.distanceSum.toString()),
                ),
                Expanded(
                  child: _buildThirdRowItems(
                      label: "Move duration:",
                      value: controller.moveDuration == null
                          ? '-'
                          : controller.moveDuration.toString()),
                ),
                Expanded(
                  child: _buildThirdRowItems(
                      label: "Top Speed:",
                      value: controller.topSpeedDeviceData == null
                          ? '-'
                          : controller.topSpeedDeviceData.toString()),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSecondRowItems({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$label:",
          style: TextStyle(
              color: Colors.black.withValues(alpha: 0.65),
              fontSize: 12,
              fontWeight: FontWeight.w500),
        ),
        const SizedBox(
          height: 2,
        ),
        Text(
          value,
          style: const TextStyle(
              color: Colors.black, fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildThirdRowItems({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$label:",
          style: TextStyle(
              color: Colors.black.withValues(alpha: 0.65),
              fontSize: 12,
              fontWeight: FontWeight.w500),
        ),
        const SizedBox(
          height: 2,
        ),
        Text(
          value,
          style: const TextStyle(
              color: Colors.black, fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildStartSectionItems(
      {required String startLabel,
      required String startTime,
      required String startLocation}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // start section
        Text(
          startLabel,
          style: TextStyle(
              color: Colors.black.withValues(alpha: 0.65),
              fontSize: 12,
              fontWeight: FontWeight.w500),
        ),
        const SizedBox(
          height: 6,
        ),
        Text(
          startTime,
          style: const TextStyle(
              color: Colors.black, fontSize: 11, fontWeight: FontWeight.w600),
        ),
        const SizedBox(
          height: 10,
        ),
        Text(
          startLocation,
          overflow: TextOverflow.clip,
          style: const TextStyle(
              color: Colors.black, fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildEndSectionItems(
      {required String endLabel,
      required String endTime,
      required String endLocation}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // end section
        Text(
          endLabel,
          style: TextStyle(
              color: Colors.black.withValues(alpha: 0.65),
              fontSize: 12,
              fontWeight: FontWeight.w500),
        ),
        const SizedBox(
          height: 6,
        ),
        Text(
          endTime,
          style: const TextStyle(
              color: Colors.black, fontSize: 11, fontWeight: FontWeight.w600),
        ),
        const SizedBox(
          height: 10,
        ),
        Text(
          endLocation,
          overflow: TextOverflow.clip,
          style: const TextStyle(
              color: Colors.black, fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  //we can also use this
  // Wrap(
  // spacing: 16,
  // runSpacing: 12,
  // children: [
  // _responsiveItem("Driver", controller.driver ?? "-"),
  // _responsiveItem("Latitude", "${controller.latitude ?? "-"}°"),
  // _responsiveItem("Longitude", "${controller.longitude ?? "-"}°"),
  // _responsiveItem("Altitude", "${controller.altitude ?? "-"}m"),
  // ],
  // )


// Widget _responsiveItem(String label, String value) {
  //   return SizedBox(
  //     width: Get.width / 2.3, // 👈 2 items per row
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(
  //           "$label:",
  //           style: TextStyle(
  //             fontSize: 11,
  //             fontWeight: FontWeight.w500,
  //             color: Colors.black.withOpacity(0.65),
  //           ),
  //         ),
  //         const SizedBox(height: 2),
  //         Text(
  //           value,
  //           maxLines: 2,
  //           overflow: TextOverflow.ellipsis,
  //           style: const TextStyle(
  //             fontSize: 12,
  //             fontWeight: FontWeight.w600,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }


}


