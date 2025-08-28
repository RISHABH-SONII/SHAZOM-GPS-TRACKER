import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:shazomgps/app/theme/app_colors.dart';

import '../POI_module_controller/POI_module_controller.dart';

void showSelectLocationBottomSheet(BuildContext context) {
  final PoiModuleController controller = Get.put(PoiModuleController());
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      height: MediaQuery.of(context).size.height,
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Stack(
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
                zoomControlsEnabled: false,
              )),

          // Top Controls
          Positioned(
            top: 30,
            left: 16,
            right: 16,
            child: Row(
              children: [
                // Close button
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      controller.close();
                    },
                  ),
                ),

                const SizedBox(width: 16),

                // Area selector dropdown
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

                const SizedBox(width: 16),

                controller.isPolygonMode.value
                    ? Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.save),
                          onPressed: () => controller.savepoint(),
                        ),
                      )
                    : const SizedBox.shrink(),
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 50,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    color: Colors.white,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: 5,
                            ),
                            Text(
                              'Latitude',
                              style: TextStyle(color: ApplicationColors.appColors0.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w400),
                            ),
                            Obx(
                              () => Text(
                                controller.point.isNotEmpty ? "${controller.point.value[0].latitude}" : "-",
                                style: const TextStyle(color: ApplicationColors.appColors0, fontSize: 13, fontWeight: FontWeight.w400),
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
                              style: TextStyle(color: ApplicationColors.appColors0.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w400),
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
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    ),
  );
}
