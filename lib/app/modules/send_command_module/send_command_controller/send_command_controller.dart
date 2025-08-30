import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data_models/send_command_data_model/send_command_data_model.dart';
import '../../../networking/api_client.dart';
import '../../../networking/dio_interceptor.dart';
import '../../../utils/SharedPrefHelper.dart';
import '../../../utils/snackBar.dart';

class SendCommandController extends GetxController {
  var selectedTab = 0.obs;
  Rx<DevicesGprs> selectedDevice = DevicesGprs(id: -1, value: "Select Device").obs;
  // var selectedCommandType = 'Custom command'.obs;
  Rx<Commands> selectedCommandType = Commands(title: '', id: "-1", value: "Select Command").obs;
  Rx<SmsTemplates> selectedcommandSMSTypes = SmsTemplates(id: 0, message: '', title: '').obs;
  var messageText = ''.obs;
  var isLoading = false.obs;
  var isLoadingFetching = false.obs;
  final errorMessage = ''.obs;
  TextEditingController messege = TextEditingController();
  // Available options
  // final List<String> devices = ['BBOX 2', 'BBOX 3', 'BBOX 4', 'Device A', 'Device B'];
  List<DevicesGprs> devices = [];
  List<DevicesSms> devicesSms = [];

  final List<Commands> commandTypes = [];
  final List<SmsTemplates> commandSMSTypes = [];

  final ApiClient _apiClient = ApiClient();

  @override
  void onInit() {
    super.onInit();
    // final args = Get.arguments;
    sendCommandData();
  }

  void changeTab(int index) {
    selectedDevice.value = devices.first;
    selectedCommandType.value = commandTypes.first;
    selectedcommandSMSTypes.value = commandSMSTypes.first;
    selectedTab.value = index;
  }

  void selectDevice(DevicesGprs device) {
    selectedDevice.value = device;
  }

  void selectCommandType(Commands type) {
    selectedCommandType.value = type;
  }

  void selectSMSType(SmsTemplates type) {
    selectedcommandSMSTypes.value = type;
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
    final token = await _getValidToken();
    try {
      if (selectedTab.value == 0) {
        print(selectedDevice.value.id);
        print(selectedCommandType.value.id);
        print(messageText.value);

        final requestBody = {
          'device_id': "${selectedDevice.value.id}",
          'type': "${selectedCommandType.value.id}",
          'message': messageText.value.trim(),
        };

        final response = await _apiClient.sendGPRSCommand("en", token, requestBody);
        print(">>>>>>>>>>>>>>>${response}");
        if (response['status'] == 0) {
          Get.snackbar(
            '${response['error']}',
            '',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
          );
        } else {
          Get.snackbar(
            '${response['message']}',
            '',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
          );
        }
      } else {
        final requestBody = {
          'message': messageText.value.trim(),
          'device_id': "${selectedDevice.value.id}",
        };
        final response = await _apiClient.sendSMSCommand("en", token, requestBody);
        print(">>>>>>>>>>>>>>>${response}");
        print(selectedDevice.value.id);
        print(selectedCommandType.value.id);
        print(messageText.value);
        if (response['status'] == 0) {
          Get.snackbar(
            '${response['error']}',
            '',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
          );
        } else {
          Get.snackbar(
            '${response['message']}',
            '',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
          );
        }
      }

      selectedDevice.value = devices.first;
      selectedCommandType.value = commandTypes.first;
      selectedcommandSMSTypes.value = commandSMSTypes.first;
      messageText.value = '';
      messege.text = '';
    } catch (e) {
      print(e);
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

  Future<void> sendCommandData() async {
    try {
      _setLoadingState(true);
      final token = await _getValidToken();

      final response = await _apiClient.sendCommandData(
        "en",
        token,
      );
      devices.clear();
      devicesSms.clear();
      devices.clear();
      commandTypes.clear();
      commandSMSTypes.clear();
      // Add placeholder at the top
      // devices.add(DevicesGprs(id: -1, value: "Select Device"));
      // devicesSms.add(DevicesSms(id: -1, value: "Select Device"));
      // commandTypes.add(Commands(title: '', id: "-1", value: "Select Command"));
      // Add API devices
      response.devicesSms?.forEach(
        (element) {
          devicesSms.add(element);
        },
      );
      response.devicesGprs?.forEach(
        (element) {
          devices.add(element);
        },
      );
      response.commands?.forEach(
        (element) {
          commandTypes.add(element);
        },
      );
      response.smsTemplates?.forEach(
        (element) {
          commandSMSTypes.add(element);
        },
      );

      // Ensure selectedDevice is reset
      selectedDevice.value = devices.first;
      selectedCommandType.value = commandTypes.first;
      selectedcommandSMSTypes.value = commandSMSTypes.first;
      isLoadingFetching.value = true;
      print(response);
    } on DioException catch (e) {
      isLoadingFetching.value = false;
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(title: 'Timeout', message: 'Request took too long');
    } catch (e) {
      isLoadingFetching.value = false;
      _handleError(e);
    } finally {
      _setLoadingState(false);
    }
  }

  void _setLoadingState(bool loading) {
    isLoading.value = loading;
    if (loading) errorMessage.value = '';
  }

  Future<String> _getValidToken() async {
    final token = await SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }

  void _handleError(dynamic error) {
    errorMessage.value = error.toString();
    SnackBarHelper.showSnackbar(title: 'Error', message: error.toString());
  }
}
