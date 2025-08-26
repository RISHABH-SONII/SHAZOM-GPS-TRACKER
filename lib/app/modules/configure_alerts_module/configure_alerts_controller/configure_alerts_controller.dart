import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConfigureAlertsController extends GetxController {
  // Text controllers
  final searchController = TextEditingController();
  final searchmainController = TextEditingController();
  RxBool isSearch = false.obs;
  var vehicleNumber = [
    "TN37BR5099",
    "TN37BR5099",
    "TN37BR5099",
    "MH12RK8741",
    "BR09GB6140",
    "UP66V2733 TIAGO",
    "Truck",
    "Lec 6921",
    "LEE 3804",
    "MP17G2865",
    "5612",
    "68080",
    "KL45Q8460",
  ].obs;
  var configureAlertsList = [].obs;
  var filteredList = <String>[].obs;

  loadVehicleNumber() {
    searchmainController.text = "1N37Br5099";
    isSearch.value = false;
  }

  //search method
  void search(String value) {
    print(">>>>>>>>>>>>>$value");
    isSearch.value = true;
    filteredList.assignAll(
      vehicleNumber.where(
        (element) => element.toLowerCase().contains(value.toLowerCase()),
      ),
    );
  }

  @override
  void onInit() {
    loadVehicleNumber();
    super.onInit();
  }
}
