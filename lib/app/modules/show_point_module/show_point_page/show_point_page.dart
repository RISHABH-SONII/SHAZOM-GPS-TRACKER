import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

import '../../../theme/app_colors.dart';
import '../show_point_controller/show_point_controller.dart';

class ShowPointPage extends StatelessWidget {
  final ShowPointController controller = Get.put(ShowPointController());

  ShowPointPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f8f8),
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        titleSpacing: 6,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_ios, size: 24, color: Colors.white),
        ),
        title: const Text(
          "Show Point",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      body: Stack(
        children: [
          // Google Map
          Obx(() => gmaps.GoogleMap(
                onMapCreated: controller.onMapCreated,
                initialCameraPosition: gmaps.CameraPosition(
                  target: controller.initialPosition,
                  zoom: 12,
                ),
                onTap: controller.onMapTapped,
                markers: controller.markers.toSet(),
                mapType: gmaps.MapType.normal,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: true,
              )),

          // Top Controls
          Positioned(
            top: 20,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 100),
                controller.isPolygonMode.value
                    ? Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Obx(() => DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: controller.selectedArea.value,
                                  isExpanded: true,
                                  items: ['BBOX 1', 'BBOX 2', 'BBOX 3'].map((String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(value),
                                    );
                                  }).toList(),
                                  onChanged: (String? newValue) {
                                    if (newValue != null) {
                                      controller.selectedArea.value = newValue;
                                    }
                                  },
                                ),
                              )),
                        ),
                      )
                    : const SizedBox.shrink(),
                const SizedBox(width: 100),
              ],
            ),
          ),

          // Zoom Controls
          Positioned(
            right: 16,
            top: MediaQuery.of(context).size.height * 0.4,
            child: Column(
              children: [
                FloatingActionButton(
                  mini: true,
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  onPressed: () {
                    controller.mapController?.animateCamera(
                      gmaps.CameraUpdate.zoomIn(),
                    );
                  },
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  mini: true,
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  onPressed: () {
                    controller.mapController?.animateCamera(
                      gmaps.CameraUpdate.zoomOut(),
                    );
                  },
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              width: double.infinity,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(8)),
                color: Colors.white,
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 10, bottom: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 8,
                    ),
                    Obx(
                      () => Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text(
                          controller.firstPointAddress.value.isEmpty ? "Fetching Address" : controller.firstPointAddress.value,
                          style: const TextStyle(color: ApplicationColors.appColors0, fontSize: 13, fontWeight: FontWeight.w400),
                        ),
                      ),
                    ),
                    Divider(
                      color: ApplicationColors.greyC4C4.withOpacity(0.3),
                      thickness: 1,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: Text(
                                'Latitude',
                                style: TextStyle(color: ApplicationColors.appColors0.withOpacity(0.6), fontSize: 13, fontWeight: FontWeight.w400),
                              ),
                            ),
                            Obx(
                              () => Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: Text(
                                  controller.point.isNotEmpty ? "${controller.point.value[0].latitude}" : "-",
                                  style: const TextStyle(color: ApplicationColors.appColors0, fontSize: 13, fontWeight: FontWeight.w400),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: 5,
                            ),
                            Text(
                              'Longitude',
                              style: TextStyle(color: ApplicationColors.appColors0.withOpacity(0.6), fontSize: 13, fontWeight: FontWeight.w400),
                            ),
                            Obx(
                              () => Text(
                                controller.point.isNotEmpty ? "${controller.point.value[0].longitude}" : "-",
                                style: const TextStyle(color: ApplicationColors.appColors0, fontSize: 13, fontWeight: FontWeight.w400),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          width: 10,
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
