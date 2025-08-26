import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

import '../expence_details_module_cotroller/expence_details_module_controller.dart';

class ExpenceDetailsModulePage extends StatelessWidget {
  const ExpenceDetailsModulePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    final ExpenceDetailsModuleController controller = Get.put(ExpenceDetailsModuleController());

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Expense Detail',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GetBuilder<ExpenceDetailsModuleController>(
          builder: (controller) => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailItem(
                  label: 'Enter Expense Type',
                  value: controller.expenseData['Expense Type']!,
                  hasNextButton: true,
                ),
                const SizedBox(height: 15),
                _buildDetailItem(
                  label: 'Description',
                  value: controller.expenseData['Description']!,
                ),
                const SizedBox(height: 15),
                _buildDetailItem(
                  label: 'Device Name',
                  value: controller.expenseData['Device Name']!,
                ),
                const SizedBox(height: 15),
                _buildDetailItem(
                  label: 'Odometer',
                  value: controller.expenseData['Odometer']!,
                ),
                const SizedBox(height: 15),
                _buildDetailItem(
                  label: 'Quantity',
                  value: controller.expenseData['Quantity']!,
                ),
                const SizedBox(height: 15),
                _buildDetailItem(
                  label: 'Amount',
                  value: controller.expenseData['Amount']!,
                ),
                const SizedBox(height: 15),
                _buildDetailItem(
                  label: 'Payment Mode',
                  value: controller.expenseData['Payment Mode']!,
                ),
                const SizedBox(height: 15),
                _buildDetailItem(
                  label: 'Date',
                  value: controller.expenseData['Date']!,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required String label,
    required String value,
    bool hasNextButton = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: ApplicationColors.greyC4C4, width: 1),
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
