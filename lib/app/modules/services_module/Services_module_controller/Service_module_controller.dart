import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ServicesModuleController extends GetxController {
  // Observable list of services
  var serviceList = <ServiceModel>[].obs;

  // Loading indicator
  var isLoading = false.obs;

  // Text controllers for bottom sheet inputs
  var nameController = TextEditingController();
  var detailsController = TextEditingController();

  // Error messages for validation
  var nameError = RxnString();
  var detailsError = RxnString();

  /// Load service details into controllers for editing
  void serviceDetails(ServiceModel service) {
    nameController.text = service.name ?? '';
    detailsController.text = service.details ?? '';
  }

  /// Clear input fields and errors
  void clearServiceData() {
    nameController.clear();
    detailsController.clear();
    nameError.value = null;
    detailsError.value = null;
  }

  /// Add a new service or update existing one
  void addService(String name, String details) {
    // Validation
    if (name.isEmpty) {
      nameError.value = "Name is required";
      return;
    }

    // Create new service
    final newService = ServiceModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      details: details,
      createdAt: DateTime.now(),
    );

    // Add to list
    serviceList.add(newService);

    // Clear input fields
    clearServiceData();

    // Close bottom sheet
    Get.back();
  }

  /// Remove service by ID
  void removeService(String id) {
    serviceList.removeWhere((service) => service.id == id);
  }
}

/// Service model class
class ServiceModel {
  String? id;
  String? name;
  String? details;
  DateTime? createdAt;

  ServiceModel({this.id, this.name, this.details, this.createdAt});
}
