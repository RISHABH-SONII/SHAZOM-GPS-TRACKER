import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SendCommandController extends GetxController {
  var selectedTab = 0.obs;
  var selectedDevice = 'BBOX 2'.obs;
  var selectedCommandType = 'Custom command'.obs;
  var messageText = ''.obs;
  var isLoading = false.obs;
  TextEditingController messege = TextEditingController();
  // Available options
  final List<String> devices = ['BBOX 2', 'BBOX 3', 'BBOX 4', 'Device A', 'Device B'];

  final List<String> commandTypes = ['Custom command', 'Request photo', 'Request video', 'Serial command'];
  final List<String> commandSMSTypes = ['No template'];

  void changeTab(int index) {
    selectedTab.value = index;
    if (selectedTab.value == 1) {
      selectedCommandType.value = 'No template';
    } else {
      selectedCommandType.value = 'Custom command';
    }
    print(selectedCommandType.value);
  }

  void selectDevice(String device) {
    selectedDevice.value = device;
  }

  void selectCommandType(String type) {
    selectedCommandType.value = type;
  }

  void updateMessage(String message) {
    messageText.value = message;
  }

  void sendCommand() async {
    if (messageText.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a message',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    isLoading.value = true;

    try {
      await Future.delayed(Duration(seconds: 2));

      Get.snackbar(
        'Success',
        'Command sent successfully via ${selectedTab.value == 0 ? "GPRS" : "SMS"}',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );

      messageText.value = '';
      messege.text = '';
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send command: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
