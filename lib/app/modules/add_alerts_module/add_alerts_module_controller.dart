import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data_models/vehicleList/vehicle_response_model.dart';
import '../../networking/api_client.dart';
import '../../utils/SharedPrefHelper.dart';
import '../../utils/snackBar.dart';

class AddAlertsModuleController extends GetxController {
  ApiClient apiClient = ApiClient();
  // Required fields
  final nameController = TextEditingController();
  final typeController = TextEditingController();
  final durationController = TextEditingController();

  // Devices
  final RxList<Items> availableDevices = <Items>[].obs;
  final RxList<Items> filteredDevices = <Items>[].obs;
  final RxList<Items> selectedDevices = <Items>[].obs;
  final TextEditingController deviceSearchController = TextEditingController();

  // Optional notifications
  final emailEnabled = false.obs;
  final pushEnabled = true.obs;
  final soundNotification = true.obs;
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
  final durationError = ''.obs;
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
    'distance_tolerance',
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
    durationController.dispose();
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

    if ((selectedType.value ?? '').trim().isEmpty) {
      typeError.value = 'Type is required';
      ok = false;
    } else {
      typeError.value = '';
    }

    if (selectedType.value != null) {
      if (durationController.text.trim().isEmpty) {
        durationError.value = 'Duration is required';
        ok = false;
      } else {
        final duration = int.tryParse(durationController.text.trim());
        if (duration == null || duration <= 0) {
          durationError.value = 'Duration must be a positive number';
          ok = false;
        } else {
          durationError.value = '';
        }
      }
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

  Map<String, dynamic> _buildRequest() {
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
      'active': 1,
      'name': nameController.text.trim(),
      'type': selectedType.value ?? '',
      'devices': deviceIds,
      'notifications': notifications,
    };

    // Add the duration field with the selected type as key
    if (selectedType.value != null &&
        durationController.text.trim().isNotEmpty) {
      final duration = int.tryParse(durationController.text.trim()) ?? 0;
      req[selectedType.value!] = duration;
    }

    return req;
  }

  Future<void> addAlert() async {
    if (!_validate()) return;
    isLoading.value = true;
    try {
      final token = await _getValidToken();
      Map<String, dynamic> req = _buildRequest();
      final res = await apiClient.addAlert('en', token, req);

      // Check HTTP status code first
      final httpStatusCode = res.response.statusCode ?? 0;
      final responseData = res.data;

      if (httpStatusCode >= 200 && httpStatusCode < 300) {
        // HTTP success, now check API response
        if (responseData is Map<String, dynamic>) {
          final apiStatus = responseData['status'];
          if (apiStatus == 1) {
            // API Success response
            SnackBarHelper.showSuccessSnackbar('Alert added successfully!');
            _clearForm();

          } else {
            // API returned error status
            final errorMessage =
                responseData['message'] ?? 'Failed to add alert';
            SnackBarHelper.showErrorSnackbar(errorMessage);
          }
        } else {
          // Unexpected response format but HTTP was OK
          SnackBarHelper.showSuccessSnackbar('Alert added successfully!');
          _clearForm();

        }
      } else {
        // HTTP error
        SnackBarHelper.showErrorSnackbar('HTTP Error: $httpStatusCode');
      }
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

  void _clearForm() {
    // Clear all text controllers
    nameController.clear();
    typeController.clear();
    durationController.clear();
    emailController.clear();
    deviceSearchController.clear();

    // Reset reactive variables
    selectedType.value = null;
    selectedDevices.clear();
    pushEnabled.value = true;
    soundNotification.value = true;
    emailEnabled.value = false;

    // Clear all error messages
    nameError.value = '';
    typeError.value = '';
    durationError.value = '';
    devicesError.value = '';
    emailError.value = '';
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
