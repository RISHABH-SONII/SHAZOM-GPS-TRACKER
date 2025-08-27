// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:shazomgps/app/modules/track_vehicle_module/track_vehicle_controller.dart';
// import 'package:shazomgps/app/theme/app_colors.dart';
//
// class TrackPage extends StatelessWidget {
//   TrackPage({super.key});
//
//   final TrackController controller = Get.put(TrackController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           /// Google Map
//           Obx(() => GoogleMap(
//                 mapType: controller.mapType.value,
//                 initialCameraPosition: controller.cameraPosition.value,
//                 markers: controller.markers.toSet(),
//                 polylines: controller.polylines,
//                 zoomControlsEnabled: false,
//               )),
//
//           /// Back Button
//           Positioned(
//             top: 40,
//             left: 10,
//             child: _circleButton(
//               icon: Icons.arrow_back,
//               onTap: () => Get.back(),
//             ),
//           ),
//
//           /// Right action buttons
//           Positioned(
//             right: 10,
//             top: 80,
//             child: Column(
//               children: [
//                 Obx(() => _iconButton(
//                       controller.mapType.value == MapType.normal
//                           ? Icons.satellite_alt
//                           : Icons.map,
//                       () => controller.toggleMapType(),
//                     )),
//                 _iconButton(Icons.lock_open, () {}),
//                 _iconButton(Icons.lock, () {}),
//                 Obx(() => _iconButton(
//                       Icons.power_settings_new,
//                       () {},
//                       color: controller.engineStatus.value
//                           ? Colors.green
//                           : Colors.grey,
//                     )),
//                 _iconButton(Icons.history, () {}),
//                 _iconButton(Icons.add, controller.zoomIn),
//                 _iconButton(Icons.remove, controller.zoomOut),
//               ],
//             ),
//           ),
//
//           /// Draggable Bottom Sheet
//           DraggableScrollableSheet(
//             initialChildSize: 0.35,
//             minChildSize: 0.25,
//             maxChildSize: 0.85,
//             builder: (context, scrollController) {
//               return Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: const BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//                 ),
//                 child: SingleChildScrollView(
//                   controller: scrollController,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       /// Vehicle number + Status
//                       Row(
//                          mainAxisAlignment: MainAxisAlignment.start,
//                         children: [
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text(
//                                 "TN38CR8662",
//                                 style: TextStyle(
//                                     fontSize: 14, fontWeight: FontWeight.bold),
//                               ),
//                               const SizedBox(height: 2.5),
//                               Wrap(
//                                 spacing: 2,
//                                 children: List.generate(
//                                   6,
//                                   (index) => Container(
//                                     padding: const EdgeInsets.symmetric(
//                                         horizontal: 6, vertical: 2),
//                                     decoration: BoxDecoration(
//                                       color: ApplicationColors.greyC4C4,
//                                       borderRadius: BorderRadius.circular(2.5),
//                                     ),
//                                     child: Text(
//                                       index.toString(),
//                                       style: const TextStyle(
//                                           fontSize: 10,
//                                           fontWeight: FontWeight.bold),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(width: 50,),
//                           Center(
//                             child: Column(
//                               children: [
//                                 const Icon(Icons.speed,
//                                     size: 40, color: Colors.red),
//                                 const SizedBox(height: 4),
//                                 const Text(
//                                   "27 kmph",
//                                   style: TextStyle(
//                                       fontSize: 18, fontWeight: FontWeight.bold),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           SizedBox(width: 90,),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 8, vertical: 4),
//                             decoration: BoxDecoration(
//                               color: Colors.green.withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: const Text(
//                               "Online",
//                               style: TextStyle(color: Colors.green),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//
//                       /// Speedometer style row
//
//                       const SizedBox(height: 12),
//
//                       /// Info Row
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceAround,
//                         children: [
//                           _infoItem("0.00", "Distance", "km", Icons.route),
//                           _infoItem(
//                               "33%", "Dev Battery", "", Icons.battery_3_bar),
//                           _infoItem("12", "Satellite", "", Icons.satellite_alt),
//                         ],
//                       ),
//
//                       const SizedBox(height: 8),
//                       const Divider(),
//                       const SizedBox(height: 8),
//
//                       /// Address
//                       const Text(
//                         "National Highway 948, Erode, Tamil Nadu",
//                         style: TextStyle(fontSize: 12),
//                       ),
//
//                       const SizedBox(height: 12),
//
//                       /// Times
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: const [
//                           Text("Device Time: Jul 08, 2025 04:32:17 PM",
//                               style:
//                                   TextStyle(fontSize: 12, color: Colors.grey)),
//                           Text("Server Time: Jul 08, 2025 04:32:17 PM",
//                               style:
//                                   TextStyle(fontSize: 12, color: Colors.grey)),
//                         ],
//                       ),
//
//                       const SizedBox(height: 12),
//
//                       /// Status Timers
//                       Container(
//                         padding: const EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.grey.shade300),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Column(
//                           children: const [
//                             _statusRow(Icons.play_arrow, "Running", "00:00:00"),
//                             _statusRow(Icons.stop, "Stop", "00:00:00"),
//                             _statusRow(Icons.pause, "Idle", "00:00:00"),
//                             _statusRow(Icons.block, "Inactive", "00:00:00"),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: 0,
//         items: const [
//           BottomNavigationBarItem(
//               icon: Icon(Icons.location_on), label: "Track"),
//           BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
//           BottomNavigationBarItem(
//               icon: Icon(Icons.notifications), label: "Alerts"),
//           BottomNavigationBarItem(
//               icon: Icon(Icons.show_chart), label: "Statistics"),
//         ],
//       ),
//     );
//   }
//
//   Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(8),
//         decoration:
//             const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
//         child: Icon(icon, color: Colors.black),
//       ),
//     );
//   }
//
//   Widget _iconButton(IconData icon, VoidCallback onTap,
//       {Color color = Colors.black}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6.0),
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(5),
//           ),
//           child: Icon(icon, color: color),
//         ),
//       ),
//     );
//   }
//
//   Widget _infoItem(String value, String label, String unit, IconData icon) {
//     return Column(
//       children: [
//         Row(
//           children: [
//             Icon(icon, size: 16, color: Colors.grey),
//             const SizedBox(width: 4),
//             Text(
//               "$value $unit",
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//         const SizedBox(height: 2),
//         Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
//       ],
//     );
//   }
// }
//
// class _statusRow extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final String time;
//
//   const _statusRow(this.icon, this.label, this.time);
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Icon(icon, size: 18, color: Colors.grey),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(label,
//                 style: const TextStyle(fontSize: 14, color: Colors.black)),
//           ),
//           Text(time, style: const TextStyle(fontSize: 14, color: Colors.black)),
//         ],
//       ),
//     );
//   }
// }
//
// // import 'package:flutter/cupertino.dart';
// // import 'package:flutter/material.dart';
// // import 'package:get/get.dart';
// // import 'package:google_maps_flutter/google_maps_flutter.dart';
// // import 'package:shazomgps/app/modules/track_vehicle_module/track_vehicle_controller.dart';
// //
// // class TrackPage extends StatelessWidget {
// //   TrackPage({super.key});
// //   final TrackController controller = Get.put(TrackController());
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: Stack(
// //         children: [
// //           // Google Map
// //           Obx(() {
// //             if (controller.isLoading.value) {
// //               return const Center(child: CircularProgressIndicator());
// //             }
// //             return GoogleMap(
// //               mapType: controller.mapType.value,
// //               initialCameraPosition: controller.cameraPosition.value,
// //               markers: controller.markers.toSet(),
// //               myLocationEnabled: true,
// //               myLocationButtonEnabled: false,
// //               zoomControlsEnabled: false,
// //               onMapCreated: controller.onMapCreated,
// //               polylines: controller.polylines,
// //               onCameraMove: (position) =>
// //               controller.zoomLevel.value = position.zoom,
// //             );
// //           }),
// //
// //           // App Bar with Back Button
// //           Positioned(
// //             top: 40,
// //             left: 10,
// //             child: GestureDetector(
// //               onTap: () => Get.back(),
// //               child: Container(
// //                 padding: const EdgeInsets.all(8),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   borderRadius: BorderRadius.circular(20),
// //                 ),
// //                 child: const Icon(Icons.arrow_back, color: Colors.black),
// //               ),
// //             ),
// //           ),
// //
// //           // Right-side stacked buttons
// //           Positioned(
// //             right: 10,
// //             top: 80,
// //             child: Column(
// //               children: [
// //                 Obx(() => _iconButton(
// //                   controller.mapType.value == MapType.normal
// //                       ? Icons.satellite_alt
// //                       : Icons.map,
// //                   controller.mapType.value == MapType.normal
// //                       ? "Satellite"
// //                       : "Map",
// //                   onTap: () => controller.toggleMapType(),
// //                 )),
// //                 _iconButton(Icons.lock_open, "Unlock", onTap: () {}),
// //                 _iconButton(Icons.lock, "Lock", onTap: () {}),
// //                 Obx(() => _iconButton(
// //                   Icons.power_settings_new,
// //                   "Engine",
// //                   onTap: () {},
// //                   color: controller.engineStatus.value
// //                       ? Colors.green
// //                       : Colors.grey,
// //                 )),
// //                 _iconButton(Icons.history, "History", onTap: () {}),
// //                 _iconButton(Icons.add, "zoomIn", onTap: () {
// //                   controller.zoomIn();
// //                 }),
// //                 _iconButton(Icons.remove, "zoomOut", onTap: () {
// //                   controller.zoomOut();
// //                 }),
// //               ],
// //             ),
// //           ),
// //
// //           Positioned(
// //             bottom: 20,
// //             left: 20,
// //             right: 20,
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Obx(() => IconButton(
// //                   icon: Icon(controller.isPlaying.value ? Icons.pause : Icons.play_arrow),
// //                   color: Colors.black,
// //                   iconSize: 40,
// //                   onPressed: () {
// //                     controller.isPlaying.value
// //                         ? controller.stopPlayback()
// //                         : controller.startPlayback();
// //                   },
// //                 )),
// //                 const SizedBox(width: 20),
// //                 IconButton(
// //                   icon: const Icon(Icons.replay),
// //                   color: Colors.white,
// //                   iconSize: 40,
// //                   onPressed: () {
// //                     controller.resetPlayback();
// //                   },
// //                 ),
// //               ],
// //             ),
// //           ),
// //
// //           // My Location button
// //           Positioned(
// //             right: 10,
// //             bottom: 140,
// //             child: FloatingActionButton.small(
// //               heroTag: 'myLocation',
// //               onPressed: () {
// //                 controller.getCurrentLocation(controller.vehicle);
// //               },
// //               child: const Icon(Icons.gps_fixed),
// //             ),
// //           ),
// //
// //           // Bottom sheet handle indicator
// //           // Positioned(
// //           //   bottom: 60,
// //           //   left: 0,
// //           //   right: 0,
// //           //   child: Center(
// //           //     child: Container(
// //           //       height: 5,
// //           //       width: 40,
// //           //       margin: const EdgeInsets.only(bottom: 8),
// //           //       decoration: BoxDecoration(
// //           //         color: Colors.grey[300],
// //           //         borderRadius: BorderRadius.circular(5),
// //           //       ),
// //           //     ),
// //           //   ),
// //           // ),
// //           // _buildBottomSheet(),
// //         ],
// //       ),
// //       bottomNavigationBar: Container(
// //         height: 60,
// //         color: Colors.white,
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.spaceAround,
// //           children: [
// //             _bottomNavButton(Icons.location_on, 'Track', isActive: true),
// //             _bottomNavButton(Icons.history, 'History'),
// //             _bottomNavButton(Icons.notifications, 'Alerts'),
// //             _bottomNavButton(Icons.show_chart, 'Statistics'),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildBottomSheet() {
// //     return DraggableScrollableSheet(
// //       initialChildSize: 0.15, // Initial 15% of screen height
// //       minChildSize: 0.15, // Minimum 15% of screen height
// //       maxChildSize: 0.5,// Maximum 50% of screen height
// //       snap: true,
// //       // snapSizes: const [0.15, 0.5],
// //       builder: (BuildContext context, ScrollController scrollController) {
// //         return Container(
// //           decoration: BoxDecoration(
// //             color: Colors.white,
// //             borderRadius: const BorderRadius.only(
// //               topLeft: Radius.circular(16),
// //               topRight: Radius.circular(16),
// //             ),
// //             boxShadow: [
// //               BoxShadow(
// //                 color: Colors.black.withOpacity(0.1),
// //                 blurRadius: 10,
// //                 spreadRadius: 2,
// //               ),
// //             ],
// //           ),
// //           child: SingleChildScrollView(
// //             controller: scrollController,
// //             child: Obx(() => _buildSheetContent()),
// //           ),
// //         );
// //       },
// //     );
// //   }
// //
// //   Widget _buildSheetContent() {
// //     return Column(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         // Drag handle
// //         Container(
// //           height: 5,
// //           width: 40,
// //           margin: const EdgeInsets.symmetric(vertical: 8),
// //           decoration: BoxDecoration(
// //             color: Colors.grey[300],
// //             borderRadius: BorderRadius.circular(5),
// //           ),
// //         ),
// //
// //         // Vehicle info content
// //         Padding(
// //           padding: const EdgeInsets.symmetric(horizontal: 16),
// //           child: Column(
// //             children: [
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   Text(
// //                     controller.vehicle.name ?? "Unknown Vehicle",
// //                     style: const TextStyle(
// //                       fontSize: 18,
// //                       fontWeight: FontWeight.bold,
// //                     ),
// //                   ),
// //                   Container(
// //                     padding:
// //                     const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
// //                     decoration: BoxDecoration(
// //                       color: controller.vehicleStatus.value == "Online"
// //                           ? Colors.green.withOpacity(0.2)
// //                           : Colors.grey.withOpacity(0.2),
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                     child: Text(
// //                       controller.vehicleStatus.value,
// //                       style: TextStyle(
// //                         color: controller.vehicleStatus.value == "Online"
// //                             ? Colors.green
// //                             : Colors.grey,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 12),
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   _infoItem(
// //                     controller.vehicleSpeed.value.toStringAsFixed(0),
// //                     "Speed",
// //                     "kmph",
// //                     icon: Icons.speed,
// //                   ),
// //                   _infoItem(
// //                     (controller.vehicle.totalDistance! / 1000)
// //                         .toStringAsFixed(1),
// //                     "Distance",
// //                     "km",
// //                     icon: Icons.linear_scale,
// //                   ),
// //                   _infoItem(
// //                     controller.vehicle.altitude?.toStringAsFixed(0) ?? "0",
// //                     "Altitude",
// //                     "m",
// //                     icon: Icons.terrain,
// //                   ),
// //                 ],
// //               ),
// //               const Divider(thickness: 0.25),
// //               const SizedBox(height: 8),
// //               Padding(
// //                 padding: const EdgeInsets.symmetric(horizontal: 8.0),
// //                 child: Text(
// //                   controller.vehicleAddress.value,
// //                   style: const TextStyle(fontSize: 12, color: Colors.black),
// //                   textAlign: TextAlign.center,
// //                   maxLines: 2,
// //                   overflow: TextOverflow.ellipsis,
// //                 ),
// //               ),
// //
// //               // Additional information that appears when expanded
// //               const SizedBox(height: 16),
// //               _buildAdditionalInfo(),
// //               const SizedBox(height: 16),
// //             ],
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _buildAdditionalInfo() {
// //     final batteryValue = (controller.vehicle?.sensors
// //         ?.where((sensor) => sensor.type == "battery")
// //         .toList()
// //         .isNotEmpty ?? false)
// //         ? controller.vehicle!.sensors
// //         ?.firstWhere((sensor) => sensor.type == "battery")
// //         .value
// //         .toString()
// //         : "-";
// //
// //     final signalValue = (controller.vehicle?.sensors
// //         ?.where((sensor) => sensor.type == "gsm")
// //         .toList()
// //         .isNotEmpty ?? false)
// //         ? controller.vehicle!.sensors
// //         ?.firstWhere((sensor) => sensor.type == "gsm")
// //         .value
// //         .toString()
// //         : "-";
// //
// //     final odometerValue = (controller.vehicle?.sensors
// //         ?.where((sensor) => sensor.type == "odometer")
// //         .toList()
// //         .isNotEmpty ?? false)
// //         ? controller.vehicle!.sensors
// //         ?.firstWhere((sensor) => sensor.type == "odometer")
// //         .value
// //         .toString()
// //         : "-";
// //
// //
// //     return Column(
// //       children: [
// //         const Text(
// //           "Additional Information",
// //           style: TextStyle(
// //             fontSize: 16,
// //             fontWeight: FontWeight.bold,
// //           ),
// //         ),
// //         const SizedBox(height: 12),
// //         Row(
// //           mainAxisAlignment: MainAxisAlignment.spaceAround,
// //           children: [
// //             _additionalInfoItem(Icons.battery_full, "Battery", batteryValue!),
// //             _additionalInfoItem(Icons.signal_cellular_alt, "Signal", signalValue!),
// //           ],
// //         ),
// //         const SizedBox(height: 16),
// //         Row(
// //           mainAxisAlignment: MainAxisAlignment.spaceAround,
// //           children: [
// //             _additionalInfoItem(Icons.directions_car, "Odometer", odometerValue!),
// //             _additionalInfoItem(Icons.speed, "Max Speed", controller.vehicle.deviceData?.maxSpeed ?? "-"),
// //             _additionalInfoItem(Icons.timer, "Moving Time", "45 min"),
// //           ],
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _additionalInfoItem(IconData icon, String label, String value) {
// //     return Column(
// //       children: [
// //         Icon(icon, size: 24, color: Colors.blue),
// //         const SizedBox(height: 4),
// //         Text(
// //           label,
// //           style: const TextStyle(fontSize: 12, color: Colors.grey),
// //         ),
// //         Text(
// //           value,
// //           style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _iconButton(
// //       IconData icon,
// //       String tooltip, {
// //         required VoidCallback onTap,
// //         Color color = Colors.black,
// //       }) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 6.0),
// //       child: Tooltip(
// //         message: tooltip,
// //         child: GestureDetector(
// //             onTap: onTap,
// //             child: Container(
// //               padding: const EdgeInsets.all(8),
// //               decoration: BoxDecoration(
// //                 color: Colors.white,
// //                 borderRadius: BorderRadius.circular(5),
// //               ),
// //               child: Icon(icon, color: color),
// //             )
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _infoItem(String value, String label, String unit, {IconData? icon}) {
// //     return Column(
// //       children: [
// //         Row(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             if (icon != null) ...[
// //               Icon(icon, size: 16, color: Colors.grey),
// //               const SizedBox(width: 4),
// //             ],
// //             Text(
// //               "$value ${unit.isNotEmpty ? unit : ''}",
// //               style: const TextStyle(
// //                 fontSize: 16,
// //                 fontWeight: FontWeight.bold,
// //               ),
// //             ),
// //           ],
// //         ),
// //         const SizedBox(height: 2),
// //         Text(
// //           label,
// //           style: const TextStyle(
// //             fontSize: 12,
// //             color: Colors.grey,
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _bottomNavButton(IconData icon, String label,
// //       {bool isActive = false}) {
// //     return Column(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         Icon(
// //           icon,
// //           color: isActive ? Colors.blue : Colors.black,
// //         ),
// //         const SizedBox(height: 4),
// //         Text(
// //           label,
// //           style: TextStyle(
// //             fontSize: 12,
// //             color: isActive ? Colors.blue : Colors.black,
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }
// //

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
//
// class TrackPage extends StatefulWidget {
//   @override
//   _TrackPageScreenState createState() => _TrackPageScreenState();
// }
//
// class _TrackPageScreenState extends State<TrackPage> {
//   GoogleMapController? mapController;
//
//   static const CameraPosition _initialPosition = CameraPosition(
//     target: LatLng(11.1085, 77.3411), // Coimbatore coordinates
//     zoom: 14.0,
//   );
//
//   Set<Marker> _markers = {
//     Marker(
//       markerId: MarkerId('vehicle'),
//       position: LatLng(11.1085, 77.3411),
//       infoWindow: InfoWindow(title: 'TN38CB8862'),
//       icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
//     ),
//   };
//
//   Set<Polyline> _polylines = {
//     Polyline(
//       polylineId: PolylineId('route'),
//       points: [
//         LatLng(11.1085, 77.3411),
//         LatLng(11.1095, 77.3421),
//         LatLng(11.1105, 77.3431),
//       ],
//       color: Colors.blue,
//       width: 4,
//     ),
//   };
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Stack(
//         children: [
//           // Google Map
//           GoogleMap(
//             onMapCreated: (GoogleMapController controller) {
//               mapController = controller;
//             },
//             initialCameraPosition: _initialPosition,
//             markers: _markers,
//             polylines: _polylines,
//             myLocationEnabled: true,
//             myLocationButtonEnabled: false,
//             zoomControlsEnabled: false,
//             mapToolbarEnabled: false,
//           ),
//
//           // Custom App Bar
//           Positioned(
//             top: 40,
//             left: 10,
//             child: GestureDetector(
//               onTap: () => Get.back(),
//               child: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: const Icon(Icons.arrow_back, color: Colors.black),
//               ),
//             ),
//           ),
//
//
//           // Map control buttons
//           Positioned(
//             bottom: 320,
//             right: 20,
//             child: Column(
//               children: [
//                 Container(
//                   width: 45,
//                   height: 45,
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     shape: BoxShape.circle,
//                     boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
//                   ),
//                   child: Icon(Icons.my_location, color: Colors.blue, size: 22),
//                 ),
//                 SizedBox(height: 12),
//                 Container(
//                   width: 45,
//                   height: 45,
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     shape: BoxShape.circle,
//                     boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
//                   ),
//                   child: Icon(Icons.layers_outlined, color: Colors.grey[700], size: 22),
//                 ),
//               ],
//             ),
//           ),
//
//           // Bottom Sheet
//           DraggableScrollableSheet(
//             initialChildSize: 0.15,
//             minChildSize: 0.15,
//             maxChildSize: 0.5,
//             builder: (context, scrollController) {
//               return Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.only(
//                     topLeft: Radius.circular(20),
//                     topRight: Radius.circular(20),
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black12,
//                       blurRadius: 10,
//                       spreadRadius: 2,
//                     ),
//                   ],
//                 ),
//                 child: SingleChildScrollView(
//                   controller: scrollController,
//                   child: Column(
//                     children: [
//                       // Drag handle
//                       Container(
//                         margin: EdgeInsets.only(top: 12),
//                         width: 40,
//                         height: 4,
//                         decoration: BoxDecoration(
//                           color: Colors.grey[300],
//                           borderRadius: BorderRadius.circular(2),
//                         ),
//                       ),
//
//                       SizedBox(height: 20),
//
//                       // Vehicle info card
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 16),
//                         child: Container(
//                           padding: EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             border: Border.all(color: Colors.grey[300]!),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Row(
//                             children: [
//                               Container(
//                                 padding: EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: Colors.red[50],
//                                   borderRadius: BorderRadius.circular(6),
//                                 ),
//                                 child: Icon(Icons.directions_car, color: Colors.red, size: 24),
//                               ),
//                               SizedBox(width: 12),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'TN38CB8862',
//                                       style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//                                     ),
//                                     SizedBox(height: 2),
//                                     Row(
//                                       children: [
//                                         Icon(Icons.star, color: Colors.amber, size: 14),
//                                         SizedBox(width: 2),
//                                         Text('4', style: TextStyle(fontSize: 12)),
//                                         SizedBox(width: 4),
//                                         Text('3', style: TextStyle(fontSize: 12)),
//                                         SizedBox(width: 4),
//                                         Text('7', style: TextStyle(fontSize: 12)),
//                                         SizedBox(width: 4),
//                                         Text('5', style: TextStyle(fontSize: 12)),
//                                         SizedBox(width: 4),
//                                         Text('2', style: TextStyle(fontSize: 12)),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               Column(
//                                 children: [
//                                   Text(
//                                     '27',
//                                     style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
//                                   ),
//                                   Text(
//                                     'km/h',
//                                     style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                                   ),
//                                 ],
//                               ),
//                               SizedBox(width: 20),
//                               Column(
//                                 children: [
//                                   Icon(Icons.navigation, color: Colors.red, size: 16),
//                                   SizedBox(height: 4),
//                                   Text(
//                                     '0.00 km',
//                                     style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//
//                       SizedBox(height: 20),
//
//                       // Location info
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 16),
//                         child: Text(
//                           'National Highway 544, Coimbatore 638405, Pallampatti, India, Tamil Nadu',
//                           style: TextStyle(fontSize: 12, color: Colors.grey[700]),
//                           textAlign: TextAlign.center,
//                         ),
//                       ),
//
//                       SizedBox(height: 20),
//
//                       // Action buttons
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 16),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                           children: [
//                             _buildActionButton(Icons.history, 'Live History'),
//                             _buildActionButton(Icons.camera_alt, 'Live Gallery'),
//                             _buildActionButton(Icons.settings, 'Controls'),
//                             _buildActionButton(Icons.local_gas_station, 'Fuel'),
//                             _buildActionButton(Icons.power_settings_new, 'Immobilize'),
//                             _buildActionButton(Icons.more_horiz, 'More'),
//                           ],
//                         ),
//                       ),
//
//                       SizedBox(height: 20),
//
//                       // Time display
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 16),
//                         child: Row(
//                           children: [
//                             Expanded(
//                               child: Column(
//                                 children: [
//                                   Text(
//                                     'Jul 08,2025, 04:32:17 PM',
//                                     style: TextStyle(color: Colors.red, fontSize: 11),
//                                   ),
//                                   Text(
//                                     'Device Time',
//                                     style: TextStyle(color: Colors.grey[600], fontSize: 10),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             Expanded(
//                               child: Column(
//                                 children: [
//                                   Text(
//                                     'Jul 08,2025, 04:32:17 PM',
//                                     style: TextStyle(color: Colors.red, fontSize: 11),
//                                   ),
//                                   Text(
//                                     'Server Time',
//                                     style: TextStyle(color: Colors.grey[600], fontSize: 10),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       SizedBox(height: 20),
//
//                       // Status indicators
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 16),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceAround,
//                           children: [
//                             _buildStatusIndicator('Running', '00:00:00 Hrs', Colors.green),
//                             _buildStatusIndicator('Stop', '00:00:00 Hrs', Colors.orange),
//                             _buildStatusIndicator('Idle', '00:00:00 Hrs', Colors.amber),
//                             _buildStatusIndicator('Inactive', '00:00:00 Hrs', Colors.blue),
//                           ],
//                         ),
//                       ),
//
//                       SizedBox(height: 30),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//       bottomNavigationBar: Container(
//         height: 70,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black12,
//               blurRadius: 4,
//               offset: Offset(0, -2),
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//           children: [
//             _buildBottomNavItem(Icons.location_on, 'Live', Colors.red, true),
//             _buildBottomNavItem(Icons.play_arrow, 'History', Colors.grey, false),
//             _buildBottomNavItem(Icons.notifications, 'Alerts', Colors.grey, false),
//             _buildBottomNavItem(Icons.bar_chart, 'Reports', Colors.grey, false),
//             _buildBottomNavItem(Icons.menu, 'More', Colors.grey, false),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildActionButton(IconData icon, String label) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           width: 40,
//           height: 40,
//           decoration: BoxDecoration(
//             color: Colors.grey[100],
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Icon(icon, color: Colors.grey[700], size: 20),
//         ),
//         SizedBox(height: 6),
//         Text(
//           label,
//           style: TextStyle(fontSize: 9, color: Colors.grey[700]),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }
//
//   Widget _buildStatusIndicator(String label, String time, Color color) {
//     return Column(
//       children: [
//         Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 8,
//               height: 8,
//               decoration: BoxDecoration(
//                 color: color,
//                 shape: BoxShape.circle,
//               ),
//             ),
//             SizedBox(width: 6),
//             Text(
//               label,
//               style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
//             ),
//           ],
//         ),
//         SizedBox(height: 2),
//         Text(
//           time,
//           style: TextStyle(fontSize: 9, color: Colors.grey[600]),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildBottomNavItem(IconData icon, String label, Color color, bool isSelected) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Icon(icon, color: color, size: 24),
//         SizedBox(height: 2),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 10,
//             color: color,
//             fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lottie/lottie.dart' as lottie;
import 'package:shazomgps/app/modules/track_vehicle_module/track_vehicle_controller.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

class TrackPage extends StatelessWidget {
  final TrackController controller = Get.put(TrackController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            onMapCreated: controller.onMapCreated,
            initialCameraPosition: TrackController.initialPosition,
            markers: controller.markers,
            polylines: controller.polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Custom App Bar
          _buildAppBar(context),

          // Map control buttons
          _buildMapControls(),

          // Bottom Sheet
          _buildBottomSheet(context),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Positioned(
      top: 40,
      left: 10,
      child: GestureDetector(
        onTap: () => Get.back(),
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
    return Positioned(
      bottom: 320,
      right: 20,
      child: Column(
        children: [
          GestureDetector(
            onTap: controller.onMyLocationPressed,
            child: Container(
              width: 45,
              height: 45,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child:
                  const Icon(Icons.my_location, color: Colors.blue, size: 22),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: controller.onLayersPressed,
            child: Container(
              width: 45,
              height: 45,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Icon(Icons.layers_outlined,
                  color: Colors.grey[700], size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSheet(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.32,
      maxChildSize: 0.7,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.only(top: 80),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        children: [
                          // Space for speedometer (half overlapping)
                          const SizedBox(height: 10),
                          // Vehicle info card
                          _buildVehicleInfoCard(),
                          const SizedBox(height: 20),
                          // Location info
                          _buildLocationInfo(),
                          const SizedBox(height: 4.5),
                          const Divider(),
                          const SizedBox(height: 8),
                          // Action buttons
                          _buildActionButtons(),
                          const SizedBox(height: 6),
                          const Divider(),
                          const SizedBox(height: 10),
                          // Time display
                          _buildTimeDisplay(),
                          const SizedBox(height: 6),
                          const Divider(),
                          const SizedBox(height: 10),
                          _buildStatusIndicators(context),
                          const SizedBox(height: 6),
                          const Divider(),
                          const SizedBox(height: 10),
                          _buildOptionContainer(),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                    Positioned(
                      top: -58,
                      // Position it at the top of bottom sheet minus half height
                      left: MediaQuery.of(context).size.width / 2 - 45,
                      // Center horizontally
                      child: _buildSpeedometer(context),
                    ),
                  ],
                ),
              ),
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
                    Text(
                      controller.vehicleNumber,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                SizedBox(
                  height: 20,
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    itemCount: 6,
                    itemBuilder: (context, index) {
                      return Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: Colors.black12,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              index.toString(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 4,
                          ),
                        ],
                      );
                    },
                  ),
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
                    Text(
                      '${controller.distanceTraveled.toStringAsFixed(2)} km',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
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

  Widget _buildLocationInfo() {
    return Row(
      children: [
        Image.asset("assets/images/current_location.png",
            height: 10, width: 12),
        const SizedBox(
          width: 3,
        ),
        Expanded(
          child: Text(
            controller.currentAddress,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            textAlign: TextAlign.center,
          ),
        ),
      ],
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
            color: Colors.black.withOpacity(0.2), // very soft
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
    return GestureDetector(
      onTap: () => controller.onActionButtonPressed(label),
      child: Row(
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
      ),
    );
  }

  Widget _buildTimeDisplay() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2), // very soft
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
                  controller.deviceTime,
                  style: const TextStyle(color: Colors.red, fontSize: 11),
                ),
                const Text(
                  'Device Time',
                  style: TextStyle(color: Colors.black, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 30,
            width: 10,
            child: VerticalDivider(),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  controller.serverTime,
                  style: const TextStyle(color: Colors.red, fontSize: 11),
                ),
                const Text(
                  'Server Time',
                  style: TextStyle(color: Colors.black, fontSize: 10),
                ),
              ],
            ),
          ),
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
              color: Colors.black.withOpacity(0.2),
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
                const Text("0.00 km",
                    style: TextStyle(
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
              color: Colors.black.withOpacity(0.2),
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
              color: Colors.black.withOpacity(0.2),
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
                        Text("Avg Speed"),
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
      height: 70,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: controller.bottomNavItems
            .map((item) => _buildBottomNavItem(
                item['icon'], item['label'], item['color'], item['isSelected']))
            .toList(),
      ),
    );
  }

  Widget _buildBottomNavItem(
      IconData icon, String label, Color color, bool isSelected) {
    return GestureDetector(
      onTap: () => controller.onBottomNavItemPressed(label),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 2),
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

  Widget _buildSpeedometer(BuildContext context) {
    return GestureDetector(
      onTap: controller.onSpeedometerPressed,
      child: Container(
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
              color: Colors.black.withOpacity(0.15),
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
                          pointers: const <GaugePointer>[
                            NeedlePointer(
                                value: 0,
                                // value: isLoading ||
                                //     socketPModel == null ||
                                //     socketPModel?.speed ==
                                //         null
                                //     ? 0
                                //     : double.parse(
                                //     "${socketPModel?.speed}"),
                                needleLength: 0.55,
                                enableAnimation: true,
                                animationType: AnimationType.ease,
                                needleStartWidth: 1,
                                needleEndWidth: 3,
                                needleColor: ApplicationColors.redColor,
                                knobStyle: KnobStyle(knobRadius: 0.05))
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
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        "0",
                                        // isLoading ||
                                        //     socketPModel ==
                                        //         null ||
                                        //     socketPModel
                                        //         ?.speed ==
                                        //         null
                                        //     ? "0"
                                        //     : "${double.parse("${socketPModel?.speed}").toStringAsFixed(0)}",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      Text(
                                        'kmph',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      SizedBox(height: 10),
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
            color: Colors.black.withOpacity(0.2),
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
            final Map<String,dynamic> item = controller.optionContainer[index];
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

// // Custom Painter for Speedometer
// class SpeedometerPainter extends CustomPainter {
//   final double speed;
//   final double maxSpeed = 120.0;
//
//   SpeedometerPainter(this.speed);
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final center = Offset(size.width / 2, size.height / 2);
//     final radius = size.width / 2 - 10;
//
//     // Draw speed arc background
//     final backgroundPaint = Paint()
//       ..color = Colors.grey.shade200
//       ..strokeWidth = 8
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
//
//     canvas.drawArc(
//       Rect.fromCircle(center: center, radius: radius),
//       -pi * 0.75, // Start angle (top-left)
//       pi * 1.5, // Sweep angle (270 degrees)
//       false,
//       backgroundPaint,
//     );
//
//     // Draw speed arc (active)
//     final speedPaint = Paint()
//       ..shader = LinearGradient(
//         colors: [
//           Colors.green,
//           Colors.yellow,
//           Colors.red,
//         ],
//       ).createShader(Rect.fromCircle(center: center, radius: radius))
//       ..strokeWidth = 8
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
//
//     final speedAngle = (speed / maxSpeed) * pi * 1.5;
//     canvas.drawArc(
//       Rect.fromCircle(center: center, radius: radius),
//       -pi * 0.75, // Start angle
//       speedAngle, // Current speed angle
//       false,
//       speedPaint,
//     );
//
//     // Draw speed indicator marks
//     final markPaint = Paint()
//       ..color = Colors.grey.shade400
//       ..strokeWidth = 2;
//
//     for (int i = 0; i <= 12; i++) {
//       final angle = -pi * 0.75 + (i / 12) * pi * 1.5;
//       final startRadius = radius - 15;
//       final endRadius = radius - (i % 3 == 0 ? 25 : 20);
//
//       final startPoint = Offset(
//         center.dx + startRadius * cos(angle),
//         center.dy + startRadius * sin(angle),
//       );
//       final endPoint = Offset(
//         center.dx + endRadius * cos(angle),
//         center.dy + endRadius * sin(angle),
//       );
//
//       canvas.drawLine(startPoint, endPoint, markPaint);
//     }
//   }
//
//   @override
//   bool shouldRepaint(SpeedometerPainter oldDelegate) => oldDelegate.speed != speed;
// }

// class SpeedometerPainter extends CustomPainter {
//   final double speed;
//   final double maxSpeed;
//
//   SpeedometerPainter(this.speed, {this.maxSpeed = 150});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final center = Offset(size.width / 2, size.height / 2);
//     final radius = size.width / 2 - 16;
//
//     // Sweep from about 200° to -20° (~200° arc)
//     final startAngle = 5 * pi / 4; // 225°
//     final sweepAngle = 5 * pi / 3; // 300°, adjust for appearance
//
//     // Background arc
//     final bgPaint = Paint()
//       ..color = Colors.grey.shade300
//       ..strokeWidth = 10
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
//
//     canvas.drawArc(
//       Rect.fromCircle(center: center, radius: radius),
//       startAngle,
//       sweepAngle,
//       false,
//       bgPaint,
//     );
//
//     // Gradient arc fill
//     final gradient = SweepGradient(
//       startAngle: startAngle,
//       endAngle: startAngle + sweepAngle,
//       colors: [Colors.green, Colors.yellow, Colors.red],
//     );
//
//     final speedPaint = Paint()
//       ..shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius))
//       ..strokeWidth = 10
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
//
//     final speedSweep = (speed.clamp(0, maxSpeed) / maxSpeed) * sweepAngle;
//
//     canvas.drawArc(
//       Rect.fromCircle(center: center, radius: radius),
//       startAngle,
//       speedSweep,
//       false,
//       speedPaint,
//     );
//
//     // Labels (0, 50, 100, 150)
//     final textPainter = TextPainter(textDirection: TextDirection.ltr);
//     for (var i = 0; i <= maxSpeed; i += 50) {
//       final angle = startAngle + (i / maxSpeed) * sweepAngle;
//       final offset = Offset(
//         center.dx + (radius + 20) * cos(angle),
//         center.dy + (radius + 20) * sin(angle),
//       );
//
//       textPainter.text = TextSpan(
//         text: i.toString(),
//         style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black),
//       );
//       textPainter.layout();
//       textPainter.paint(canvas, offset - Offset(textPainter.width / 2, textPainter.height / 2));
//     }
//
//     // Center speed text
//     final speedText = TextPainter(
//       text: TextSpan(
//         text: speed.toInt().toString(),
//         style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
//       ),
//       textDirection: TextDirection.ltr,
//     );
//     speedText.layout();
//     speedText.paint(canvas, Offset(center.dx - speedText.width / 2, center.dy - 14));
//
//     // kmph text
//     final unitText = TextPainter(
//       text: TextSpan(
//         text: "kmph",
//         style: TextStyle(fontSize: 14, color: Colors.black54),
//       ),
//       textDirection: TextDirection.ltr,
//     );
//     unitText.layout();
//     unitText.paint(canvas, Offset(center.dx - unitText.width / 2, center.dy + 14));
//   }
//
//   @override
//   bool shouldRepaint(covariant SpeedometerPainter oldDelegate) =>
//       oldDelegate.speed != speed;
// }
