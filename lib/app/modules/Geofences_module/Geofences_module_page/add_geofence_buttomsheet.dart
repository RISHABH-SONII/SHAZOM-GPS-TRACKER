import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart' hide Icon;
import 'package:shazomgps/app/theme/app_colors.dart';

import '../Geofences_module_controller/Geofences_module_controller.dart';

void showGeofenceBottomSheet(BuildContext context) {
  final GeofencesModuleController controller = Get.put(GeofencesModuleController());
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      height: MediaQuery.of(context).size.height,
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Obx(
        () => controller.isLoadingMap.value
            ? Stack(
                children: [
                  // Google Map
                  Obx(() => gmaps.GoogleMap(
                        onMapCreated: controller.onMapCreated,
                        initialCameraPosition: gmaps.CameraPosition(
                          target: controller.initialPosition,
                          zoom: 12,
                        ),
                        onTap: controller.onMapTapped,
                        polygons: controller.polygons.toSet(),
                        markers: controller.markers.toSet(),
                        mapType: gmaps.MapType.normal,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: true,
                        zoomGesturesEnabled: true,
                      )),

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
                            onPressed: () => Get.back(),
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
                                  child: DropdownButtonHideUnderline(
                                      child: DropdownButton<Items>(
                                    value: controller.selectedDevice.value, // make sure this is Items?
                                    isExpanded: true,
                                    items: controller.allDeviceList.map((Items value) {
                                      return DropdownMenuItem<Items>(
                                        value: value,
                                        child: Text("${value.name}"), // <-- use a String property from Items
                                      );
                                    }).toList(),
                                    onChanged: (Items? newValue) {
                                      controller.selectedDevice.value = newValue; // assign directly, it can be null
                                    },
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
                                  onPressed: () => controller.savePolygon(),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ],
                    ),
                  ),

                  controller.isPolygonMode.value
                      ? Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () => controller.clearPolygon(),
                                  child: Container(
                                    height: 42,
                                    width: 150,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      borderRadius: BorderRadius.all(Radius.circular(8)),
                                      color: Colors.teal,
                                    ),
                                    child: const Text(
                                      'Clear Polygon',
                                      style: TextStyle(color: ApplicationColors.white),
                                    ),
                                  ),
                                ),
                                // Expanded(
                                //   child: ElevatedButton(
                                //     onPressed: () => controller.clearPolygon(),
                                //     style: ElevatedButton.styleFrom(
                                //       backgroundColor: Colors.teal,
                                //       foregroundColor: Colors.white,
                                //       padding: const EdgeInsets.symmetric(vertical: 12),
                                //     ),
                                //     child: const Text('Clear Polygon'),
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                  // Bottom Sheet
                  // DraggableScrollableSheet(
                  //   initialChildSize: 0.25,
                  //   minChildSize: 0.15,
                  //   maxChildSize: 0.6,
                  //   builder: (context, scrollController) {
                  //     return Container(
                  //       decoration: const BoxDecoration(
                  //         color: Colors.white,
                  //         borderRadius: BorderRadius.only(
                  //           topLeft: Radius.circular(20),
                  //           topRight: Radius.circular(20),
                  //         ),
                  //         boxShadow: [
                  //           BoxShadow(
                  //             color: Colors.black26,
                  //             blurRadius: 10,
                  //             offset: Offset(0, -2),
                  //           ),
                  //         ],
                  //       ),
                  //       child: ListView(
                  //         controller: scrollController,
                  //         padding: const EdgeInsets.all(16),
                  //         children: [
                  //           // Handle bar
                  //           Center(
                  //             child: Container(
                  //               width: 40,
                  //               height: 4,
                  //               decoration: BoxDecoration(
                  //                 color: Colors.grey[300],
                  //                 borderRadius: BorderRadius.circular(2),
                  //               ),
                  //             ),
                  //           ),
                  //
                  //           const SizedBox(height: 16),
                  //
                  //           // Title
                  //           const Text(
                  //             'Polygon Selection',
                  //             style: TextStyle(
                  //               fontSize: 18,
                  //               fontWeight: FontWeight.bold,
                  //             ),
                  //           ),
                  //
                  //           const SizedBox(height: 16),
                  //
                  //           // Polygon mode toggle
                  //           Obx(() => SwitchListTile(
                  //                 title: const Text('Polygon Selection Mode'),
                  //                 subtitle: Text(
                  //                   controller.isPolygonMode.value ? 'Tap on map to add points' : 'Enable to start selecting area',
                  //                 ),
                  //                 value: controller.isPolygonMode.value,
                  //                 onChanged: (value) => controller.togglePolygonMode(),
                  //                 activeColor: Colors.blue,
                  //               )),
                  //
                  //           const Divider(),
                  //
                  //           // Points info
                  //           Obx(() => ListTile(
                  //                 leading: const Icon(Icons.location_on, color: Colors.green),
                  //                 title: Text('Selected Points: ${controller.polygonPoints.length}'),
                  //                 subtitle: controller.polygonPoints.isNotEmpty ? Text('Area: ${(controller.calculateArea() / 1000000).toStringAsFixed(2)} km²') : const Text('No points selected'),
                  //               )),
                  //
                  //           // Coordinates list
                  //           Obx(() => controller.polygonPoints.isNotEmpty
                  //               ? Column(
                  //                   crossAxisAlignment: CrossAxisAlignment.start,
                  //                   children: [
                  //                     const Text(
                  //                       'Coordinates:',
                  //                       style: TextStyle(fontWeight: FontWeight.bold),
                  //                     ),
                  //                     const SizedBox(height: 8),
                  //                     ...controller.polygonPoints.asMap().entries.map((entry) {
                  //                       int index = entry.key;
                  //                       gmaps.LatLng point = entry.value as gmaps.LatLng;
                  //                       return Container(
                  //                         margin: const EdgeInsets.only(bottom: 4),
                  //                         padding: const EdgeInsets.all(8),
                  //                         decoration: BoxDecoration(
                  //                           color: Colors.grey[100],
                  //                           borderRadius: BorderRadius.circular(4),
                  //                         ),
                  //                         child: Row(
                  //                           children: [
                  //                             Text('${index + 1}. '),
                  //                             Expanded(
                  //                               child: Text(
                  //                                 '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}',
                  //                                 style: const TextStyle(fontFamily: 'monospace'),
                  //                               ),
                  //                             ),
                  //                           ],
                  //                         ),
                  //                       );
                  //                     }).toList(),
                  //                   ],
                  //                 )
                  //               : const SizedBox()),
                  //
                  //           const SizedBox(height: 16),
                  //
                  //           // Action buttons
                  //         ],
                  //       ),
                  //     );
                  //   },
                  // ),
                ],
              )
            : Container(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [CircularProgressIndicator()],
                ),
              ),
      ),
    ),
  );
}
