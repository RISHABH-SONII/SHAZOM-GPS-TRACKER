import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/data_models/alert_list_model/alert_list_response.dart'
    show AlertListResponse;
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

class ConfigureAlertsController extends GetxController {
  final ApiClient _apiClient = ApiClient();
  final isLoading = false.obs;
  final alertResponse = Rxn<AlertListResponse>();

  @override
  void onInit() {
    super.onInit();
    loadAlerts();
  }

  Future<void> loadAlerts() async {
    try {

      BotToast.showLoading();
      final token = SharedPrefHelper.getToken();
      if (token == null || token.isEmpty) return;

      final response = await _apiClient.getAlertsList("en", token);
      BotToast.closeAllLoading();
      if (response.status != 1) {
        SnackBarHelper.showSnackbar(
            title: "Failed", message: "Failed to load alerts");
      }

      alertResponse.value = response;
    } catch (e) {
      debugPrint("error ::: $e");
      SnackBarHelper.showSnackbar(
          title: "Error", message: "Failed to fetch history");
      alertResponse.value = null;
    } finally {
      BotToast.closeAllLoading();

    }
  }

  Future<void> deleteAlert(int alertId, String alertName) async {
    // Show confirmation dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirm Delete'),
        content:
            Text('Are you sure you want to delete the alert "$alertName"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final token = SharedPrefHelper.getToken();
      if (token == null || token.isEmpty) return;

      BotToast.showLoading();
      final response = await _apiClient.deleteAlert("en", token, alertId);
      BotToast.closeAllLoading();
      // Check response status
      final httpStatusCode = response.response.statusCode ?? 0;
      final responseData = response.data;

      if (httpStatusCode >= 200 && httpStatusCode < 300) {
        if (responseData is Map<String, dynamic>) {
          final apiStatus = responseData['status'];
          if (apiStatus == 1) {
            SnackBarHelper.showSuccessSnackbar('Alert deleted successfully!');
            // Reload alerts list
            loadAlerts();
          } else {
            final errorMessage =
                responseData['message'] ?? 'Failed to delete alert';
            SnackBarHelper.showErrorSnackbar(errorMessage);
          }
        } else {
          SnackBarHelper.showSuccessSnackbar('Alert deleted successfully!');
          loadAlerts();
        }
      } else {
        SnackBarHelper.showErrorSnackbar('HTTP Error: $httpStatusCode');
      }
    } catch (e) {
      BotToast.closeAllLoading();
      debugPrint("Delete error: $e");
      SnackBarHelper.showErrorSnackbar('Failed to delete alert');
    }
  }
}


// Text controllers
// final searchController = TextEditingController();
// final searchmainController = TextEditingController();
// RxBool isSearch = false.obs;
// var vehicleNumber = [
//   "TN37BR5099",
//   "TN37BR5099",
//   "TN37BR5099",
//   "MH12RK8741",
//   "BR09GB6140",
//   "UP66V2733 TIAGO",
//   "Truck",
//   "Lec 6921",
//   "LEE 3804",
//   "MP17G2865",
//   "5612",
//   "68080",
//   "KL45Q8460",
// ].obs;
// var configureAlertsList = [].obs;
// var filteredList = <String>[].obs;

// loadVehicleNumber() {
//   searchmainController.text = "1N37Br5099";
//   isSearch.value = false;
// }

// //search method
// void search(String value) {
//   debugPrint(">>>>>>>>>>>>>$value");
//   isSearch.value = true;
//   filteredList.assignAll(
//     vehicleNumber.where(
//       (element) => element.toLowerCase().contains(value.toLowerCase()),
//     ),
//   );
// }

// @override
// void onInit() {
//   loadVehicleNumber();
//   super.onInit();
// }

