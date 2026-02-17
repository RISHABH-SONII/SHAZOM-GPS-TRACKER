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
                        height: 45,
                        decoration: BoxDecoration(
                          color: ApplicationColors.white,
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              padding: const EdgeInsets.all(0),
                              focusColor: ApplicationColors.white,
                              dropdownColor: ApplicationColors.white,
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
            const SizedBox(height: 18),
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
            const SizedBox(height: 18),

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
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Today's Fuel Rate",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    right: 14.0,
                  ),
                  child: Obx(() => Container(
                        height: 45,
                        width: 180,
                        decoration: BoxDecoration(
                          color: ApplicationColors.white,
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              padding: const EdgeInsets.all(0),
                              isExpanded: true,
                              focusColor: ApplicationColors.white,
                              dropdownColor: ApplicationColors.white,
                              value: controller.selectedState.value,
                              icon: const Icon(
                                Icons.arrow_drop_down,
                                color: ApplicationColors.lightRed,
                              ),
                              items: controller.statesIndian.map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  controller.changeStates(newValue);
                                }
                              },
                            ),
                          ),
                        ),
                      )),
                ),
              ],
            ),

            const SizedBox(height: 10),
            _buildTodaysFuelRateCard(),
            const SizedBox(height: 8),
            // Quick Actions Card
            // _buildQuickActionsCard(),
            // const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _buildMaintenanceReminderCard(),
            ),
            const SizedBox(height: 12),
            // Expense Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _buildExpenseCard(),
            ),
            const SizedBox(height: 12),

            // Quick Links Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _buildQuickLinksCard(),
            ),
            const SizedBox(height: 70),
          ],
        ),
      ),
    );
  }

  Widget _buildFleetStatusCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Pie Chart
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 100,
                    child: Obx(() => Stack(
                          children: [
                            PieChart(
                              PieChartData(
                                sectionsSpace: 0,
                                centerSpaceRadius: 43,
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
                          _buildLegendItem('Idle', Colors.orange, controller.idleCount),
                          _buildLegendItem('Stopped', Colors.red.shade900, controller.stoppedCount),
                          _buildLegendItem('Expired', Colors.red.shade500, controller.expiredCount),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 170,
              child: Obx(() => LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              final data = controller.currentEngineHoursData;
                              // if (value.toInt() >= 0 && value.toInt() < data.length) {
                              if (value == 0 || value == 8 || value == 16 || value == 20 || value == 24) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Text(
                                    data[value.toInt()].date,
                                    style: const TextStyle(fontSize: 10),
                                  ),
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
                      borderData: FlBorderData(
                        show: true,
                        border: const Border(
                          top: BorderSide(color: Colors.black, width: 1),
                          right: BorderSide(color: Colors.black, width: 1),
                          bottom: BorderSide.none,
                          left: BorderSide.none,
                        ),
                      ),
                      minX: 0,
                      maxX: controller.currentEngineHoursData.length.toDouble() - 1,
                      minY: 0,
                      maxY: 24,
                      lineBarsData: [
                        LineChartBarData(
                          spots: controller.currentEngineHoursData.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.hours)).toList(),
                          isCurved: true,
                          gradient: LinearGradient(
                            colors: [const Color(0xff1da37e), const Color(0xff1da37e).withOpacity(0.5)],
                          ),
                          barWidth: 2,
                          belowBarData: BarAreaData(
                            applyCutOffY: true,
                            cutOffY: 1,
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xffADEEC6).withOpacity(0.9),
                                const Color(0xffADEEC6).withOpacity(0.5), //.withOpacity(0.5)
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title matching screenshot
            const Text(
              'Travel Distance (in KM)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: 250,
              child: Obx(() {
                final data = controller.currentTravelDistanceData;
                return BarChart(
                  BarChartData(
                    maxY: 176,
                    minY: 0,
                    barTouchData: BarTouchData(enabled: false),
                    titlesData: FlTitlesData(
                      show: true,
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < data.length) {
                              final day = data[index].day;
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  day.length > 3 ? day.substring(0, 3) : day,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                    color: Colors.black87,
                                  ),
                                ),
                              );
                            }
                            return const Text('');
                          },
                          reservedSize: 30,
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 35,
                          interval: 22, // 176/8 = 22
                          getTitlesWidget: (value, meta) {
                            return Text(
                              value.toInt().toString(),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    barGroups: data.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;

                      return BarChartGroupData(
                        x: index,
                        groupVertically: true,
                        barRods: [
                          // Background bar (grey)
                          BarChartRodData(
                            toY: 176, // Max height
                            color: Colors.grey.shade200,
                            width: 12,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(10),
                              bottom: Radius.circular(10),
                            ),
                          ),
                          // Active bar (green)
                          BarChartRodData(
                            toY: item.distance > 0 ? item.distance.toDouble() : 0,
                            color: Colors.green,
                            width: 12,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(10),
                              bottom: Radius.circular(10),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaysFuelRateCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Text(
                  "Diesel",
                  style: TextStyle(fontWeight: FontWeight.w600, color: ApplicationColors.black4240.withOpacity(0.9)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Image.asset(
                    "assets/images/colorful_icon/pump.png",
                    width: 50,
                  ),
                ),
                const Text("INR 98.27")
              ],
            ),
            Container(
              color: ApplicationColors.black4240,
              height: 120,
              width: 2.5,
            ),
            Column(
              children: [
                Text(
                  "Petrol",
                  style: TextStyle(fontWeight: FontWeight.w600, color: ApplicationColors.black4240.withOpacity(0.9)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Image.asset(
                    "assets/images/colorful_icon/pump.png",
                    width: 50,
                  ),
                ),
                const Text("INR 98.27")
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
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
          color: Colors.orange,
          value: controller.idleCount.toDouble(),
          radius: 25,
          showTitle: false,
        ),
      if (controller.stoppedCount > 0)
        PieChartSectionData(
          color: Colors.red.shade900,
          value: controller.stoppedCount.toDouble(),
          radius: 25,
          showTitle: false,
        ),
      if (controller.expiredCount > 0)
        PieChartSectionData(
          color: Colors.red.shade500,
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

Widget _buildMaintenanceReminderCard() {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Maintenance Reminder',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildReminderItem(
                'Pending',
                '0',
                "assets/images/colorful_icon/alert.png",
                Colors.blue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildReminderItem(
                'Overdue',
                '1',
                "assets/images/colorful_icon/alert (1).png",
                Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey.shade100,
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overdue',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Lic 6921',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Image.asset(
                    "assets/images/colorful_icon/speedometer.png",
                    width: 27,
                    // height: 30,
                  )),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '6413994',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Text(
                      '50000',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '19 May 2025',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      'Date',
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
      ],
    ),
  );
}

Widget _buildReminderItem(String title, String count, String icon, Color color) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.25),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Image.asset(
              icon,
              width: 35,
              height: 35,
            )),
      ],
    ),
  );
}

Widget _buildExpenseCard() {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Expense',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
                const SizedBox(
                  width: 10,
                ),
                const Text("Add Expense")
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Divider(
          height: 1,
          color: ApplicationColors.greyC4C4,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.grey.shade100,
          ),
          child: Row(
            children: [
              const Text(
                '0.0 INR',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: Colors.orange,
                  size: 35,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _buildQuickLinksCard() {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Links',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        const Divider(
          height: 1,
          color: ApplicationColors.greyC4C4,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildQuickLinkItem('E Challan', Icons.receipt, Colors.orange)),
            const SizedBox(width: 5),
            Expanded(child: _buildQuickLinkItem('Get License', Icons.card_membership, Colors.red)),
            const SizedBox(width: 5),
            Expanded(child: _buildQuickLinkItem('Recharge Fastag', Icons.credit_card, Colors.green)),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(child: _buildQuickLinkItem('Check Tolls', Icons.local_shipping, Colors.red)),
            const SizedBox(width: 5),
            Expanded(child: _buildQuickLinkItem('Buy Insurance', Icons.security, Colors.blue)),
            const SizedBox(width: 5),
            Expanded(child: _buildQuickLinkItem('Tow Service', Icons.build, Colors.orange)),
          ],
        ),
      ],
    ),
  );
}

Widget _buildQuickLinkItem(String title, IconData icon, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(
      vertical: 12,
    ),
    decoration: BoxDecoration(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(8),
    ),
    child: SingleChildScrollView(
      child: Column(
        children: [
          // const SizedBox(
          //   width: 4,
          // ),
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    ),
  );
}
