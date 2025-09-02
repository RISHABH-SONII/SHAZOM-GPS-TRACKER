import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data_models/vehicleList/vehicle_response_model.dart';
import '../../../networking/api_client.dart';
import '../../../networking/dio_interceptor.dart';
import '../../../utils/SharedPrefHelper.dart';
import '../../../utils/snackBar.dart';

class AddAlertsModuleController extends GetxController {
  // Text controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  // Devices (dummy data for example)
  final devices = ["Device A", "Device B", "Device C"];
  var selectedDevices = <Items>[].obs;

  // Notification checkboxes
  var soundNotification = true.obs;
  var pushNotification = true.obs;
  var emailNotification = false.obs;

  // Validation messages
  var nameError = RxString('');
  var deviceError = RxString('');
  var emailError = RxString('');

  final isLoading = false.obs;
  final errorMessage = RxString('');
  final ApiClient _apiClient = ApiClient();

  var isLoadingMap = false.obs;
  var selectedDevice = Rxn<Items>();
  List<Items> allDeviceList = <Items>[].obs;

  @override
  void onInit() {
    getAllDevices();
    super.onInit();
  }

  // Select/Deselect devices
  void selectAllDevices() {
    selectedDevices.value = [];

    for (var element in allDeviceList) {
      selectedDevices.value.add(element);
    }
  }

  void deselectAllDevices() {
    selectedDevices.clear();
  }

  void toggleDevice(Items device) {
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

  Future<void> getAllDevices() async {
    isLoadingMap.value = false;
    try {
      final token = await _getValidToken();
      print("Login token vehicle info ::: $token");

      final response = await _apiClient.getDevices("en", token);
      allDeviceList = <Items>[].obs;
      response.forEach(
        (element) {
          if (element.items != null) {
            allDeviceList.addAll(element.items!);
          }
        },
      );

      selectedDevice.value = allDeviceList.first;
      isLoadingMap.value = true;
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
      isLoadingMap.value = true;
    } on TimeoutException {
      SnackBarHelper.showSnackbar(title: 'Timeout', message: 'Request took too long');
      isLoadingMap.value = true;
    } catch (e) {
      _handleError(e);
      isLoadingMap.value = true;
    } finally {
      isLoadingMap.value = true;
    }
  }

  void _setLoadingState(bool loading) {
    isLoading.value = loading;
    if (loading) errorMessage.value = '';
  }

  // Helper methods
  Future<String> _getValidToken() async {
    final token = SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }

  void _handleError(dynamic error) {
    errorMessage.value = error.toString();
    SnackBarHelper.showSnackbar(title: 'Error', message: error.toString());
  }

  void saveAlert() {
    if (validate()) {
      Get.snackbar("Success", "Alert saved successfully!", snackPosition: SnackPosition.BOTTOM);
    }
  }
}
