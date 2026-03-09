import 'package:custom_info_window/custom_info_window.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

import '../location_module_controller/location_module_controller.dart';

class LocationModulePage extends StatefulWidget {
  @override
  State<LocationModulePage> createState() => _LocationModulePageState();
}

class _LocationModulePageState extends State<LocationModulePage> {
  final LocationModuleController controller = Get.put(LocationModuleController());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Obx(() => Stack(
              children: [
                controller.vehicles.isNotEmpty
                    ? GoogleMap(
                        padding: const EdgeInsets.only(left: 180.0),
                        myLocationButtonEnabled: true,
                        initialCameraPosition: CameraPosition(
                          target: LatLng(
                            controller.vehicles.first.lat,
                            controller.vehicles.first.lng,
                          ),
                          zoom: 14,
                        ),
                        markers: controller.vehicles.map((v) {
                          return Marker(
                            markerId: MarkerId(v.id),
                            position: LatLng(v.lat, v.lng),
                            onTap: () {
                              controller.customInfoWindowController.addInfoWindow!(
                                _buildCustomInfoCard(v),
                                LatLng(v.lat, v.lng),
                              );
                              controller.focusMarker(controller.vehicles.indexOf(v), 16);
                            },
                            infoWindow: InfoWindow.noText, // hide default info window
                          );
                        }).toSet(),
                        mapType: controller.mapType.value,
                        trafficEnabled: controller.trafficEnabled.value,
                        zoomGesturesEnabled: true,
                        onMapCreated: controller.onMapCreated,
                        onTap: (_) =>
                            controller.customInfoWindowController.hideInfoWindow!(),
                        onCameraMove: (_) =>
                            controller.customInfoWindowController.onCameraMove!(),
                      )
                    : const CupertinoActivityIndicator(
                        color: ApplicationColors.lightRed,
                        radius: 40,
                      ),

                // 👇 This draws the floating widget on map at marker position
                CustomInfoWindow(
                  controller: controller.customInfoWindowController,
                  height: 230,
                  width: 300,
                  offset: 50,
                ),

                // GoogleMap(
                //   initialCameraPosition: const CameraPosition(
                //     target: LatLng(20.5937, 78.9629), // India center
                //     zoom: 4,
                //   ),
                //   markers: controller.vehicles.asMap().entries.map((entry) {
                //     final index = entry.key;
                //     final v = entry.value;
                //     return Marker(
                //       markerId: MarkerId(v.id),
                //       position: LatLng(v.lat, v.lng),
                //       onTap: () => controller.selectMarker(index),
                //       infoWindow: InfoWindow.noText,
                //     );
                //   }).toSet(),
                //   onMapCreated: controller.onMapCreated,
                // ),
                // Left arrow
                // Custom control buttons positioned like in your image
                Positioned(
                  top: 50,
                  left: 10,
                  child: InkWell(
                    onTap: () {
                      controller.toggleMapType();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: ApplicationColors.whiteColor),
                      child: const Icon(
                        Icons.map,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                Positioned(
                    right: 16,
                    top: 50,
                    child: Column(children: [
                      InkWell(
                        onTap: () {},
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: ApplicationColors.whiteColor),
                          child: const Icon(
                            Icons.filter_alt_outlined,
                            size: 30,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: () {},
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: ApplicationColors.whiteColor),
                          child: Image.asset(
                            'assets/images/colorful_icon/camera.png',
                            height: 30,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: controller.toggleTraffic,
                        child: Obx(
                          () => Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: ApplicationColors.whiteColor),
                              child: Image.asset(
                                controller.trafficEnabled.value
                                    ? 'assets/images/colorful_icon/traffic-light (2).png'
                                    : 'assets/images/colorful_icon/traffic-light (1).png',
                                height: 30,
                              )),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Refresh/Reset button
                      InkWell(
                        onTap: controller.toggleTraffic,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: ApplicationColors.whiteColor),
                          child: const Icon(
                            Icons.refresh,
                            size: 30,
                          ),
                        ),
                      ),
                    ])),

                Positioned(
                  right: 12,
                  bottom: 100,
                  child: Container(
                    width: 41,
                    height: 41,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: controller.onLocationPressed,
                      icon: const Icon(
                        Icons.my_location,
                        size: 25,
                      ),
                      color: Colors.black87,
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  top: MediaQuery.of(context).size.height / 2 - 30,
                  child: FloatingActionButton(
                    elevation: 0,
                    shape:
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                    heroTag: "prev",
                    mini: true,
                    backgroundColor: Colors.black26,
                    onPressed: controller.prevMarker,
                    child: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  ),
                ),
                // Right arrow
                Positioned(
                  right: 10,
                  top: MediaQuery.of(context).size.height / 2 - 30,
                  child: FloatingActionButton(
                    elevation: 0,
                    shape:
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                    heroTag: "next",
                    mini: true,
                    backgroundColor: Colors.black26,
                    onPressed: controller.nextMarker,
                    child: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                  ),
                ),

                // Bottom vehicle info
                // Positioned(
                //   bottom: 20,
                //   left: 20,
                //   right: 20,
                //   child: Obx(() {
                //     if (controller.vehicles.isEmpty) return const SizedBox();
                //     final v = controller.vehicles[controller.currentIndex.value];
                //     return Card(
                //       color: Colors.black87,
                //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                //       child: Padding(
                //         padding: const EdgeInsets.all(12.0),
                //         child: Row(
                //           children: [
                //             const Icon(Icons.local_shipping, color: Colors.green),
                //             const SizedBox(width: 10),
                //             Text(
                //               "${v.number} (${v.type})",
                //               style: const TextStyle(color: Colors.white, fontSize: 16),
                //             ),
                //           ],
                //         ),
                //       ),
                //     );
                //   }),
                // )
              ],
            )),
      ),
    );
  }

  Widget _buildCustomInfoCard(VehicleMarker v) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: SingleChildScrollView(
          // 👈 Add scroll
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              markerInfoDetail(type: "Name:", value: v.number),
              markerInfoDetail(type: "Type:", value: v.type),
              markerInfoDetail(type: "Status:", value: v.status ?? "N/A"),
              markerInfoDetail(type: "Date Time:", value: v.dateTime ?? "N/A"),
              markerInfoDetail(type: "Address:", value: v.address ?? "N/A"),
              markerInfoDetail(type: "Engine:", value: v.engine ?? "N/A"),
              markerInfoDetail(type: "External voltage:", value: v.voltage ?? "N/A"),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => Get.back(),
                      child: Container(
                        alignment: Alignment.center,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: ApplicationColors.lightRed,
                        ),
                        child: const Text(
                          "CANCEL",
                          style: TextStyle(
                            color: ApplicationColors.whiteColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: ApplicationColors.lightRed,
                      ),
                      child: const Text(
                        "TRACK",
                        style: TextStyle(
                          color: ApplicationColors.whiteColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget markerInfoDetail({required String type, required String value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              type,
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.start,
            ),
          ],
        ),
        const SizedBox(
          width: 30,
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.start,
            ),
          ],
        ),
      ],
    );
  }
}
