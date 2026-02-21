import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data_models/raise_ticket_model/ticket_type.dart';
import '../../../data_models/raise_ticket_model/vehicle_model.dart';
import '../../../theme/app_colors.dart';

class RaiseTicketController extends GetxController {
  // Form key for validation
  final formKey = GlobalKey<FormState>();

  // Text Controllers
  final messageController = TextEditingController();

  // Observable variables
  var selectedVehicles = <Vehicle>[].obs;
  var selectedVehiclesAll = ''.obs;
  var selectedTicketType = Rxn<TicketType>();
  var selectedImage = Rxn<File>();
  var isLoading = false.obs;

  // Sample data - replace with your API data
  final List<Vehicle> availableVehicles = [
    Vehicle(id: '1', number: 'TN37BR5099', type: '', location: ''),
    Vehicle(id: '2', number: 'MH12RK8741', type: '', location: ''),
    Vehicle(id: '3', number: 'BR09GB6140', type: '', location: ''),
    Vehicle(id: '4', number: 'UP66V2733', type: 'TIAGO', location: ''),
    Vehicle(id: '5', number: 'Truck', type: '', location: ''),
    Vehicle(id: '6', number: 'Lec', type: '', location: '6921'),
    Vehicle(id: '7', number: 'LEE3804', type: '', location: ''),
    Vehicle(id: '8', number: 'MP17G2865', type: '', location: ''),
    Vehicle(id: '9', number: '5612', type: '', location: ''),
    Vehicle(id: '10', number: '68080', type: '', location: ''),
    Vehicle(id: '11', number: 'KL45Q8460', type: '', location: ''),
  ];

  final List<TicketType> ticketTypes = [
    TicketType(id: '1', name: 'Device offline'),
    TicketType(id: '2', name: 'GPS not working'),
    TicketType(id: '3', name: 'Speed alert issue'),
    TicketType(id: '4', name: 'Route deviation'),
    TicketType(id: '5', name: 'Panic button'),
    TicketType(id: '6', name: 'Other'),
  ];

  // Validation methods
  String? validateVehicleSelection() {
    if (selectedVehicles.isEmpty) {
      return 'Please select at least one vehicle';
    }
    return null;
  }

  String? validateTicketType() {
    if (selectedTicketType.value == null) {
      return 'Please select ticket type';
    }
    return null;
  }

  String? validateMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter message';
    }
    if (value.trim().length < 10) {
      return 'Message should be at least 10 characters';
    }
    return null;
  }

  // Search controller for vehicle dialog
  final searchController = TextEditingController();
  var filteredVehicles = <Vehicle>[].obs;

  @override
  void onInit() {
    super.onInit();
    filteredVehicles.value = availableVehicles;
  }

  // Filter vehicles based on search
  void filterVehicles(String query) {
    if (query.isEmpty) {
      filteredVehicles.value = availableVehicles;
    } else {
      filteredVehicles.value = availableVehicles.where((vehicle) {
        return vehicle.displayText.toLowerCase().contains(query.toLowerCase()) || vehicle.number.toLowerCase().contains(query.toLowerCase()) || vehicle.type.toLowerCase().contains(query.toLowerCase()) || vehicle.location.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
  }

  // Multi-select vehicle dialog
  void showVehicleSelectionDialog() {
    var tempSelectedVehicles = <Vehicle>[...selectedVehicles];
    searchController.clear();
    filteredVehicles.value = availableVehicles;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 60),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              // Header with back arrow and clear all
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // GestureDetector(
                    //   onTap: () => Get.back(),
                    //   child: const Icon(
                    //     Icons.arrow_back_ios,
                    //     color: Colors.red,
                    //     size: 24,
                    //   ),
                    // ),
                    GestureDetector(
                      onTap: () {
                        tempSelectedVehicles.clear();
                        Get.forceAppUpdate();
                      },
                      child: const Text(
                        'Clear All',
                        style: TextStyle(
                          color: ApplicationColors.lightRed,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Search Field
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: ApplicationColors.lightRed, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: filterVehicles,
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Vehicle List
              Expanded(
                child: Obx(() => ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filteredVehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle = filteredVehicles[index];
                        final isSelected = tempSelectedVehicles.any((v) => v.id == vehicle.id);

                        return GestureDetector(
                          onTap: () {
                            if (isSelected) {
                              tempSelectedVehicles.removeWhere((v) => v.id == vehicle.id);
                            } else {
                              tempSelectedVehicles.add(vehicle);
                            }
                            Get.forceAppUpdate();
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected ? ApplicationColors.lightRed : Colors.grey[600]!,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                    color: isSelected ? ApplicationColors.lightRed : Colors.transparent,
                                  ),
                                  child: isSelected ? const SizedBox.shrink() : null,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    vehicle.displayText,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )),
              ),

              // Bottom Action Buttons
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () => Get.back(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ApplicationColors.lightRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'CANCEL',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () {
                            selectedVehiclesAll.value = '';
                            selectedVehicles.value = tempSelectedVehicles;
                            for (var element in tempSelectedVehicles) {
                              selectedVehiclesAll.value = "${selectedVehiclesAll + element.number},";
                            }

                            Get.back();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ApplicationColors.lightRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Apply',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Show ticket type selection
  void showTicketTypeDialog() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Ticket Type',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListView.builder(
              shrinkWrap: true,
              itemCount: ticketTypes.length,
              itemBuilder: (context, index) {
                final ticketType = ticketTypes[index];
                return ListTile(
                  title: Text(ticketType.name),
                  onTap: () {
                    selectedTicketType.value = ticketType;
                    Get.back();
                  },
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Image picker - Single image selection
  Future<void> pickImage(bool type) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: type ? ImageSource.gallery : ImageSource.camera);

    if (image != null) {
      selectedImage.value = File(image.path);
    }
  }
  //
  // // Remove image
  // void removeImage(int index) {
  //   selectedImages.removeAt(index);
  // }

  // Submit form
  Future<void> submitTicket() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    // Custom validations
    String? vehicleError = validateVehicleSelection();
    String? ticketTypeError = validateTicketType();

    if (vehicleError != null) {
      Get.snackbar('Validation Error', vehicleError, backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    if (ticketTypeError != null) {
      Get.snackbar('Validation Error', ticketTypeError, backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isLoading.value = true;

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Create ticket data
      Map<String, dynamic> ticketData = {
        'vehicles': selectedVehicles.map((v) => v.id).toList(),
        'ticket_type': selectedTicketType.value!.id,
        'message': messageController.text.trim(),
        'images_count': selectedImage,
      };

      debugPrint('Ticket Data: $ticketData');

      // Show success message
      Get.snackbar(
        'Success',
        'Ticket raised successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      // Reset form
      resetForm();

      // Navigate back or to tickets list
      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to raise ticket: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Reset form
  void resetForm() {
    selectedVehicles.clear();
    selectedTicketType.value = null;
    messageController.clear();
    // selectedImages.clear();
  }

  @override
  void onClose() {
    messageController.dispose();
    searchController.dispose();
    super.onClose();
  }
}
