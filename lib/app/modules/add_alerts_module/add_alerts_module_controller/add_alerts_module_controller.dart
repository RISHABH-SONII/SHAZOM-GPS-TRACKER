import 'dart:async';
import 'dart:convert';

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

  //vehicleSelection DropDown Properties
  final RxList<Items> selectedVehicles = <Items>[].obs;
  final RxList<Items> availableVehicles = <Items>[].obs;
  final RxList<Items> filteredVehicles = <Items>[].obs;
  final TextEditingController vehicleSearchController = TextEditingController();

  // Add this method to filter vehicles
  void filterVehicles(String query) {
    if (query.isEmpty) {
      filteredVehicles.assignAll(availableVehicles);
    } else {
      filteredVehicles.assignAll(availableVehicles.where((vehicle) =>
      vehicle.name?.toLowerCase().contains(query.toLowerCase()) ?? false));
    }
  }

  @override
  void onInit() {
    getAllDevices();
    super.onInit();
  }

  @override
  void onClose() {
    // Dispose all controllers
    nameController.dispose();
    emailController.dispose();
    vehicleSearchController.dispose();

    // Clear all lists
    availableVehicles.clear();
    selectedVehicles.clear();
    filteredVehicles.clear();

    // Reset error messages
    nameError.value = '';
    deviceError.value = '';
    emailError.value = '';
    errorMessage.value = '';

    super.onClose();
  }

  // @override
  // void onClose() {
  //   // TODO: implement onClose
  //   super.onClose();
  //   availableVehicles.clear();
  //   selectedVehicles.clear();
  //   nameController.clear();
  //   emailController.clear();
  //   vehicleSearchController.clear();
  //   filteredVehicles.clear();
  //   nameError.value = '';
  //   deviceError.value = '';
  //   emailError.value = '';
  //   errorMessage.value = '';
  // }

  // Select/Deselect devices
  void selectAllDevices() {
    selectedVehicles.value = [];

    for (var element in availableVehicles) {
      selectedVehicles.add(element);
    }
  }

  void deselectAllDevices() {
    selectedVehicles.clear();
  }

  void toggleDevice(Items device) {
    if (selectedVehicles.contains(device)) {
      selectedVehicles.remove(device);
    } else {
      selectedVehicles.add(device);
    }
  }

  // Validate all fields
  bool validate() {
    bool isValid = true;

    if (nameController.text
        .trim()
        .isEmpty) {
      nameError.value = "Name is required";
      isValid = false;
    } else {
      nameError.value = '';
    }

    if (selectedVehicles.isEmpty) {
      deviceError.value = "Select at least one device";
      isValid = false;
    } else {
      deviceError.value = '';
    }

    if (emailController.text
        .trim()
        .isNotEmpty) {
      String emailText = emailController.text.trim();
      if (emailText.isEmpty) {
        emailError.value = "Email required when email notification is enabled";
        isValid = false;
      } else {
        List<String> emails =
        emailText.split(";"); // Use comma instead of semicolon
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

    // if (emailController.text.trim().isNotEmpty) {
    //   String emailText = emailController.text.trim();
    //   print("Email Text under validation logic ::::: ${emailController.text.trim()}");
    //   if (emailText.isEmpty) {
    //     emailError.value = "Email required";
    //     isValid = false;
    //   } else {
    //     List<String> emails = emailText.split(";");
    //     for (var e in emails) {
    //       if (!GetUtils.isEmail(e.trim())) {
    //         emailError.value = "Invalid email: $e";
    //         isValid = false;
    //         break;
    //       }
    //     }
    //   }
    // } else {
    //   emailError.value = '';
    // }

    return isValid;
  }

  Future<void> getAllDevices() async {
    try {
      _setLoadingState(true);
      final token = await _getValidToken();
      print("Login token vehicle info ::: $token");

      final response = await _apiClient.getDevices("en", token);
      availableVehicles.clear();

      response.forEach(
            (element) {
          if (element.items != null) {
            availableVehicles.addAll(element.items!);
          }
        },
      );

      // Initialize filtered vehicles
      filteredVehicles.assignAll(availableVehicles);

      _setLoadingState(false);
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
      _setLoadingState(false);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(
          title: 'Timeout', message: 'Request took too long');
      _setLoadingState(false);
    } catch (e) {
      _handleError(e);
      _setLoadingState(false);
    } finally {
      _setLoadingState(false);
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


  void saveAlert() async {
    try {
      if (!validate()) return;

      final token = SharedPrefHelper.getToken();
      if (token == null || token.isEmpty) return;

      final List<int> selectedDevices = selectedVehicles
          .map((v) => v.id ?? 0)
          .toList();

      final requestBody = getRequestBody(nameController.text, emailController.text.trim(), selectedDevices);
      final response = await _apiClient.addAlert("en", token, requestBody);

      if(response.data.status == 1){

      }
      // Log response
      print("Status: ${response.response.statusCode}");
      print("Body: ${response.data}");
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(
          title: 'Timeout', message: 'Request took too long');
    } catch (e) {
      _handleError(e);
    } finally {
      _setLoadingState(false);
    }
  }

  void _handleError(dynamic error) {
    errorMessage.value = error.toString();
    SnackBarHelper.showSnackbar(title: 'Error', message: error.toString());
  }

  Map<String, dynamic> getRequestBody(String name, String email,
      List<int> selectedDevices) {
    return
      {
        "active": 1,
        "type": "ignition_duration",
        "name": name,
        "schedules": {
          "monday": ["08:00", "08:15", "08:30"],
          "tuesday": ["09:00", "09:15"]
        },
        "notifications": {
          "color": {
            "active": 1,
            "input": "#FF0000"
          },
          "silent": {
            "active": 0,
            "input": 0
          },
          "sound": {
            "active": 1,
            "input": "alert.mp3"
          },
          "popup": {
            "active": 0,
            "input": ""
          },
          "push": {
            "active": 1
          },
          "email": {
            "active": 1,
            "input": email
          },
          "webhook": {
            "active": 1,
            "input": "https://yourdomain.com/webhook"
          }
        },
        "command": {
          "active": 0,
          "type": ""
        },
        "data": "",
        "zone": 0,
        "zones": [],
        "devices": selectedDevices,
        "drivers": [],
        "events_custom": [],
        "geofences": [],
        "pois": [],
        "ignition_duration": 15,
        "overspeed": 0,
        "stop_duration": 0,
        "idle_duration": 0,
        "offline_duration": 0,
        "move_duration": 1,
        "min_parking_duration": 1,
        "distance": 0,
        "distance_tolerance": 0
      };
  }
}
