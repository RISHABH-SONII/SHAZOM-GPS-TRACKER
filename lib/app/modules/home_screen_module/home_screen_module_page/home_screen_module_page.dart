import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

import '../home_screen_module_controller/home_screen_module_controller.dart';

class HomeScreenModulePage extends StatelessWidget {
  final HomeScreenModuleController controller = Get.put(HomeScreenModuleController());

  HomeScreenModulePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: const Color(0xFFF5F5F5),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    right: 16.0,
                  ),
                  child: Obx(() => Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: controller.selectedFleet.value,
                              icon: const Icon(
                                Icons.arrow_drop_down,
                                color: ApplicationColors.lightRed,
                              ),
                              items: controller.fleetOptionsList.map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  controller.changeFleet(newValue);
                                }
                              },
                            ),
                          ),
                        ),
                      )),
                ),
              ],
            ),
            const SizedBox(
              height: 10,
            ),
            const Text(
              'Fleet Status',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            _buildFleetStatusCard(),
            const SizedBox(height: 20),
            const Text(
              'Engine Hours',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            // Engine Hours Card
            _buildEngineHoursCard(),
            const SizedBox(height: 20),

            const Text(
              'Travel Distance (in KM)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            _buildTravelDistanceCard(),
            const SizedBox(height: 20),

            // Additional Stats Cards Row
            Row(
              children: [
                Expanded(child: _buildStatCard('Total Vehicles', '24', Icons.directions_car, Colors.blue)),
                const SizedBox(width: 10),
                Expanded(child: _buildStatCard('Active Routes', '12', Icons.route, Colors.green)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildStatCard('Fuel Usage', '1,250L', Icons.local_gas_station, Colors.orange)),
                const SizedBox(width: 10),
                Expanded(child: _buildStatCard('Maintenance', '3 Due', Icons.build, Colors.red)),
              ],
            ),
            const SizedBox(height: 20),

            // Recent Activities Card
            _buildRecentActivitiesCard(),
            const SizedBox(height: 20),

            // Quick Actions Card
            _buildQuickActionsCard(),
            const SizedBox(height: 20),

            // Bottom Navigation Icons
            _buildBottomIcons(),
          ],
        ),
      ),
    );
  }

  Widget _buildFleetStatusCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Row(
              children: [
                // Pie Chart
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 200,
                    child: Obx(() => Stack(
                          children: [
                            PieChart(
                              PieChartData(
                                sectionsSpace: 2,
                                centerSpaceRadius: 50,
                                sections: _getPieChartSections(),
                              ),
                            ),
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${controller.totalObjects}',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const Text(
                                    'Objects',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )),
                  ),
                ),

                // Legend
                Expanded(
                  flex: 2,
                  child: Obx(() => Column(
                        children: [
                          _buildLegendItem('Running', Colors.green, controller.runningCount),
                          _buildLegendItem('Idle', Colors.blue, controller.idleCount),
                          _buildLegendItem('Stopped', Colors.red, controller.stoppedCount),
                          _buildLegendItem('Expired', Colors.orange, controller.expiredCount),
                          _buildLegendItem('InActive', Colors.indigo, controller.inactiveCount),
                          _buildLegendItem('No Data', Colors.grey, controller.noDataCount),
                        ],
                      )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEngineHoursCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 200,
              child: Obx(() => LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final data = controller.currentEngineHoursData;
                              if (value.toInt() >= 0 && value.toInt() < data.length) {
                                return Text(
                                  data[value.toInt()].date,
                                  style: const TextStyle(fontSize: 10),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: true),
                      minX: 0,
                      maxX: controller.currentEngineHoursData.length.toDouble() - 1,
                      minY: 0,
                      maxY: 25,
                      lineBarsData: [
                        LineChartBarData(
                          spots: controller.currentEngineHoursData.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.hours)).toList(),
                          isCurved: true,
                          gradient: const LinearGradient(
                            colors: [Colors.green, Colors.lightGreen],
                          ),
                          barWidth: 3,
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                Colors.green.withOpacity(0.3),
                                Colors.lightGreen.withOpacity(0.1),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTravelDistanceCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 200,
              child: Obx(() {
                final data = controller.currentTravelDistanceData;
                return Stack(
                  children: [
                    // Y-axis labels
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 30,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildYLabel('176'),
                          _buildYLabel('154'),
                          _buildYLabel('132'),
                          _buildYLabel('110'),
                          _buildYLabel('88'),
                        ],
                      ),
                    ),

                    // Bar chart area
                    Positioned(
                      left: 30,
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: Column(
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: data.asMap().entries.map((entry) {
                                final index = entry.key;
                                final item = entry.value;
                                final maxDistance = 176.0; // Fixed max as per screenshot
                                final normalizedHeight = (item.distance / maxDistance) * 140;

                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Container(
                                          width: double.infinity,
                                          height: normalizedHeight > 0 ? normalizedHeight : 2,
                                          decoration: BoxDecoration(
                                            color: item.distance > 0 ? Colors.green : Colors.grey.shade300,
                                            borderRadius: const BorderRadius.vertical(
                                              top: Radius.circular(2),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // X-axis labels
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: data
                                .map((item) => Expanded(
                                      child: Text(
                                        "${item.day.substring(0, 3)}", // Show first 3 characters
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        color: Colors.grey,
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitiesCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Activities',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            _buildActivityItem(
              'Vehicle N378R5099 completed route',
              '2 hours ago',
              Icons.check_circle,
              Colors.green,
            ),
            _buildActivityItem(
              'Maintenance scheduled for N378R5100',
              '4 hours ago',
              Icons.build,
              Colors.orange,
            ),
            _buildActivityItem(
              'New route assigned to N378R5101',
              '6 hours ago',
              Icons.route,
              Colors.blue,
            ),
            _buildActivityItem(
              'Fuel alert for N378R5102',
              '8 hours ago',
              Icons.warning,
              Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(String title, String time, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    'Add Vehicle',
                    Icons.add_circle,
                    Colors.green,
                    () {
                      // Add vehicle action
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    'Create Route',
                    Icons.route,
                    Colors.blue,
                    () {
                      // Create route action
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    'Schedule Service',
                    Icons.build,
                    Colors.orange,
                    () {
                      // Schedule service action
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    'Generate Report',
                    Icons.assessment,
                    Colors.purple,
                    () {
                      // Generate report action
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomIcons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildBottomIcon(Icons.add, Colors.red),
        _buildBottomIcon(Icons.location_on, Colors.red),
        _buildBottomIcon(Icons.directions_car, Colors.red),
        _buildBottomIcon(Icons.receipt_long, Colors.red),
        _buildBottomIcon(Icons.settings, Colors.grey),
      ],
    );
  }

  Widget _buildBottomIcon(IconData icon, Color color) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: color == Colors.red ? Colors.red : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: color == Colors.red ? Colors.white : Colors.grey.shade600,
        size: 24,
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            value.toString(),
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _getPieChartSections() {
    final total = controller.totalObjects;

    if (total == 0) return [];

    return [
      if (controller.runningCount > 0)
        PieChartSectionData(
          color: Colors.green,
          value: controller.runningCount.toDouble(),
          radius: 25,
          showTitle: false,
        ),
      if (controller.idleCount > 0)
        PieChartSectionData(
          color: Colors.blue,
          value: controller.idleCount.toDouble(),
          radius: 25,
          showTitle: false,
        ),
      if (controller.stoppedCount > 0)
        PieChartSectionData(
          color: Colors.red,
          value: controller.stoppedCount.toDouble(),
          radius: 25,
          showTitle: false,
        ),
      if (controller.expiredCount > 0)
        PieChartSectionData(
          color: Colors.orange,
          value: controller.expiredCount.toDouble(),
          radius: 25,
          showTitle: false,
        ),
      if (controller.inactiveCount > 0)
        PieChartSectionData(
          color: Colors.indigo,
          value: controller.inactiveCount.toDouble(),
          radius: 25,
          showTitle: false,
        ),
      if (controller.noDataCount > 0)
        PieChartSectionData(
          color: Colors.grey,
          value: controller.noDataCount.toDouble(),
          radius: 25,
          showTitle: false,
        ),
    ];
  }
}
////////////////////////////////////////////////
// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../home_screen_module_controller/home_screen_module_controller.dart';
//
// class HomeScreenModulePage extends StatelessWidget {
//   final HomeScreenModuleController controller = Get.put(HomeScreenModuleController());
//
//   HomeScreenModulePage({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F5F5),
//       appBar: AppBar(
//         title: const Text(
//           'Dashboard',
//           style: TextStyle(
//             color: Colors.black87,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         backgroundColor: Colors.white,
//         elevation: 0,
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 16.0),
//             child: Obx(() => Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                   decoration: BoxDecoration(
//                     border: Border.all(color: Colors.grey.shade300),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: DropdownButtonHideUnderline(
//                     child: DropdownButton<String>(
//                       value: controller.selectedFleet.value,
//                       icon: const Icon(Icons.keyboard_arrow_down),
//                       items: controller.fleetOptions.map<DropdownMenuItem<String>>((String value) {
//                         return DropdownMenuItem<String>(
//                           value: value,
//                           child: Text(value),
//                         );
//                       }).toList(),
//                       onChanged: (String? newValue) {
//                         if (newValue != null) {
//                           controller.changeFleet(newValue);
//                         }
//                       },
//                     ),
//                   ),
//                 )),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Fleet Status Card
//             _buildFleetStatusCard(),
//             const SizedBox(height: 20),
//
//             // Engine Hours Card
//             _buildEngineHoursCard(),
//             const SizedBox(height: 20),
//
//             // Travel Distance Card
//             _buildTravelDistanceCard(),
//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFleetStatusCard() {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Fleet Status',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//               ),
//             ),
//             const SizedBox(height: 20),
//             Row(
//               children: [
//                 // Pie Chart
//                 Expanded(
//                   flex: 3,
//                   child: SizedBox(
//                     height: 200,
//                     child: Obx(() => Stack(
//                           children: [
//                             PieChart(
//                               PieChartData(
//                                 sectionsSpace: 2,
//                                 centerSpaceRadius: 60,
//                                 sections: _getPieChartSections(),
//                               ),
//                             ),
//                             Center(
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     '${controller.totalObjects}',
//                                     style: const TextStyle(
//                                       fontSize: 24,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black87,
//                                     ),
//                                   ),
//                                   const Text(
//                                     'Objects',
//                                     style: TextStyle(
//                                       fontSize: 14,
//                                       color: Colors.grey,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         )),
//                   ),
//                 ),
//
//                 // Legend
//                 Expanded(
//                   flex: 2,
//                   child: Obx(() => Column(
//                         children: [
//                           _buildLegendItem('Running', Colors.green, controller.currentFleetData.running),
//                           _buildLegendItem('Idle', Colors.blue, controller.currentFleetData.idle),
//                           _buildLegendItem('Stopped', Colors.red, controller.currentFleetData.stopped),
//                           _buildLegendItem('Expired', Colors.orange, controller.currentFleetData.expired),
//                           _buildLegendItem('InActive', Colors.indigo, controller.currentFleetData.inactive),
//                           _buildLegendItem('No Data', Colors.grey, controller.currentFleetData.noData),
//                         ],
//                       )),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEngineHoursCard() {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Engine Hours',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//               ),
//             ),
//             const SizedBox(height: 20),
//             SizedBox(
//               height: 200,
//               child: Obx(() => LineChart(
//                     LineChartData(
//                       gridData: const FlGridData(show: true),
//                       titlesData: FlTitlesData(
//                         bottomTitles: AxisTitles(
//                           sideTitles: SideTitles(
//                             showTitles: true,
//                             getTitlesWidget: (value, meta) {
//                               final data = controller.currentEngineHoursData;
//                               if (value.toInt() >= 0 && value.toInt() < data.length) {
//                                 return Text(
//                                   data[value.toInt()].date,
//                                   style: const TextStyle(fontSize: 10),
//                                 );
//                               }
//                               return const Text('');
//                             },
//                           ),
//                         ),
//                         leftTitles: AxisTitles(
//                           sideTitles: SideTitles(
//                             showTitles: true,
//                             getTitlesWidget: (value, meta) {
//                               return Text(
//                                 value.toInt().toString(),
//                                 style: const TextStyle(fontSize: 10),
//                               );
//                             },
//                           ),
//                         ),
//                         topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                         rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                       ),
//                       borderData: FlBorderData(show: true),
//                       minX: 0,
//                       maxX: controller.currentEngineHoursData.length.toDouble() - 1,
//                       minY: 0,
//                       maxY: 25,
//                       lineBarsData: [
//                         LineChartBarData(
//                           spots: controller.currentEngineHoursData.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.hours)).toList(),
//                           isCurved: true,
//                           gradient: const LinearGradient(
//                             colors: [Colors.green, Colors.lightGreen],
//                           ),
//                           barWidth: 3,
//                           belowBarData: BarAreaData(
//                             show: true,
//                             gradient: LinearGradient(
//                               colors: [
//                                 Colors.green.withOpacity(0.3),
//                                 Colors.lightGreen.withOpacity(0.1),
//                               ],
//                               begin: Alignment.topCenter,
//                               end: Alignment.bottomCenter,
//                             ),
//                           ),
//                           dotData: const FlDotData(show: false),
//                         ),
//                       ],
//                     ),
//                   )),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTravelDistanceCard() {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Travel Distance (in KM)',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//               ),
//             ),
//             const SizedBox(height: 20),
//             SizedBox(
//               height: 250,
//               child: Obx(() => BarChart(
//                     BarChartData(
//                       alignment: BarChartAlignment.spaceAround,
//                       maxY: 200,
//                       barTouchData: BarTouchData(
//                         touchTooltipData: BarTouchTooltipData(
//                           // tooltipBgColor: Colors.blueGrey,
//                           getTooltipItem: (group, groupIndex, rod, rodIndex) {
//                             return BarTooltipItem(
//                               '${rod.toY.round()} KM',
//                               const TextStyle(color: Colors.white),
//                             );
//                           },
//                         ),
//                       ),
//                       titlesData: FlTitlesData(
//                         bottomTitles: AxisTitles(
//                           sideTitles: SideTitles(
//                             showTitles: true,
//                             getTitlesWidget: (value, meta) {
//                               final data = controller.currentTravelDistanceData;
//                               if (value.toInt() >= 0 && value.toInt() < data.length) {
//                                 return Text(
//                                   data[value.toInt()].day,
//                                   style: const TextStyle(fontSize: 10),
//                                 );
//                               }
//                               return const Text('');
//                             },
//                           ),
//                         ),
//                         leftTitles: AxisTitles(
//                           sideTitles: SideTitles(
//                             showTitles: true,
//                             getTitlesWidget: (value, meta) {
//                               return Text(
//                                 value.toInt().toString(),
//                                 style: const TextStyle(fontSize: 10),
//                               );
//                             },
//                           ),
//                         ),
//                         topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                         rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                       ),
//                       borderData: FlBorderData(show: false),
//                       barGroups: controller.currentTravelDistanceData
//                           .asMap()
//                           .entries
//                           .map((e) => BarChartGroupData(
//                                 x: e.key,
//                                 barRods: [
//                                   BarChartRodData(
//                                     toY: e.value.distance,
//                                     color: Colors.green,
//                                     width: 16,
//                                     borderRadius: const BorderRadius.vertical(
//                                       top: Radius.circular(4),
//                                     ),
//                                   ),
//                                 ],
//                               ))
//                           .toList(),
//                     ),
//                   )),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLegendItem(String label, Color color, int value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Container(
//             width: 12,
//             height: 12,
//             decoration: BoxDecoration(
//               color: color,
//               shape: BoxShape.circle,
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               label,
//               style: const TextStyle(fontSize: 12),
//             ),
//           ),
//           Text(
//             value.toString(),
//             style: const TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   List<PieChartSectionData> _getPieChartSections() {
//     final data = controller.currentFleetData;
//     final total = controller.totalObjects;
//
//     if (total == 0) return [];
//
//     return [
//       if (data.running > 0)
//         PieChartSectionData(
//           color: Colors.green,
//           value: data.running.toDouble(),
//           radius: 25,
//           showTitle: false,
//         ),
//       if (data.idle > 0)
//         PieChartSectionData(
//           color: Colors.blue,
//           value: data.idle.toDouble(),
//           radius: 25,
//           showTitle: false,
//         ),
//       if (data.stopped > 0)
//         PieChartSectionData(
//           color: Colors.red,
//           value: data.stopped.toDouble(),
//           radius: 25,
//           showTitle: false,
//         ),
//       if (data.expired > 0)
//         PieChartSectionData(
//           color: Colors.orange,
//           value: data.expired.toDouble(),
//           radius: 25,
//           showTitle: false,
//         ),
//       if (data.inactive > 0)
//         PieChartSectionData(
//           color: Colors.indigo,
//           value: data.inactive.toDouble(),
//           radius: 25,
//           showTitle: false,
//         ),
//       if (data.noData > 0)
//         PieChartSectionData(
//           color: Colors.grey,
//           value: data.noData.toDouble(),
//           radius: 25,
//           showTitle: false,
//         ),
//     ];
//   }
// }
