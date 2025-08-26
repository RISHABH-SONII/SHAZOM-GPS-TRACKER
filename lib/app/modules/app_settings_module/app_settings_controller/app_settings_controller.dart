import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppSettingsController extends GetxController {
  // Text controllers
  final oldPasswordController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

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

  @override
  void onClose() {
    oldPasswordController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
