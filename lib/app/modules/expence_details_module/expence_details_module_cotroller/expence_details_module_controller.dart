import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class ExpenceDetailsModuleController extends GetxController {
  final Map<String, String> expenseData = {
    'Expense Type': 'Food',
    'Description': 'testing',
    'Device Name': 'TN37BRF099',
    'Odometer': '464919',
    'Quantity': '1.0',
    'Amount': '320.0',
    'Payment Mode': 'Online',
    'Date': '03 Feb 2025',
  };

  // You can update this data from API or other sources
  void updateExpenseData(Map<String, String> newData) {
    expenseData.addAll(newData);
    update(); // Notify GetX to rebuild UI
  }
}
