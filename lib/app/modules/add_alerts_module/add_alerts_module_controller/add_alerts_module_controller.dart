import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddAlertsModuleController extends GetxController {
  // Text controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  // Devices (dummy data for example)
  final devices = ["Device A", "Device B", "Device C"];
  var selectedDevices = <String>[].obs;

  // Notification checkboxes
  var soundNotification = true.obs;
  var pushNotification = true.obs;
  var emailNotification = false.obs;

  // Validation messages
  var nameError = RxString('');
  var deviceError = RxString('');
  var emailError = RxString('');

  // Select/Deselect devices
  void selectAllDevices() {
    selectedDevices.value = [];

    for (var element in devices) {
      selectedDevices.value.add(element);
    }
  }

  void deselectAllDevices() {
    selectedDevices.clear();
  }

  void toggleDevice(String device) {
    if (selectedDevices.contains(device)) {
      selectedDevices.remove(device);
    } else {
      selectedDevices.add(device);
    }
  }

  // Validate all fields
  bool validate() {
    bool isValid = true;
    var nameError = RxString('');
    if (nameController.text.trim().isEmpty) {
      nameError.value = "Name is required";
      isValid = false;
    } else {
      nameError.value = '';
    }

    if (selectedDevices.isEmpty) {
      deviceError.value = "Select at least one device";
      isValid = false;
    } else {
      deviceError.value = '';
    }

    if (emailNotification.value) {
      String emailText = emailController.text.trim();
      if (emailText.isEmpty) {
        emailError.value = "Email required";
        isValid = false;
      } else {
        List<String> emails = emailText.split(";");
        for (var e in emails) {
          if (!GetUtils.isEmail(e.trim())) {
            emailError.value = "Invalid email: $e";
            isValid = false;
            break;
          }
        }
      }
    } else {
      emailError.value = '';
    }

    return isValid;
  }

  void saveAlert() {
    if (validate()) {
      Get.snackbar("Success", "Alert saved successfully!", snackPosition: SnackPosition.BOTTOM);
    }
  }
}
