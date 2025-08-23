import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../theme/app_colors.dart';
import '../../support_tickets_controller/support_tickets_controller.dart';

class SupportDialog extends StatelessWidget {
  final SupportTicketsController controller = Get.find<SupportTicketsController>();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Support & Helps',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Underline
            Container(
              height: 1.5,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            const SizedBox(height: 24),

            // Phone Support Row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Phone(${controller.phoneNumber})',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  // Call Button
                  GestureDetector(
                    onTap: () {
                      controller.makePhoneCall();
                      Get.back(); // Close dialog after action
                    },
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      child: const Icon(
                        Icons.phone,
                        color: ApplicationColors.lightRed,
                        size: 20,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // WhatsApp Button
                  GestureDetector(
                    onTap: () {
                      controller.openWhatsApp();
                      Get.back(); // Close dialog after action
                    },
                    child: Container(
                        padding: const EdgeInsets.all(5),
                        child: Image.asset(
                          "assets/images/colorful_icon/whatsapp.png",
                          width: 23,
                          height: 23,
                        )),
                  ),
                ],
              ),
            ),

            // Email Support Row
            GestureDetector(
              onTap: () {
                controller.sendEmail();
                Get.back(); // Close dialog after action
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        'Email(${controller.email})',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    // Email Button
                    Container(
                      padding: const EdgeInsets.all(8),
                      child: const Icon(
                        Icons.email,
                        color: ApplicationColors.lightRed,
                        size: 23,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Close Button
            // SizedBox(
            //   width: double.infinity,
            //   child: ElevatedButton(
            //     onPressed: () => Get.back(),
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor: Colors.grey[200],
            //       foregroundColor: Colors.black87,
            //       elevation: 0,
            //       padding: const EdgeInsets.symmetric(vertical: 12),
            //       shape: RoundedRectangleBorder(
            //         borderRadius: BorderRadius.circular(10),
            //       ),
            //     ),
            //     child: const Text(
            //       'Close',
            //       style: TextStyle(
            //         fontSize: 16,
            //         fontWeight: FontWeight.w500,
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
