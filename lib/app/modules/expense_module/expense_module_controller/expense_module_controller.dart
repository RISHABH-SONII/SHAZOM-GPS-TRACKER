import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data_models/expence/expence_model.dart';
import '../../../data_models/raise_ticket_model/vehicle_model.dart';
import '../../../theme/app_colors.dart';
import '../expense_module_page/expense_module_page.dart';

class ExpenseModuleController extends GetxController {
  var expenses = <Expense>[].obs;
  var filteredExpenses = <Expense>[].obs;
  var searchQuery = ''.obs;
  var selectedFilter = 'Today'.obs;
  var selectedMonth = 'January'.obs;
  var isSelectionMode = false.obs;
  var selectedCount = 0.obs;

  // Text Controllers
  final searchMainController = TextEditingController();
  final searchController = TextEditingController();
  var filteredVehicles = <Vehicle>[].obs;
  // Observable variables
  var selectedVehicles = <Vehicle>[].obs;
  var selectedVehiclesAll = ''.obs;
  var isLoading = false.obs;

  // Sample data - replace with your API data
  final List<Vehicle> availableVehicles = [
    Vehicle(id: '1', number: 'TN37BR5099', type: '', location: ''),
    Vehicle(id: '2', number: 'MH12RK8741', type: '', location: ''),
    Vehicle(id: '3', number: 'BR09GB6140', type: '', location: ''),
    Vehicle(id: '4', number: 'UP66V2733', type: 'TIAGO', location: ''),
    Vehicle(id: '5', number: 'Truck', type: '', location: ''),
    Vehicle(id: '6', number: 'TN37BR5102', type: '', location: '6921'),
    Vehicle(id: '7', number: 'LEE3804', type: '', location: ''),
    Vehicle(id: '8', number: 'MP17G2865', type: '', location: ''),
    Vehicle(id: '9', number: '5612', type: '', location: ''),
    Vehicle(id: '10', number: '68080', type: '', location: ''),
    Vehicle(id: '11', number: 'KL45Q8460', type: '', location: ''),
  ];

  @override
  void onInit() {
    super.onInit();
    loadSampleData();
    filterExpenses();
  }

  void loadSampleData() {
    expenses.addAll([
      Expense(
        id: 'TN37BR5099',
        title: 'Lunch',
        category: 'Food',
        amount: 320.0,
        date: DateTime.now(),
      ),
      Expense(
        id: 'TN37BR5100',
        title: 'Coffee',
        category: 'Food',
        amount: 150.0,
        date: DateTime.now().subtract(Duration(days: 1)),
      ),
      Expense(
        id: 'TN37BR5101',
        title: 'Groceries',
        category: 'Food',
        amount: 850.0,
        date: DateTime.now().subtract(Duration(days: 2)),
      ),
      Expense(
        id: 'TN37BR5102',
        title: 'Fuel',
        category: 'Transport',
        amount: 500.0,
        date: DateTime.now().subtract(Duration(days: 7)),
      ),
      Expense(
        id: 'TN37BR5103',
        title: 'Movie',
        category: 'Entertainment',
        amount: 400.0,
        date: DateTime.now().subtract(Duration(days: 15)),
      ),
      Expense(
        id: 'TN37BR5102',
        title: 'Fuel',
        category: 'Transport',
        amount: 500.0,
        date: DateTime.now().subtract(Duration(days: 7)),
      ),
      Expense(
        id: 'TN37BR5103',
        title: 'Movie',
        category: 'Entertainment',
        amount: 400.0,
        date: DateTime.now().subtract(Duration(days: 15)),
      ),
    ]);
  }

  void filterExpenses() {
    DateTime now = DateTime.now();
    List<Expense> filtered = [];

    switch (selectedFilter.value) {
      case 'Today':
        filtered = expenses.where((expense) {
          return expense.date.day == now.day && expense.date.month == now.month && expense.date.year == now.year;
        }).toList();
        break;
      case 'Yesterday':
        DateTime yesterday = now.subtract(Duration(days: 1));
        filtered = expenses.where((expense) {
          return expense.date.day == yesterday.day && expense.date.month == yesterday.month && expense.date.year == yesterday.year;
        }).toList();
        break;
      case 'Week':
        DateTime weekAgo = now.subtract(Duration(days: 7));
        filtered = expenses.where((expense) => expense.date.isAfter(weekAgo)).toList();
        break;
      case 'Month':
        filtered = expenses.where((expense) {
          return expense.date.month == now.month && expense.date.year == now.year;
        }).toList();
        break;
    }

    if (searchQuery.value.isNotEmpty) {
      filtered = filtered.where((expense) {
        return expense.title.toLowerCase().contains(searchQuery.value.toLowerCase()) || expense.category.toLowerCase().contains(searchQuery.value.toLowerCase());
      }).toList();
    }
    filteredExpenses.value = filtered;
    update();
  }

