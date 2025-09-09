import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/components/GroupedVehicleModel/grouped_vehicle_model.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/networking/dio_interceptor.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

class VehicleInfoController extends GetxController {
  final groupedVehicles = <GroupedVehicles>[].obs;
  final originalGroupedVehicles =
      <GroupedVehicles>[].obs; // For search filtering
  final selectedGroupIndex = 0.obs;
  final isLoading = false.obs;
  final errorMessage = RxString('');
  List<Items> allVehicles = [];
  final RefreshController refreshController =
      RefreshController(initialRefresh: false);

  // Search functionality
  final TextEditingController searchController = TextEditingController();
  final RxBool isSearching = false.obs;
  final RxString searchQuery = ''.obs;

  final ApiClient _apiClient = ApiClient();

  @override
  void onInit() async {
    super.onInit();
    groupedVehicles.value = await SharedPrefHelper.getGroupedVehicles();
    loadVehicleData();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void selectGroup(int index) {
    selectedGroupIndex.value = index;
  }

  /// Toggle search mode on/off
  void toggleSearch() {
    if (isSearching.value) {
      // If currently searching, clear and hide
      clearSearch();
      isSearching.value = false;
    } else {
      // If not searching, show search field
      isSearching.value = true;
    }
  }

  /// Clear search and restore original data
  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    // Always restore original data when clearing search
    if (originalGroupedVehicles.isNotEmpty) {
      groupedVehicles.assignAll(originalGroupedVehicles);
      final totalVehicles =
          originalGroupedVehicles.fold(0, (sum, group) => sum + group.count);
      print(
          'VehicleInfoController: Cleared search, restored $totalVehicles vehicles');
    } else {
      print(
          'VehicleInfoController: Clear search failed - no original data available');
    }
  }

  /// Perform local search on vehicles
  void searchVehicles(String query) {
    searchQuery.value = query.trim();
    print('VehicleInfoController: Search query = "${searchQuery.value}"');

    // Store original data for restoration if not already stored
    if (originalGroupedVehicles.isEmpty && groupedVehicles.isNotEmpty) {
      originalGroupedVehicles.assignAll(groupedVehicles);
      print('VehicleInfoController: Stored original data for search');
    }

    if (searchQuery.value.isEmpty) {
      // Restore original data if search is empty
      if (originalGroupedVehicles.isNotEmpty) {
        groupedVehicles.assignAll(originalGroupedVehicles);
        print('VehicleInfoController: Restored original data (empty search)');
      }
      return;
    }

    // Use original data for filtering
    final dataToFilter = originalGroupedVehicles.isNotEmpty
        ? originalGroupedVehicles
        : groupedVehicles;
    print('VehicleInfoController: Filtering ${dataToFilter.length} groups');

    // Filter vehicles in each group
    final filteredGroups = dataToFilter.map((group) {
      final filteredVehicles = group.vehicles.where((vehicle) {
        final lowerQuery = searchQuery.value.toLowerCase();
        final vehicleName = vehicle.name?.toLowerCase() ?? '';
        return vehicleName.contains(lowerQuery);
      }).toList();

      return GroupedVehicles(
        groupName: group.groupName,
        count: filteredVehicles.length,
        vehicles: filteredVehicles,
      );
    }).toList();

    groupedVehicles.assignAll(filteredGroups);

    final totalFiltered =
        filteredGroups.fold(0, (sum, group) => sum + group.count);
    print(
        'VehicleInfoController: Search result: $totalFiltered vehicles found');
  }

  Future<void> loadVehicleData() async {
    try {
      _setLoadingState(true);

      final token = await _getValidToken();
      print("Login token vehicle info ::: $token");

      final response = await _apiClient.getDevices("en", token);

      // final response = await _fetchVehicleData(token);

      _handleApiResponse(response);
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(
          title: 'Timeout', message: 'Request took too long');
    } catch (e) {
      _handleError(e);
    } finally {
      _setLoadingState(false);
    }
  }

  // Helper methods
  Future<String> _getValidToken() async {
    final token = SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }

  void _handleApiResponse(List<dynamic> response) {
    final ungrouped = response.firstWhere(
      (group) => group.title == 'Ungrouped',
      orElse: () => VehicleListResponse(items: []),
    );
    _groupVehicles(ungrouped);
  }

  void _groupVehicles(VehicleListResponse response) {
    if (response.items == null || response.items!.isEmpty) {
      throw 'No vehicles found';
    }

    allVehicles = response.items ?? [];

    // Initialize groups
    final groups = {
      'moving': <Items>[],
      'stopped': <Items>[],
      'offline': <Items>[],
      'engine': <Items>[],
      'blocked': <Items>[],
    };

    for (final vehicle in allVehicles) {
      try {
        switch (vehicle.iconColor?.toLowerCase()) {
          case 'green':
            groups['moving']!.add(vehicle);
            break;
          case 'yellow':
            groups['stopped']!.add(vehicle);
            break;
          case 'red':
            groups['offline']!.add(vehicle);
            break;
          case 'blue':
            groups['engine']!.add(vehicle);
            break;
          case 'black':
            groups['blocked']!.add(vehicle);
            break;
        }
      } catch (e) {
        print('Error processing vehicle ${vehicle.name}: $e');
        throw "Error processing vehicle ${vehicle.name}: $e";
      }
    }

    // Create GroupedVehicles objects
    final result = [
      GroupedVehicles(
        groupName: 'All vehicles',
        count: allVehicles.length,
        vehicles: allVehicles,
      ),
      GroupedVehicles(
        groupName: 'Running',
        count: groups['moving']!.length,
        vehicles: groups['moving']!,
      ),
      GroupedVehicles(
        groupName: 'Idle',
        count: groups['stopped']!.length,
        vehicles: groups['stopped']!,
      ),
      GroupedVehicles(
        groupName: 'Offline',
        count: groups['offline']!.length,
        vehicles: groups['offline']!,
      ),
      GroupedVehicles(
        groupName: 'Engine On',
        count: groups['engine']!.length,
        vehicles: groups['engine']!,
      ),
      GroupedVehicles(
        groupName: 'Blocked',
        count: groups['blocked']!.length,
        vehicles: groups['blocked']!,
      ),
    ];

    groupedVehicles.value = result;
    originalGroupedVehicles
        .assignAll(result); // Store original for search with deep copy
    SharedPrefHelper.saveGroupedVehicles(result);

    // Debug: Print total vehicles loaded
    final totalVehicles = result.fold(0, (sum, group) => sum + group.count);
    print(
        'VehicleInfoController: Loaded $totalVehicles vehicles in ${result.length} groups');
  }

  void _handleError(dynamic error) {
    errorMessage.value = error.toString();
    SnackBarHelper.showSnackbar(title: 'Error', message: error.toString());
  }

  void _setLoadingState(bool loading) {
    isLoading.value = loading;
    if (loading) errorMessage.value = '';
  }

  // Refresh data
  Future<void> refreshData() async {
    await loadVehicleData();
  }
}
