import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data_models/add_alert_model/add_alert_response.dart';
import '../../data_models/vehicleList/vehicle_response_model.dart';
import '../../networking/api_client.dart';
import '../../utils/SharedPrefHelper.dart';
import '../../utils/snackBar.dart';

class AddAlertsModuleController extends GetxController {

ApiClient apiClient = ApiClient();
  // Required fields
  final nameController = TextEditingController();
  final typeController = TextEditingController();

  // Devices
  final RxList<Items> availableDevices = <Items>[].obs;
  final RxList<Items> filteredDevices = <Items>[].obs;
  final RxList<Items> selectedDevices = <Items>[].obs;
  final TextEditingController deviceSearchController = TextEditingController();

  // Optional notifications
  final emailEnabled = false.obs;
  final soundEnabled = false.obs;
  final pushEnabled = false.obs;
  final soundNotification = false.obs;
  final emailController = TextEditingController();

  // Optional integers
  final ignitionDuration = 0.obs;
  final overspeed = 0.obs;
  final stopDuration = 0.obs;
  final idleDuration = 0.obs;
  final offlineDuration = 0.obs;
  final moveDuration = 0.obs;
  final minParkingDuration = 0.obs;
  final distance = 0.obs;
  final distanceTolerance = 0.obs;

  // Schedules (simple key -> list of times)
  final schedules = <String, List<String>>{}.obs;

  // UI state
  final isLoading = false.obs;
  final nameError = ''.obs;
  final typeError = ''.obs;
  final devicesError = ''.obs;
  final emailError = ''.obs;

  // Alert types (could be fetched from /get_alerts_attributes)
  final List<String> alertTypes = const [
    'ignition_duration',
    'overspeed',
    'stop_duration',
    'idle_duration',
    'offline_duration',
    'move_duration',
    'min_parking_duration',
    'distance',
  ];
  final RxnString selectedType = RxnString();

  @override
  void onInit() {
    super.onInit();
    _loadDevices();
  }

  @override
  void onClose() {
    nameController.dispose();
    typeController.dispose();
    emailController.dispose();
    deviceSearchController.dispose();
    super.onClose();
  }

  Future<void> _loadDevices() async {
    try {
      isLoading.value = true;
      final token = await _getValidToken();
      final responses = await apiClient.getDevices('en', token);
      availableDevices.clear();
      for (final r in responses) {
        if (r.items != null) availableDevices.addAll(r.items!);
      }
      filteredDevices.assignAll(availableDevices);
    } on DioException catch (e) {
      _handleDioError(e);
    } catch (e) {
      SnackBarHelper.showErrorSnackbar(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void filterDevices(String query) {
    if (query.trim().isEmpty) {
      filteredDevices.assignAll(availableDevices);
    } else {
      final lower = query.toLowerCase();
      filteredDevices.assignAll(availableDevices.where(
        (d) => (d.name ?? '').toLowerCase().contains(lower),
      ));
    }
  }

  void toggleDevice(Items device) {
    if (selectedDevices.contains(device)) {
      selectedDevices.remove(device);
    } else {
      selectedDevices.add(device);
    }
  }

  void selectAllDevices() {
    selectedDevices
      ..clear()
      ..addAll(availableDevices);
  }

  void deselectAllDevices() => selectedDevices.clear();

  bool _validate() {
    var ok = true;
    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Name is required';
      ok = false;
    } else {
      nameError.value = '';
    }



    if (selectedDevices.isEmpty) {
      devicesError.value = 'Select at least one device';
      ok = false;
    } else {
      devicesError.value = '';
    }

    if (emailEnabled.isTrue) {
      final text = emailController.text.trim();
      if (text.isEmpty) {
        emailError.value = 'Email required when email notification is enabled';
        ok = false;
      } else {
        final emails = text.split(';');
        for (final e in emails) {
          if (!GetUtils.isEmail(e.trim())) {
            emailError.value = 'Invalid email: ${e.trim()}';
            ok = false;
            break;
          }
        }
      }
    } else {
      emailError.value = '';
    }
    return ok;
  }


  
 Map<String,dynamic> _buildRequest() {
    final deviceIds =
        selectedDevices.map((e) => e.id ?? 0).where((id) => id > 0).toList();
    final Map<String, dynamic> notifications = {};
    notifications['sound'] = {'active': soundNotification.value ? 1 : 0};
    notifications['push'] = {'active': pushEnabled.value ? 1 : 0};
    if (emailEnabled.value) {
      notifications['email'] = {
        'active': 1,
        'input': emailController.text.trim()
      };
    }
    final Map<String, dynamic> req = {
      'active':1,
      'name': nameController.text.trim(),
      'devices': deviceIds,
       'notifications': notifications
    };

    return req;
  }

  Future<void> addAlert() async {
    if (!_validate()) return;
    isLoading.value = true;
    try {
      final token = await _getValidToken();
      Map<String,dynamic> req = _buildRequest();
      final res = await apiClient.addAlert('en', token, req);

      // Try parsing response to our model for convenience
      final parsed = res.data is Map<String, dynamic>
          ? AddAlertResponse.fromJson(res.data as Map<String, dynamic>)
          : null;

      SnackBarHelper.showSuccessSnackbar(
          parsed?.message ?? 'Alert added successfully');
      Get.back(result: parsed?.toJson() ?? res.data);
    } on DioException catch (e) {
      _handleDioError(e);
    } on TimeoutException {
      SnackBarHelper.showErrorSnackbar('Request timed out. Please try again');
    } catch (e) {
      SnackBarHelper.showErrorSnackbar(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _handleDioError(DioException e) {
    if (e.response != null) {
      final code = e.response?.statusCode;
      final data = e.response?.data;
      String? serverMessage;
      if (data is Map && data['message'] is String)
        serverMessage = data['message'];
      if (data is Map && data['error'] is String) serverMessage = data['error'];

      switch (code) {
        case 400:
          SnackBarHelper.showErrorSnackbar(
              serverMessage ?? 'Validation error: check your input');
          break;
        case 401:
          SnackBarHelper.showErrorSnackbar('Unauthorized, check API key');
          break;
        case 500:
          SnackBarHelper.showErrorSnackbar(
              'Server error, please try again later');
          break;
        default:
          SnackBarHelper.showErrorSnackbar(
              serverMessage ?? 'Unexpected error occurred');
      }
      return;
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      SnackBarHelper.showErrorSnackbar('Request timed out, try again');
      return;
    }
    SnackBarHelper.showErrorSnackbar('Network error, check connection');
  }

  Future<String> _getValidToken() async {
    final token = SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }
}
