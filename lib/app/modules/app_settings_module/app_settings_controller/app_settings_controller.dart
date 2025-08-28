import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class AppSettingsController extends GetxController {
  // Text controllers
  final oldPasswordController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final String phoneNumber = '8788502944';
  final String email = 'multitrackts@gmail.com';

  // Observables
  var isPasswordVisible = true.obs;
  var selectedValue = "".obs;
  var tempSelection = "".obs;

  // Error messages
  var oldPasswordError = "".obs;
  var passwordError = "".obs;
  var confirmPasswordError = "".obs;

  // Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  // Initialize values
  void initSelection(String initialValue) {
    selectedValue.value = initialValue;
    tempSelection.value = initialValue;
  }

  // Validation logic
  bool validateFields() {
    oldPasswordError.value = "";
    passwordError.value = "";
    confirmPasswordError.value = "";

    if (oldPasswordController.text.trim().isEmpty) {
      oldPasswordError.value = "Old password cannot be empty";
      return false;
    }

    if (passwordController.text.trim().length < 6) {
      passwordError.value = "New password must be at least 6 characters";
      return false;
    }

    if (confirmPasswordController.text.trim().isEmpty) {
      confirmPasswordError.value = "Please confirm your password";
      return false;
    }

    if (passwordController.text.trim() != confirmPasswordController.text.trim()) {
      confirmPasswordError.value = "Passwords do not match";
      return false;
    }

    return true;
  }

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

  @override
  void onClose() {
    oldPasswordController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
