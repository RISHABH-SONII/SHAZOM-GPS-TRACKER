import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

import '../../expence_details_module/expence_details_module_page/expence_details_module_page.dart';
import '../expense_module_controller/expense_module_controller.dart';

class ExpenseModulePage extends StatelessWidget {
  final ExpenseModuleController controller = Get.put(ExpenseModuleController());

  ExpenseModulePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 6,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
            size: 24,
          ),
          onPressed: () {
            Get.back();
          },
        ),
        title: Obx(() => Text(
              controller.isSelectionMode.value ? '${controller.selectedCount.value} selected' : 'Expense',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            )),
        actions: [
          Obx(() => Padding(
                padding: const EdgeInsets.only(right: 15),
                child: RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Total: ',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextSpan(
                        text: '${controller.totalAmount.toStringAsFixed(1)} INR',
                        style: const TextStyle(
                          color: Colors.pink,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey,
                  blurRadius: 5,
                  spreadRadius: 0,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => controller.showVehicleSelectionDialog(),
                  child: Container(
                    decoration: const BoxDecoration(),
                    height: 35,
                    child: TextField(
                      controller: controller.searchMainController,
                      enabled: false,
                      onChanged: controller.onSearchChanged,
                      style: const TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        hintText: 'Search expense',
                        hintStyle: const TextStyle(fontSize: 11),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Image.asset(
                            'assets/images/colorful_icon/search_icon.png',
                            width: 10,
                            height: 10,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(color: ApplicationColors.darkgreyishredColor, width: 1),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 13),
                // Filter buttons
                Row(
                  children: [
                    ...['Today', 'Yesterday', 'Week', 'Month'].map((filter) {
                      return Obx(() => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Container(
                              child: FilterChip(
                                elevation: 1.8,
                                shadowColor: ApplicationColors.black4240,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                label: Text(
                                  filter,
                                  style: const TextStyle(fontSize: 12, color: ApplicationColors.lightRed2),
                                ),
                                selected: controller.selectedFilter.value == filter,
                                onSelected: (_) => controller.onFilterChanged(filter),
                                selectedColor: ApplicationColors.lightRed.withOpacity(0.4),
                                checkmarkColor: ApplicationColors.lightRed.withOpacity(0.4),
                                showCheckmark: false,
                              ),
                            ),
                          ));
                    }).toList(),
                    // Filter icon button
                    Container(
                      alignment: Alignment.center,
                      height: 34,
                      width: 36,
                      decoration: BoxDecoration(
                        color: Colors.pink,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: InkWell(
                        onTap: controller.showFilterBottomSheet,
                        child: const Icon(
                          Icons.tune,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
              ],
            ),
          ),
          // Chart
          const SizedBox(
            height: 13,
          ),
          Container(
            height: 200,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.black54, width: 1), right: BorderSide(color: Colors.black54, width: 1)),
            ),
            margin: const EdgeInsets.only(bottom: 10, right: 15),
            child: Obx(() => controller.selectedMonth.toString() != ''
                ? LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawHorizontalLine: false,
                        drawVerticalLine: false,
                        horizontalInterval: 180,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey[300]!,
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 45,
                            interval: 180,
                            getTitlesWidget: (value, meta) {
                              if (value % 180 == 0) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Text(
                                    value.toInt().toString(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[800],
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                );
                              }
                              return Container();
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              if (value == 0) {
                                return Text(
                                  '12/2024',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[800],
                                    fontWeight: FontWeight.w700,
                                  ),
                                );
                              } else if (value == 14) {
                                return Text(
                                  '2/2025',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[800],
                                    fontWeight: FontWeight.w700,
                                  ),
                                );
                              } else if (value == 29) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: Text(
                                    '3/2025',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[800],
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                );
                              }
                              return Container();
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: Border(
                          left: BorderSide(color: Colors.grey[300]!, width: 1),
                          bottom: BorderSide(color: Colors.grey[300]!, width: 1),
                        ),
                      ),
                      minX: 0,
                      maxX: 29,
                      minY: 180,
                      maxY: 1620,
                      lineBarsData: [
                        LineChartBarData(
                          isStepLineChart: false,
                          spots: controller.getChartData(),
                          isCurved: true,
                          curveSmoothness: 0.3,
                          color: Colors.teal,
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.green.withOpacity(0.6),
                                Colors.green.withOpacity(0.4),
                                Colors.green.withOpacity(0.08),
                              ],
                            ),
                          ),
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  )
                : const SizedBox()),
          ),
          // Expense list
          Expanded(
            child: Obx(() => ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: controller.filteredExpenses.length,
                  itemBuilder: (context, index) {
                    final expense = controller.filteredExpenses[index];
                    return InkWell(
                      onTap: () {
                        debugPrint(">>>>");
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.grey,
                              blurRadius: 2,
                              spreadRadius: 0,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          leading: Obx(() => controller.isSelectionMode.value
                              ? Checkbox(
                                  value: expense.isSelected,
                                  onChanged: (_) => controller.toggleItemSelection(expense),
                                  activeColor: Colors.pink,
                                )
                              : Container(
                                  alignment: Alignment.center,
                                  height: 50,
                                  width: 50,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: ApplicationColors.greyC4C4, width: 2),
                                    borderRadius: BorderRadius.circular(50),
                                    color: Colors.grey[100],
                                  ),
                                  child: Icon(
                                    expense.category == 'Food'
                                        ? Icons.restaurant
                                        : expense.category == 'Transport'
                                            ? Icons.directions_car
                                            : Icons.movie,
                                    color: Colors.grey[600],
                                  ),
                                )),
                          title: Text(
                            expense.id,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(
                                height: 10,
                              ),
                              Container(
                                margin: const EdgeInsets.only(bottom: 3),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 25,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: ApplicationColors.lightRed),
                                  borderRadius: BorderRadius.circular(
                                    12,
                                  ),
                                ),
                                child: Text(
                                  expense.category,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: ApplicationColors.lightRed,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'INR ${expense.amount.toStringAsFixed(1)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    '${expense.date.day} ${_getMonthName(expense.date.month)} ${expense.date.year}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                width: 30,
                              ),
                              Image.asset(
                                "assets/images/colorful_icon/next.png",
                                width: 20,
                                height: 20,
                              )
                            ],
                          ),
                          onTap: () {
                            Get.to(const ExpenceDetailsModulePage());
                          },
                          onLongPress: () {
                            if (!controller.isSelectionMode.value) {
                              controller.toggleSelectionMode();
                              controller.toggleItemSelection(expense);
                            }
                          },
                        ),
                      ),
                    );
                  },
                )),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3), // shadow color
              blurRadius: 8, // soften shadow
              spreadRadius: 2, // extend shadow
              offset: const Offset(0, 4), // move shadow down-right
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: FloatingActionButton(
            onPressed: () {
              // Add new expense
            },
            backgroundColor: Colors.pink,
            elevation: 0, // we handle shadow via BoxDecoration
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}

// Filter Bottom Sheet Widget
class FilterBottomSheet extends StatelessWidget {
  final ExpenseModuleController controller;

  const FilterBottomSheet({Key? key, required this.controller}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Title
          const Text(
            'Choose month',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          // Month grid
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.5,
            children: ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'].map((month) {
              return Obx(() => GestureDetector(
                    onTap: () => controller.onMonthChanged(month),
                    child: Container(
                      decoration: BoxDecoration(
                        color: controller.selectedMonth.value == month ? Colors.pink[50] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: controller.selectedMonth.value == month ? Border.all(color: Colors.pink, width: 1) : Border.all(color: Colors.grey.shade100, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          month,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: controller.selectedMonth.value == month ? Colors.pink : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ));
            }).toList(),
          ),
          const SizedBox(height: 30),
          // Apply button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.applyMonthFilter,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Apply',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
