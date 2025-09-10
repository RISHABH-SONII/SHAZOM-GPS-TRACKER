import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart'
    as vehicle;
import 'package:shazomgps/app/modules/vehicle_info_module/components/GroupedVehicleModel/grouped_vehicle_model.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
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
  List<vehicle.Items> allVehicles = [];
  final RefreshController refreshController =
      RefreshController(initialRefresh: false);

  // Search functionality
  final TextEditingController searchController = TextEditingController();
  final RxBool isSearching = false.obs;
  final RxString searchQuery = ''.obs;

  // Filter functionality
  final RxString selectedFilter = 'All Vehicle'.obs;
  final List<String> filterOptions = [
    'All Vehicle',
    'Running',
    'Idle',
    'Offline',
    'Engine On',
    'Blocked',
    'Clear Filter'
  ];

  // Background refresh timer (simplified approach)
  Timer? _backgroundRefreshTimer;
  bool _isScreenVisible = false;
  int _refreshCount = 0;

  final ApiClient _apiClient = ApiClient();

  @override
  void onInit() async {
    super.onInit();
    groupedVehicles.value = await SharedPrefHelper.getGroupedVehicles();
    loadVehicleData();
    _startBackgroundTimer();
  }

  /// Call this when screen becomes visible/active
  void onScreenVisible() {
    print(
        'VehicleInfoController: Screen became visible - starting background timer');
    _isScreenVisible = true;
    // Restart timer when screen becomes visible again
    if (_backgroundRefreshTimer == null) {
      _startBackgroundTimer();
    }
  }

  /// Call this when screen becomes hidden/inactive
  void onScreenHidden() {
    print(
        'VehicleInfoController: Screen became hidden - stopping background timer');
    _isScreenVisible = false;
    // Stop timer completely when screen is hidden to save resources
    _stopBackgroundTimer();
  }

  /// Manual method to test background refresh (for debugging)
  void testBackgroundRefresh() {
    print('VehicleInfoController: Manual test refresh triggered');
    _performBackgroundRefresh();
  }

  /// Show filter selection dialog
  void toggleFilter() {
    _showFilterDialog();
  }

  /// Show filter selection dialog
  void _showFilterDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.filter_list,
                    color: ApplicationColors.lightRed,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Filter by Device Type',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              // Filter options list
              ...filterOptions
                  .map((filterOption) => Obx(() => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              applyFilter(filterOption);
                              Get.back(); // Close dialog
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: selectedFilter.value == filterOption
                                    ? ApplicationColors.lightRed
                                        .withOpacity(0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: selectedFilter.value == filterOption
                                      ? ApplicationColors.lightRed
                                      : Colors.grey.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _getFilterIcon(filterOption),
                                    color: selectedFilter.value == filterOption
                                        ? ApplicationColors.lightRed
                                        : Colors.grey[600],
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      filterOption,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight:
                                            selectedFilter.value == filterOption
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                        color:
                                            selectedFilter.value == filterOption
                                                ? ApplicationColors.lightRed
                                                : Colors.black87,
                                      ),
                                    ),
                                  ),
                                  if (selectedFilter.value == filterOption)
                                    const Icon(
                                      Icons.check,
                                      color: ApplicationColors.lightRed,
                                      size: 20,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )))
                  .toList(),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  /// Get icon for filter option
  IconData _getFilterIcon(String filterOption) {
    switch (filterOption) {
      case 'All Vehicle':
        return Icons.directions_car;
      case 'Running':
        return Icons.directions_run;
      case 'Idle':
        return Icons.pause_circle;
      case 'Offline':
        return Icons.wifi_off;
      case 'Engine On':
        return Icons.power;
      case 'Blocked':
        return Icons.block;
      case 'Clear Filter':
        return Icons.clear_all;
      default:
        return Icons.filter_list;
    }
  }

  /// Apply filter by device status/type and refresh data from API
  void applyFilter(String filterType) {
    // Handle Clear Filter option
    if (filterType == 'Clear Filter') {
      clearFilter();
      return;
    }

    selectedFilter.value = filterType;
    print('VehicleInfoController: Applying filter = "$filterType"');

    // Show loading indicator
    isLoading.value = true;

    // Refresh data from API with the new filter
    loadVehicleData().then((_) {
      print('VehicleInfoController: Data refreshed with filter applied');
    }).catchError((error) {
      print(
          'VehicleInfoController: Error refreshing data with filter - $error');
    }).whenComplete(() {
      isLoading.value = false;
    });
  }

  /// Apply filter to grouped vehicle data
  List<GroupedVehicles> _applyFilterToGroups(List<GroupedVehicles> groups) {
    print(
        'VehicleInfoController: Applying filter "${selectedFilter.value}" to ${groups.length} groups');

    final filteredGroups = <GroupedVehicles>[];

    for (final group in groups) {
      final filteredVehicles = <vehicle.Items>[];

      for (final vehicleItem in group.vehicles) {
        if (_matchesFilter(vehicleItem, selectedFilter.value)) {
          filteredVehicles.add(vehicleItem);
        }
      }

      // Only add group if it has vehicles after filtering
      if (filteredVehicles.isNotEmpty) {
        final filteredGroup = GroupedVehicles(
          groupName: group.groupName,
          count: filteredVehicles.length,
          vehicles: filteredVehicles,
        );
        filteredGroups.add(filteredGroup);
      }
    }

    print(
        'VehicleInfoController: Filter applied - ${filteredGroups.length} groups remaining');
    return filteredGroups;
  }

  /// Check if vehicle matches the selected filter
  bool _matchesFilter(vehicle.Items vehicleItem, String filterType) {
    switch (filterType) {
      case 'All Vehicle':
        return true; // Show all vehicles
      case 'Running':
        // Vehicle is running if iconColor is green (moving)
        return vehicleItem.iconColor?.toLowerCase() == 'green';
      case 'Idle':
        // Vehicle is idle if iconColor is yellow (stopped but online)
        return vehicleItem.iconColor?.toLowerCase() == 'yellow';
      case 'Offline':
        // Vehicle is offline if iconColor is red
        return vehicleItem.iconColor?.toLowerCase() == 'red';
      case 'Engine On':
        // Vehicle has engine on if iconColor is blue
        return vehicleItem.iconColor?.toLowerCase() == 'blue';
      case 'Blocked':
        // Vehicle is blocked if iconColor is black
        return vehicleItem.iconColor?.toLowerCase() == 'black';
      default:
        return true; // Default to show all
    }
  }

  /// Clear all filters and restore original data
  void clearFilter() {
    selectedFilter.value = 'All Vehicle';
    print('VehicleInfoController: Clearing filter');

    // Show loading indicator
    isLoading.value = true;

    // Refresh data from API without any filter
    loadVehicleData().then((_) {
      print('VehicleInfoController: Data refreshed with filter cleared');
    }).catchError((error) {
      print(
          'VehicleInfoController: Error refreshing data after clearing filter - $error');
    }).whenComplete(() {
      isLoading.value = false;
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    _stopBackgroundTimer();
    super.onClose();
  }

  /// Start background refresh timer
  void _startBackgroundTimer() {
    print(
        'VehicleInfoController: Starting background timer (every 10 seconds)');
    _refreshCount = 0;
    _isScreenVisible = true; // Screen is visible when starting

    _backgroundRefreshTimer =
        Timer.periodic(const Duration(seconds: 10), (timer) {
      if (_isScreenVisible) {
        _refreshCount++;
        print(
            'VehicleInfoController: Triggering background refresh #$_refreshCount');
        //_performBackgroundRefresh();
      } else {
        print(
            'VehicleInfoController: Skipping refresh #${_refreshCount + 1} - screen not visible');
      }
    });
  }

  /// Stop background refresh timer
  void _stopBackgroundTimer() {
    print('VehicleInfoController: Stopping background timer');
    _backgroundRefreshTimer?.cancel();
    _backgroundRefreshTimer = null;
    _isScreenVisible = false;
  }

  /// Perform background refresh without showing loader
  Future<void> _performBackgroundRefresh() async {
    try {
      print(
          'VehicleInfoController: Starting background refresh #$_refreshCount');
      await refreshDataEvery10Second();
      print(
          'VehicleInfoController: Background refresh #$_refreshCount completed successfully');
    } catch (e) {
      print(
          'VehicleInfoController: Background refresh #$_refreshCount failed - $e');
      // Silent error handling - no UI disruption
    }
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

  /// Clear search and restore data (preserving active filters)
  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';

    // If there's an active filter, reapply it; otherwise restore all data
    if (selectedFilter.value != 'All Vehicle') {
      print(
          'VehicleInfoController: Clearing search but preserving filter: ${selectedFilter.value}');
      applyFilter(selectedFilter.value);
    } else if (originalGroupedVehicles.isNotEmpty) {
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
      orElse: () => vehicle.VehicleListResponse(items: []),
    );
    _groupVehicles(ungrouped);
  }

  void _groupVehicles(vehicle.VehicleListResponse response) {
    if (response.items == null || response.items!.isEmpty) {
      throw 'No vehicles found';
    }

    allVehicles = response.items ?? [];

    // Initialize groups
    final groups = {
      'moving': <vehicle.Items>[],
      'stopped': <vehicle.Items>[],
      'offline': <vehicle.Items>[],
      'engine': <vehicle.Items>[],
      'blocked': <vehicle.Items>[],
    };

    for (final vehicleItem in allVehicles) {
      try {
        switch (vehicleItem.iconColor?.toLowerCase()) {
          case 'green':
            groups['moving']!.add(vehicleItem);
            break;
          case 'yellow':
            groups['stopped']!.add(vehicleItem);
            break;
          case 'red':
            groups['offline']!.add(vehicleItem);
            break;
          case 'blue':
            groups['engine']!.add(vehicleItem);
            break;
          case 'black':
            groups['blocked']!.add(vehicleItem);
            break;
        }
      } catch (e) {
        print('Error processing vehicle ${vehicleItem.name}: $e');
        throw "Error processing vehicle ${vehicleItem.name}: $e";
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

    // Store original data before applying any filters
    originalGroupedVehicles.assignAll(result);

    // Apply current filter if one is selected
    if (selectedFilter.value != 'All Vehicle') {
      final filteredResult = _applyFilterToGroups(result);
      groupedVehicles.value = filteredResult;
      SharedPrefHelper.saveGroupedVehicles(filteredResult);

      // Debug: Print filtered vehicles loaded
      final totalVehicles =
          filteredResult.fold(0, (sum, group) => sum + group.count);
      print(
          'VehicleInfoController: Loaded $totalVehicles vehicles in ${filteredResult.length} groups (filtered by ${selectedFilter.value})');
    } else {
      groupedVehicles.value = result;
      SharedPrefHelper.saveGroupedVehicles(result);

      // Debug: Print total vehicles loaded
      final totalVehicles = result.fold(0, (sum, group) => sum + group.count);
      print(
          'VehicleInfoController: Loaded $totalVehicles vehicles in ${result.length} groups (no filter)');
    }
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

  /// Refresh data every 10 seconds (called by background timer)
  Future<void> refreshDataEvery10Second() async {
    try {
      final token = await _getValidToken();
      final response = await _apiClient.getDevices("en", token);
      _handleApiResponse(response);

      // If user is currently searching, reapply the search filter
      if (isSearching.value && searchQuery.value.isNotEmpty) {
        searchVehicles(searchQuery.value);
      }
    } on DioException catch (e) {
      // Silent error handling for background refresh
      print(
          'VehicleInfoController: Background refresh DioException - ${e.message}');
    } on TimeoutException {
      // Silent error handling for background refresh
      print('VehicleInfoController: Background refresh timeout');
    } catch (e) {
      // Silent error handling for background refresh
      print('VehicleInfoController: Background refresh error - $e');
    }
  }
}
