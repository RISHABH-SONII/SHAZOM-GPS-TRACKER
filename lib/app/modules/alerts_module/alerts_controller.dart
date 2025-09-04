import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/data_models/alert_list_model/alert_list_model.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

class ConfigureAlertsController extends GetxController {
  final ApiClient _apiClient = ApiClient();
  final isLoading = false.obs;
  final alertResponse = Rxn<AlertResponse>();

  @override
  void onInit() {
    super.onInit();
    loadAlerts();
  }

  Future<void> loadAlerts() async {
    try {
      isLoading.value = true;

      final token = SharedPrefHelper.getToken();
      if (token == null || token.isEmpty) return;

      final response = await _apiClient.getAlertsList("en", token);

      if (response.status != 1) {
        SnackBarHelper.showSnackbar(
            title: "Failed", message: "Failed to load alerts");
      }

      alertResponse.value = response;
    } catch (e) {
      print("error ::: $e");
      SnackBarHelper.showSnackbar(
          title: "Error", message: "Failed to fetch history");
      alertResponse.value = null;
    } finally {
      isLoading.value = false;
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
//   print(">>>>>>>>>>>>>$value");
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

