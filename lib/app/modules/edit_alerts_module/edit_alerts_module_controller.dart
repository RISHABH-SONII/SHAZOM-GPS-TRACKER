import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data_models/alert_list_model/alert_list_response.dart';
import '../../data_models/vehicleList/vehicle_response_model.dart' as vehicle;
import '../../networking/api_client.dart';
import '../../utils/SharedPrefHelper.dart';
import '../../utils/snackBar.dart';

class EditAlertsModuleController extends GetxController {
  ApiClient apiClient = ApiClient();

  // Alert being edited
  Alerts? originalAlert;

  // Required fields
  final nameController = TextEditingController();
  final typeController = TextEditingController();
  final durationController = TextEditingController();

  // Devices
  final RxList<vehicle.Items> availableDevices = <vehicle.Items>[].obs;
  final RxList<vehicle.Items> filteredDevices = <vehicle.Items>[].obs;
  final RxList<vehicle.Items> selectedDevices = <vehicle.Items>[].obs;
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
  // final isLoading = false.obs;
  final nameError = ''.obs;
  final typeError = ''.obs;
  final durationError = ''.obs;
  final devicesError = ''.obs;
  final emailError = ''.obs;

  // Change tracking
  final hasChanges = false.obs;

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
    _setupChangeListeners();
    _loadAlertData();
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

  /// Load alert data from arguments and pre-fill the form
  void _loadAlertData() {
    final alert = Get.arguments as Alerts?;
    if (alert == null) {
      SnackBarHelper.showErrorSnackbar('No alert data provided');
      Get.back();
      return;
    }

    originalAlert = alert;

    // Pre-fill form with existing data
    nameController.text = alert.name;
    selectedType.value = alert.type;
    typeController.text = alert.type;

    // Since notifications are not part of the model,
    // keep default values (will be set by user if needed)

    // Set duration based on alert type
    _setDurationFromAlert(alert);

    // Pre-select devices - will be handled in _loadDevices()
  }

  /// Set duration field based on alert type and its value
  void _setDurationFromAlert(Alerts alert) {
    final type = alert.type;

    // Try to get duration value from the alert based on its type
    int? durationValue;

    switch (type) {
      case 'ignition_duration':
        durationValue = alert.ignitionDuration;
        break;
      // Add other duration types as needed based on your Alert model structure
      default:
        // For other types, check if there's a field with the same name
        durationValue = null;
    }

    if (durationValue != null && durationValue > 0) {
      durationController.text = durationValue.toString();
    }
  }

  /// Setup listeners to detect changes
  void _setupChangeListeners() {
    // Listen to text field changes
    nameController.addListener(_checkForChanges);
    typeController.addListener(_checkForChanges);
    durationController.addListener(_checkForChanges);
    emailController.addListener(_checkForChanges);

    // Listen to reactive variable changes
    selectedType.listen((_) => _checkForChanges());
    selectedDevices.listen((_) => _checkForChanges());
    emailEnabled.listen((_) => _checkForChanges());
    pushEnabled.listen((_) => _checkForChanges());
    soundNotification.listen((_) => _checkForChanges());
  }

  /// Check if any changes have been made
  void _checkForChanges() {
    if (originalAlert == null) {
      hasChanges.value = false;
      return;
    }

    // Check name change
    if (nameController.text.trim() != originalAlert!.name) {
      hasChanges.value = true;
      return;
    }

    // Check type change
    if (selectedType.value != originalAlert!.type) {
      hasChanges.value = true;
      return;
    }

    // Check device selection changes
    final originalDeviceIds = originalAlert!.devices.toSet();
    final currentDeviceIds = selectedDevices.map((d) => d.id ?? 0).toSet();
    if (!originalDeviceIds.containsAll(currentDeviceIds) ||
        !currentDeviceIds.containsAll(originalDeviceIds)) {
      hasChanges.value = true;
      return;
    }

    // Check notification changes
    if (_hasNotificationChanges()) {
      hasChanges.value = true;
      return;
    }

    // Check duration changes
    if (_hasDurationChanges()) {
      hasChanges.value = true;
      return;
    }

    hasChanges.value = false;
  }

  /// Check if notifications have changed
  /// Since notifications are not stored in the alert model,
  /// we consider any notification setting as a change
  bool _hasNotificationChanges() {
    // If any notification is enabled, consider it a change
    return emailEnabled.value || !soundNotification.value || !pushEnabled.value;
  }

  /// Check if duration has changed
  bool _hasDurationChanges() {
    final currentDuration = int.tryParse(durationController.text.trim()) ?? 0;

    switch (originalAlert!.type) {
      case 'ignition_duration':
        return currentDuration != originalAlert!.ignitionDuration;
      // Add other duration types as needed
      default:
        return false;
    }
  }

  Future<void> _loadDevices() async {
    try {
      BotToast.showLoading();
      final token = await _getValidToken();
      final responses = await apiClient.getDevices('en', token);
      BotToast.closeAllLoading();
      availableDevices.clear();
      for (final r in responses) {
        if (r.items != null) availableDevices.addAll(r.items!);
      }
      filteredDevices.assignAll(availableDevices);

      // Pre-select devices if we have original alert data
      if (originalAlert != null) {
        _preselectDevices();
      }
    } on DioException catch (e) {
      _handleDioError(e);
    } catch (e) {
      BotToast.closeAllLoading();

      SnackBarHelper.showErrorSnackbar(e.toString());
    } finally {
      BotToast.closeAllLoading();

    }
  }

  /// Pre-select devices based on original alert
  void _preselectDevices() {
    if (originalAlert == null) return;

    selectedDevices.clear();
    for (final deviceId in originalAlert!.devices) {
      final device = availableDevices.firstWhereOrNull((d) => d.id == deviceId);
      if (device != null) {
        selectedDevices.add(device);
      }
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

  void toggleDevice(vehicle.Items device) {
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
      'id': originalAlert!.id, // Include alert ID for edit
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

  Future<void> editAlert() async {
    if (!_validate()) return;
    if (!hasChanges.value) {
      SnackBarHelper.showErrorSnackbar('No changes detected');
      return;
    }

    BotToast.showLoading();

    try {
      final token = await _getValidToken();
      Map<String, dynamic> req = _buildRequest();
      final res = await apiClient.editAlert('en', token, req);
      BotToast.closeAllLoading();

      // Check HTTP status code first
      final httpStatusCode = res.response.statusCode ?? 0;
      final responseData = res.data;

      if (httpStatusCode >= 200 && httpStatusCode < 300) {
        // HTTP success, now check API response
        if (responseData is Map<String, dynamic>) {
          final apiStatus = responseData['status'];
          if (apiStatus == 1) {
            // API Success response
            SnackBarHelper.showSuccessSnackbar('Alert updated successfully!');
          } else {
            // API returned error status
            final errorMessage =
                responseData['message'] ?? 'Failed to update alert';
            SnackBarHelper.showErrorSnackbar(errorMessage);
          }
        } else {
          // Unexpected response format but HTTP was OK
          SnackBarHelper.showSuccessSnackbar('Alert updated successfully!');
        }
      } else {
        BotToast.closeAllLoading();

        // HTTP error
        SnackBarHelper.showErrorSnackbar('HTTP Error: $httpStatusCode');
      }
    } on DioException catch (e) {
      _handleDioError(e);
    } on TimeoutException {
      SnackBarHelper.showErrorSnackbar('Request timed out. Please try again');
    } catch (e) {
      BotToast.closeAllLoading();
      SnackBarHelper.showErrorSnackbar(e.toString());
    } finally {
      BotToast.closeAllLoading();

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
