import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data_models/support_tickets/ticke_model.dart';
import '../support_tickets_module_page/widgets/support_help_dialog.dart';

class SupportTicketsController extends GetxController {
  // Observable variables
  var allTickets = <TicketModel>[].obs;
  var filteredTickets = <TicketModel>[].obs;
  var fromDate = Rxn<DateTime>();
  var endDate = Rxn<DateTime>();

  // Status counts
  var openCount = 0.obs;
  var inProgressCount = 0.obs;
  var closeCount = 0.obs;

  // Loading state
  var isLoading = false.obs;

  //
  final String phoneNumber = '8788502944';
  final String email = 'multitrackts@gmail.com';

  @override
  void onInit() {
    super.onInit();
    loadMockData();
  }

  void loadMockData() {
    isLoading.value = true;

    allTickets.value = [
      // Current date range tickets (will show with default dates)
      TicketModel(
        id: 248,
        type: 'aaa',
        createdDate: DateTime(2025, 8, 22, 13, 30),
        issue: 'aaaa',
        status: TicketStatus.open,
      ),
      TicketModel(
        id: 249,
        type: 'support',
        createdDate: DateTime(2025, 8, 23, 10, 15),
        issue: 'aaa',
        status: TicketStatus.inProgress,
      ),
      TicketModel(
        id: 250,
        type: 'bug',
        createdDate: DateTime(2025, 8, 24, 16, 45),
        issue: 'Application crash on startup',
        status: TicketStatus.open,
      ),
      TicketModel(
        id: 251,
        type: 'feature',
        createdDate: DateTime(2025, 8, 25, 11, 20),
        issue: 'aaaaa',
        status: TicketStatus.close,
      ),
      // Older tickets (won't show with default dates - for testing filter)
      TicketModel(
        id: 252,
        type: 'bbb',
        createdDate: DateTime(2024, 9, 5, 11, 13),
        issue: 'aaaa',
        status: TicketStatus.open,
      ),
      TicketModel(
        id: 253,
        type: 'ccc',
        createdDate: DateTime(2024, 8, 15, 14, 20),
        issue: 'aaaa',
        status: TicketStatus.close,
      ),
      // Future tickets (for testing)
      TicketModel(
        id: 254,
        type: 'urgent',
        createdDate: DateTime(2025, 8, 26, 9, 0),
        issue: 'aaaa',
        status: TicketStatus.open,
      ),
    ];

    // Set default dates to current range
    fromDate.value = DateTime(2025, 8, 22, 12, 0);
    endDate.value = DateTime(2025, 8, 25, 21, 49);

    isLoading.value = false;
    filterTickets();
  }

  void setFromDate(DateTime? date) {
    fromDate.value = date;
    // filterTickets();
  }

  void setEndDate(DateTime? date) {
    endDate.value = date;
    // filterTickets();
  }

  void clearFilters() {
    fromDate.value = null;
    endDate.value = null;
    filterTickets();
  }

  void filterTickets() {
    if (isLoading.value) return;

    var filtered = allTickets.where((ticket) {
      // Date filter logic
      bool passesDateFilter = true;

      if (fromDate.value != null && endDate.value != null) {
        // Both dates are set - check if ticket is within range (inclusive)
        DateTime ticketDate = ticket.createdDate;
        DateTime startDate = fromDate.value!;
        DateTime endDateValue = endDate.value!;

        passesDateFilter = ticketDate.compareTo(startDate) >= 0 && ticketDate.compareTo(endDateValue) <= 0;
      } else if (fromDate.value != null) {
        // Only from date is set - ticket must be on or after this date
        passesDateFilter = ticket.createdDate.compareTo(fromDate.value!) >= 0;
      } else if (endDate.value != null) {
        // Only end date is set - ticket must be on or before this date
        passesDateFilter = ticket.createdDate.compareTo(endDate.value!) <= 0;
      }

      return passesDateFilter;
    }).toList();

    // Sort by date (newest first)
    filtered.sort((a, b) => b.createdDate.compareTo(a.createdDate));

    filteredTickets.value = filtered;
    updateStatusCounts();
  }

  void updateStatusCounts() {
    openCount.value = filteredTickets.where((t) => t.status == TicketStatus.open).length;
    inProgressCount.value = filteredTickets.where((t) => t.status == TicketStatus.inProgress).length;
    closeCount.value = filteredTickets.where((t) => t.status == TicketStatus.close).length;
  }

  String getStatusText(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return 'OPEN';
      case TicketStatus.inProgress:
        return 'IN PROGRESS';
      case TicketStatus.close:
        return 'CLOSE';
    }
  }

  Color getStatusColor(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return Colors.brown;
      case TicketStatus.inProgress:
        return const Color(0xff7a5e17);
      case TicketStatus.close:
        return Colors.green;
    }
  }

  //dialog

  // Make phone call
  Future<void> makePhoneCall() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        Get.snackbar(
          'Error',
          'Could not make phone call',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to make call: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Open WhatsApp
  Future<void> openWhatsApp() async {
    // Replace with your number (in international format without + or 00)
    const phone = "918788502944";
    const message = "Hello, I am interested!"; // optional

    final url = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(message)}");

    if (await canLaunchUrl(url)) {
      await launchUrl(
        url,
        mode: LaunchMode.externalApplication, // ensures WhatsApp opens
      );
    } else {
      throw 'Could not launch $url';
    }
  }

  // Send Email
  Future<void> sendEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Support Request',
        'body': 'Hello,\n\nI need support with...\n\nBest regards',
      },
    );
    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        Get.snackbar(
          'Error',
          'Could not open email client',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to open email: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Show support dialog
  void showSupportDialog() {
    Get.dialog(
      SupportDialog(),
      barrierDismissible: true,
    );
  }
}
