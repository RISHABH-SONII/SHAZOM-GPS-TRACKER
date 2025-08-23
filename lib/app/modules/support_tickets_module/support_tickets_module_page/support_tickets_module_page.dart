import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shazomgps/app/modules/raise_ticket/raise_ticket_module_page/raise_ticket_module_page.dart';

import '../../../data_models/support_tickets/ticke_model.dart';
import '../../../theme/app_colors.dart';
import '../support_tickets_controller/support_tickets_controller.dart';

class SupportTicketsModulePage extends StatelessWidget {
  final SupportTicketsController controller = Get.put(SupportTicketsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 6,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(
            color: ApplicationColors.lightRed,
            Icons.arrow_back_ios,
            size: 24,
          ),
        ),
        title: const Text(
          "Support Tickets",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          _buildStatusCards(),
          Expanded(child: _buildTicketsList()),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () {
              Get.find<SupportTicketsController>().showSupportDialog();
            },
            child: Container(
              decoration: BoxDecoration(boxShadow: [BoxShadow(blurRadius: 6, spreadRadius: 2, offset: const Offset(0, 4), color: Colors.grey.shade500)], color: Colors.white, shape: BoxShape.circle),
              height: 60,
              width: 60,
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.all(5.0),
                child: Image.asset(
                  'assets/images/colorful_icon/operator.png',
                  height: 36,
                  width: 36,
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          SizedBox(
            height: 60, // Diameter
            width: 60, // Diameter
            child: FloatingActionButton(
              onPressed: () {
                Get.to(RaiseTicketScreen());
                // Get.snackbar(
                //   'Add Ticket',
                //   'New ticket functionality would go here',
                //   snackPosition: SnackPosition.BOTTOM,
                //   backgroundColor: Colors.blue,
                //   colorText: Colors.white,
                // );
              },
              backgroundColor: ApplicationColors.lightRed,
              shape: const CircleBorder(), // ensures perfect circle
              child: const Icon(Icons.add, color: Colors.white, size: 30),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      decoration: BoxDecoration(boxShadow: [BoxShadow(blurRadius: 4, color: Colors.grey.shade500)], color: Colors.white, borderRadius: const BorderRadius.only(bottomRight: Radius.circular(20), bottomLeft: Radius.circular(20))),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildDateField('From Date', controller.fromDate, (date) => controller.setFromDate(date), Colors.green),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _buildDateField('End Date', controller.endDate, (date) => controller.setEndDate(date), ApplicationColors.lightRed),
              ),
              const SizedBox(width: 16),
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: IconButton(
                  onPressed: () => controller.filterTickets(),
                  icon: Icon(
                    size: 30,
                    Icons.search,
                    color: Colors.grey[900],
                  ),
                  tooltip: 'Apply Filter',
                ),
              ),
            ],
          ),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.end,
          //   children: [
          //     TextButton(
          //       onPressed: () => controller.clearFilters(),
          //       child: Text('Clear All', style: TextStyle(color: Colors.red)),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _buildDateField(String label, Rxn<DateTime> dateRx, Function(DateTime?) onDateSelected, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() => GestureDetector(
              onTap: () => _showDateTimePicker(dateRx, onDateSelected),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[600]!),
                  borderRadius: BorderRadius.circular(5),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month, size: 16, color: ApplicationColors.lightRed),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        dateRx.value != null ? DateFormat('dd MMM yyyy hh:mm a').format(dateRx.value!) : 'Select date',
                        style: TextStyle(
                          fontSize: 10,
                          color: dateRx.value != null ? color : Colors.grey[600],
                        ),
                      ),
                    ),
                    // if (dateRx.value != null)
                    //   GestureDetector(
                    //     onTap: () => onDateSelected(null),
                    //     child: Icon(Icons.clear, size: 16, color: Colors.grey[600]),
                    //   ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  void _showDateTimePicker(Rxn<DateTime> dateRx, Function(DateTime?) onDateSelected) async {
    try {
      final date = await showDatePicker(
        context: Get.context!,
        initialDate: dateRx.value ?? DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: Colors.blue,
                onPrimary: Colors.white,
              ),
            ),
            child: child!,
          );
        },
      );

      if (date != null) {
        final time = await showTimePicker(
          context: Get.context!,
          initialTime: TimeOfDay.fromDateTime(dateRx.value ?? DateTime.now()),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Colors.blue,
                  onPrimary: Colors.white,
                ),
              ),
              child: child!,
            );
          },
        );

        if (time != null) {
          final dateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
          onDateSelected(dateTime);
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to select date: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Widget _buildStatusCards() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Obx(() => Row(
            children: [
              Expanded(
                child: _buildStatusCard(
                  'OPEN',
                  controller.openCount.value,
                  Colors.brown,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatusCard(
                  'IN PROGRESS',
                  controller.inProgressCount.value,
                  const Color(0xff7a5e17),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatusCard(
                  'CLOSE',
                  controller.closeCount.value,
                  Colors.green,
                ),
              ),
            ],
          )),
    );
  }

  Widget _buildStatusCard(String title, int count, Color color) {
    return GestureDetector(
      onTap: () {
        // Could add filtering by status here
        Get.snackbar(
          'Filter',
          'Filtering by $title status: $count tickets',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 1),
        );
      },
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTicketsList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(color: Colors.blue),
        );
      }

      if (controller.filteredTickets.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No tickets found',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try adjusting your date filters',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          controller.loadMockData();
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.filteredTickets.length,
          itemBuilder: (context, index) {
            final ticket = controller.filteredTickets[index];
            return _buildTicketCard(ticket);
          },
        ),
      );
    });
  }

  Widget _buildTicketCard(TicketModel ticket) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade500,
            spreadRadius: 0,
            blurRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: controller.getStatusColor(ticket.status).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                          Text(
                            'Ticket Id: ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[800],
                            ),
                          ),
                          Text(
                            '${ticket.id}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'Ticket Type ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[800],
                            ),
                          ),
                          Text(
                            ticket.type,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.calendar_month, size: 20, color: ApplicationColors.appColors0),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('dd MMM yyyy hh:mm a').format(ticket.createdDate),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Issue: ',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(
                        width: 200,
                        child: Text(
                          ticket.issue,
                          style: TextStyle(
                            overflow: TextOverflow.ellipsis,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
              decoration: BoxDecoration(
                color: controller.getStatusColor(ticket.status),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                controller.getStatusText(ticket.status),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