  searchApply() {
    List<Expense> filtered = [];

    selectedVehiclesAll.value;
    final items = selectedVehiclesAll.value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    for (var element in items) {
      List<Expense> item = expenses.where((expense) {
        return expense.id.toLowerCase() == element.toLowerCase();
      }).toList();
      filtered.add(item[0]);
    }
    filteredExpenses.value = filtered;
    debugPrint(">>>>>>>>>>>>>${filteredExpenses.value}");
    update();
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    filterExpenses();
  }

  void onFilterChanged(String filter) {
    selectedFilter.value = filter;
    filterExpenses();
  }

  void onMonthChanged(String month) {
    selectedMonth.value = month;
  }

  void applyMonthFilter() {
    // Apply month filter logic here
    Get.back(); // Close bottom sheet
    filterExpenses();
  }

  void showFilterBottomSheet() {
    Get.bottomSheet(
      FilterBottomSheet(controller: this),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
    );
  }

  void toggleSelectionMode() {
    isSelectionMode.value = !isSelectionMode.value;
    if (!isSelectionMode.value) {
      clearSelection();
    }
  }

  void toggleItemSelection(Expense expense) {
    expense.isSelected = !expense.isSelected;
    selectedCount.value = expenses.where((e) => e.isSelected).length;
    update();
  }

  void clearSelection() {
    for (var expense in expenses) {
      expense.isSelected = false;
    }
    selectedCount.value = 0;
    update();
  }

  double get totalAmount {
    return filteredExpenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  List<FlSpot> getChartData() {
    // Create data that matches the screenshot curve
    return [
      FlSpot(0, 1620),
      FlSpot(1, 1580),
      FlSpot(2, 1520),
      FlSpot(3, 1450),
      FlSpot(4, 1380),
      FlSpot(5, 1300),
      FlSpot(6, 1200),
      FlSpot(7, 1100),
      FlSpot(8, 1000),
      FlSpot(9, 920),
      FlSpot(10, 850),
      FlSpot(11, 780),
      FlSpot(12, 720),
      FlSpot(13, 680),
      FlSpot(14, 650),
      FlSpot(15, 620),
      FlSpot(16, 590),
      FlSpot(17, 560),
      FlSpot(18, 540),
      FlSpot(19, 520),
      FlSpot(20, 500),
      FlSpot(21, 480),
      FlSpot(22, 460),
      FlSpot(23, 450),
      FlSpot(24, 440),
      FlSpot(25, 430),
      FlSpot(26, 420),
      FlSpot(27, 410),
      FlSpot(28, 400),
      FlSpot(29, 390),
    ];
  }

  // Filter vehicles based on search
  void filterVehicles(String query) {
    if (query.isEmpty) {
      filteredVehicles.value = availableVehicles;
    } else {
      filteredVehicles.value = availableVehicles.where((vehicle) {
        return vehicle.displayText.toLowerCase().contains(query.toLowerCase()) || vehicle.number.toLowerCase().contains(query.toLowerCase()) || vehicle.type.toLowerCase().contains(query.toLowerCase()) || vehicle.location.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
  }

  // Multi-select vehicle dialog
  void showVehicleSelectionDialog() {
    var tempSelectedVehicles = <Vehicle>[...selectedVehicles];
    searchController.clear();
    filteredVehicles.value = availableVehicles;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 60),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              // Header with back arrow and clear all
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // GestureDetector(
                    //   onTap: () => Get.back(),
                    //   child: const Icon(
                    //     Icons.arrow_back_ios,
                    //     color: Colors.red,
                    //     size: 24,
                    //   ),
                    // ),
                    GestureDetector(
                      onTap: () {
                        tempSelectedVehicles.clear();
                        Get.forceAppUpdate();
                      },
                      child: const Text(
                        'Clear All',
                        style: TextStyle(
                          color: ApplicationColors.lightRed,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Search Field
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: ApplicationColors.lightRed, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: filterVehicles,
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Vehicle List
              Expanded(
                child: Obx(() => ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filteredVehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle = filteredVehicles[index];
                        final isSelected = tempSelectedVehicles.any((v) => v.id == vehicle.id);

                        return GestureDetector(
                          onTap: () {
                            if (isSelected) {
                              tempSelectedVehicles.removeWhere((v) => v.id == vehicle.id);
                            } else {
                              tempSelectedVehicles.add(vehicle);
                            }
                            Get.forceAppUpdate();
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected ? ApplicationColors.lightRed : Colors.grey[600]!,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                    color: isSelected ? ApplicationColors.lightRed : Colors.transparent,
                                  ),
                                  child: isSelected ? const SizedBox.shrink() : null,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    vehicle.displayText,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )),
              ),

              // Bottom Action Buttons
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () => Get.back(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ApplicationColors.lightRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'CANCEL',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () {
                            selectedVehiclesAll.value = '';
                            selectedVehicles.value = tempSelectedVehicles;
                            for (var element in tempSelectedVehicles) {
                              selectedVehiclesAll.value = "${selectedVehiclesAll + element.number},";
                            }
                            searchMainController.text = selectedVehiclesAll.value;
                            searchApply();
                            Get.back();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ApplicationColors.lightRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Apply',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
