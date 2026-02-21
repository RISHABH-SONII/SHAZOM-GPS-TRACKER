import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

import '../home_screen_module_controller/home_screen_models.dart';
import '../home_screen_module_controller/home_screen_module_controller.dart';

/// Dashboard / Home screen.
///
/// Uses [GetView] so the controller is always resolved via the binding —
/// no manual [Get.put] / [Get.find] calls needed in the widget tree.
class HomeScreenModulePage extends GetView<HomeScreenModuleController> {
  const HomeScreenModulePage({super.key});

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
        // Fleet selector lives in the AppBar — removes the duplicate
        // "Dashboard" + dropdown row that was previously in the body.
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Obx(
              () => _FleetDropdown(
                value: controller.selectedFleet.value,
                items: controller.fleetOptions,
                onChanged: controller.changeFleet,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle('Fleet Status'),
            const SizedBox(height: 10),
            _FleetStatusCard(controller: controller),
            const SizedBox(height: 18),

            _SectionTitle('Engine Hours'),
            const SizedBox(height: 10),
            _EngineHoursCard(controller: controller),
            const SizedBox(height: 18),

            _SectionTitle('Travel Distance (in KM)'),
            const SizedBox(height: 10),
            _TravelDistanceCard(controller: controller),
            const SizedBox(height: 15),

            // Today's fuel rate header + state selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SectionTitle("Today's Fuel Rate"),
                Obx(
                  () => _StateDropdown(
                    value: controller.selectedState.value,
                    items: controller.statesIndian,
                    onChanged: controller.changeState,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const _FuelRateCard(),
            const SizedBox(height: 12),

            const _MaintenanceReminderCard(),
            const SizedBox(height: 12),

            const _ExpenseCard(),
            const SizedBox(height: 12),

            const _QuickLinksCard(),
            const SizedBox(height: 70),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Small shared helpers
// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dropdowns
// ─────────────────────────────────────────────────────────────────────────────

class _FleetDropdown extends StatelessWidget {
  const _FleetDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(17),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          focusColor: Colors.white,
          dropdownColor: Colors.white,
          icon: const Icon(Icons.arrow_drop_down, color: ApplicationColors.lightRed),
          items: items
              .map((v) => DropdownMenuItem(value: v, child: Text(v, style: const TextStyle(fontSize: 13))))
              .toList(),
          onChanged: (v) { if (v != null) onChanged(v); },
        ),
      ),
    );
  }
}

class _StateDropdown extends StatelessWidget {
  const _StateDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 175,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(17),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          focusColor: Colors.white,
          dropdownColor: Colors.white,
          icon: const Icon(Icons.arrow_drop_down, color: ApplicationColors.lightRed),
          items: items
              .map((v) => DropdownMenuItem(value: v, child: Text(v, style: const TextStyle(fontSize: 13))))
              .toList(),
          onChanged: (v) { if (v != null) onChanged(v); },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Fleet Status Card
// ─────────────────────────────────────────────────────────────────────────────

class _FleetStatusCard extends StatelessWidget {
  const _FleetStatusCard({required this.controller});
  final HomeScreenModuleController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final data = controller.currentFleetData;
          final sections = _pieChartSections(data);
          return Row(
            children: [
              // Pie chart
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 110,
                  child: Stack(
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 0,
                          centerSpaceRadius: 43,
                          sections: sections,
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${data.total}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Colors.black87,
                              ),
                            ),
                            const Text(
                              'Objects',
                              style: TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Legend
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _LegendRow('Running',  Colors.green,        data.running),
                    _LegendRow('Idle',     Colors.orange,       data.idle),
                    _LegendRow('Stopped',  Colors.red.shade900, data.stopped),
                    _LegendRow('Expired',  Colors.red.shade500, data.expired),
                    _LegendRow('InActive', Colors.indigo,       data.inactive),
                    _LegendRow('No Data',  Colors.grey,         data.noData),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  static List<PieChartSectionData> _pieChartSections(FleetStatusData data) {
    if (data.total == 0) return [];
    return [
      if (data.running  > 0) _section(Colors.green,        data.running),
      if (data.idle     > 0) _section(Colors.orange,       data.idle),
      if (data.stopped  > 0) _section(Colors.red.shade900, data.stopped),
      if (data.expired  > 0) _section(Colors.red.shade500, data.expired),
      if (data.inactive > 0) _section(Colors.indigo,       data.inactive),
      if (data.noData   > 0) _section(Colors.grey,         data.noData),
    ];
  }

  static PieChartSectionData _section(Color color, int value) =>
      PieChartSectionData(color: color, value: value.toDouble(), radius: 25, showTitle: false);
}

class _LegendRow extends StatelessWidget {
  const _LegendRow(this.label, this.color, this.value);
  final String label;
  final Color color;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
          Text(
            '$value',
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Engine Hours Card
// ─────────────────────────────────────────────────────────────────────────────

class _EngineHoursCard extends StatelessWidget {
  const _EngineHoursCard({required this.controller});
  final HomeScreenModuleController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: SizedBox(
          height: 170,
          child: Obx(() {
            final data = controller.currentEngineHoursData;
            if (data.isEmpty) {
              return const Center(child: Text('No data available'));
            }
            return LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  topTitles:    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) =>
                          Text('${v.toInt()}', style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        // Guard against out-of-bounds
                        if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                        // Show only first, middle, and last labels to avoid crowding
                        final show = idx == 0 || idx == data.length ~/ 2 || idx == data.length - 1;
                        if (!show) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(data[idx].date, style: const TextStyle(fontSize: 10)),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    top: BorderSide(color: Colors.black, width: 1),
                    right: BorderSide(color: Colors.black, width: 1),
                  ),
                ),
                minX: 0,
                maxX: (data.length - 1).toDouble(),
                minY: 0,
                maxY: 24,
                lineBarsData: [
                  LineChartBarData(
                    spots: data.asMap().entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value.hours))
                        .toList(),
                    isCurved: true,
                    gradient: const LinearGradient(
                      colors: [Color(0xff1da37e), Color(0x801da37e)],
                    ),
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xffADEEC6).withOpacity(0.9),
                          const Color(0xffADEEC6).withOpacity(0.3),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Travel Distance Card
// ─────────────────────────────────────────────────────────────────────────────

class _TravelDistanceCard extends StatelessWidget {
  const _TravelDistanceCard({required this.controller});
  final HomeScreenModuleController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final data = controller.currentTravelDistanceData;
          if (data.isEmpty) {
            return const Center(child: Text('No data available'));
          }

          // Compute maxY dynamically instead of hardcoding 176
          final maxDist = data.map((d) => d.distance).fold(0.0, (a, b) => a > b ? a : b);
          final maxY = ((maxDist * 1.2) / 10).ceil() * 10.0; // round up with 20 % headroom

          return SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                minY: 0,
                barTouchData: BarTouchData(enabled: false),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                        final day = data[idx].day;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            day.length > 3 ? day.substring(0, 3) : day,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              color: Colors.black87,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 35,
                      getTitlesWidget: (value, _) => Text(
                        '${value.toInt()}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
                barGroups: data.asMap().entries.map((entry) {
                  return BarChartGroupData(
                    x: entry.key,
                    groupVertically: true,
                    barRods: [
                      // Background track
                      BarChartRodData(
                        toY: maxY,
                        color: Colors.grey.shade200,
                        width: 12,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(10), bottom: Radius.circular(10),
                        ),
                      ),
                      // Actual value
                      BarChartRodData(
                        toY: entry.value.distance,
                        color: Colors.green,
                        width: 12,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(10), bottom: Radius.circular(10),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Fuel Rate Card
// ─────────────────────────────────────────────────────────────────────────────

class _FuelRateCard extends StatelessWidget {
  const _FuelRateCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FuelTypeColumn('Diesel', 'INR 98.27'),
            Container(
              height: 100,
              width: 2,
              color: ApplicationColors.black4240,
            ),
            _FuelTypeColumn('Petrol', 'INR 98.27'),
          ],
        ),
      ),
    );
  }
}

class _FuelTypeColumn extends StatelessWidget {
  const _FuelTypeColumn(this.label, this.price);
  final String label;
  final String price;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: ApplicationColors.black4240.withOpacity(0.9),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Image.asset('assets/images/colorful_icon/pump.png', width: 50),
        ),
        Text(price),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Maintenance Reminder Card
// ─────────────────────────────────────────────────────────────────────────────

class _MaintenanceReminderCard extends StatelessWidget {
  const _MaintenanceReminderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Maintenance Reminder',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black87),
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Expanded(
                child: _ReminderCounter(
                  title: 'Pending',
                  count: '0',
                  icon: 'assets/images/colorful_icon/alert.png',
                  color: Colors.blue,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _ReminderCounter(
                  title: 'Overdue',
                  count: '1',
                  icon: 'assets/images/colorful_icon/alert (1).png',
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
                      Text('Overdue',  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
                      SizedBox(height: 2),
                      Text('Lic 6921', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.black87)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Image.asset('assets/images/colorful_icon/speedometer.png', width: 27),
                ),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('6413994', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
                      SizedBox(height: 5),
                      Text('50000',   style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.black87)),
                    ],
                  ),
                ),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('19 May 2025', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
                      Text('Date',        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.black87)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderCounter extends StatelessWidget {
  const _ReminderCounter({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String title;
  final String count;
  final String icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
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
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.black87)),
                const SizedBox(height: 4),
                Text(count, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.25),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Image.asset(icon, width: 35, height: 35),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Expense Card
// ─────────────────────────────────────────────────────────────────────────────

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Expense',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black87),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 17),
                  ),
                  const SizedBox(width: 8),
                  const Text('Add Expense'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: ApplicationColors.greyC4C4),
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
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.account_balance_wallet, color: Colors.orange, size: 35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Quick Links Card
// ─────────────────────────────────────────────────────────────────────────────

class _QuickLinksCard extends StatelessWidget {
  const _QuickLinksCard();

  static const _links = [
    _QuickLink('E Challan',        Icons.receipt,         Colors.orange),
    _QuickLink('Get License',      Icons.card_membership, Colors.red),
    _QuickLink('Recharge Fastag',  Icons.credit_card,     Colors.green),
    _QuickLink('Check Tolls',      Icons.local_shipping,  Colors.red),
    _QuickLink('Buy Insurance',    Icons.security,        Colors.blue),
    _QuickLink('Tow Service',      Icons.build,           Colors.orange),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Links',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: ApplicationColors.greyC4C4),
          const SizedBox(height: 12),
          for (int row = 0; row < _links.length; row += 3) ...[
            Row(
              children: [
                for (int col = 0; col < 3; col++) ...[
                  if (col > 0) const SizedBox(width: 5),
                  Expanded(child: _QuickLinkTile(_links[row + col])),
                ],
              ],
            ),
            if (row + 3 < _links.length) const SizedBox(height: 5),
          ],
        ],
      ),
    );
  }
}

class _QuickLink {
  final String title;
  final IconData icon;
  final Color color;
  const _QuickLink(this.title, this.icon, this.color);
}

class _QuickLinkTile extends StatelessWidget {
  const _QuickLinkTile(this.link);
  final _QuickLink link;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(link.icon, color: link.color, size: 20),
          const SizedBox(height: 5),
          Text(
            link.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared card decoration
// ─────────────────────────────────────────────────────────────────────────────

BoxDecoration _cardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    );
