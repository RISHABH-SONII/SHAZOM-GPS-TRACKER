import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bot_toast/bot_toast.dart';

import '../../../data_models/send_command_data_model/send_command_data_model.dart';
import '../../../networking/api_client.dart';
import '../../../networking/dio_interceptor.dart';
import '../../../utils/SharedPrefHelper.dart';

class SendCommandController extends GetxController {
  var selectedTab = 0.obs;
  Rx<DevicesGprs> selectedDevice = DevicesGprs(id: -1, value: "Select Device").obs;
  Rx<Commands> selectedCommandType = Commands(title: '', id: "-1", value: "Select Command").obs;
  Rx<SmsTemplates> selectedcommandSMSTypes = SmsTemplates(id: 0, message: '', title: '').obs;
  var messageText = ''.obs;
  var isLoading = false.obs;
  var isLoadingFetching = false.obs;
  final errorMessage = ''.obs;
  TextEditingController messege = TextEditingController();

  List<DevicesGprs> devices = [];
  List<DevicesSms> devicesSms = [];
  final List<Commands> commandTypes = [];
  final List<SmsTemplates> commandSMSTypes = [];
  final ApiClient _apiClient = ApiClient();

  @override
  void onInit() {
    super.onInit();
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
      BotToast.showText(
        text: "Please enter a message",
        contentColor: Colors.red,
        textStyle: const TextStyle(color: Colors.white),
      );
      return;
    }

    isLoading.value = true;
    final token = await _getValidToken();
    try {
      if (selectedTab.value == 0) {
        final requestBody = {
          'device_id': "${selectedDevice.value.id}",
          'type': "${selectedCommandType.value.id}",
          'message': messageText.value.trim(),
        };

        final response = await _apiClient.sendGPRSCommand("en", token, requestBody);

        if (response['status'] == 0) {
          BotToast.showText(
            text: "${response['error']}",
            contentColor: Colors.red,
            textStyle: const TextStyle(color: Colors.white),
          );
        } else {
          BotToast.showText(
            text: "${response['message']}",
            contentColor: Colors.green,
            textStyle: const TextStyle(color: Colors.white),
          );
        }
      } else {
        final requestBody = {
          'message': messageText.value.trim(),
          'device_id': "${selectedDevice.value.id}",
        };
        final response = await _apiClient.sendSMSCommand("en", token, requestBody);

        if (response['status'] == 0) {
          BotToast.showText(
            text: "${response['error']}",
            contentColor: Colors.red,
            textStyle: const TextStyle(color: Colors.white),
          );
        } else {
          BotToast.showText(
            text: "${response['message']}",
            contentColor: Colors.green,
            textStyle: const TextStyle(color: Colors.white),
          );
        }
      }

      selectedDevice.value = devices.first;
      selectedCommandType.value = commandTypes.first;
      selectedcommandSMSTypes.value = commandSMSTypes.first;
      messageText.value = '';
      messege.text = '';
    } catch (e) {
      BotToast.showText(
        text: "Failed to send command: $e",
        contentColor: Colors.red,
        textStyle: const TextStyle(color: Colors.white),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendCommandData() async {
    try {
      _setLoadingState(true);
      final token = await _getValidToken();

      final response = await _apiClient.sendCommandData("en", token);

      devices.clear();
      devicesSms.clear();
      commandTypes.clear();
      commandSMSTypes.clear();

      response.devicesSms?.forEach((element) {
        devicesSms.add(element);
      });
      response.devicesGprs?.forEach((element) {
        devices.add(element);
      });
      response.commands?.forEach((element) {
        commandTypes.add(element);
      });
      response.smsTemplates?.forEach((element) {
        commandSMSTypes.add(element);
      });

      selectedDevice.value = devices.first;
      selectedCommandType.value = commandTypes.first;
      selectedcommandSMSTypes.value = commandSMSTypes.first;
      isLoadingFetching.value = true;
    } on DioException catch (e) {
      isLoadingFetching.value = false;
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
    } on TimeoutException {
      BotToast.showText(
        text: 'Request took too long',
        contentColor: Colors.orange,
        textStyle: const TextStyle(color: Colors.white),
      );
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
    BotToast.showText(
      text: error.toString(),
      contentColor: Colors.red,
      textStyle: const TextStyle(color: Colors.white),
    );
  }
}
