import 'dart:async';
import 'dart:isolate';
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

  // Background refresh isolate
  Isolate? _backgroundIsolate;
  ReceivePort? _receivePort;
  SendPort? _isolateSendPort;
  bool _isRefreshPaused = false;

  final ApiClient _apiClient = ApiClient();

  @override
  void onInit() async {
    super.onInit();
    groupedVehicles.value = await SharedPrefHelper.getGroupedVehicles();
    loadVehicleData();
    await _startBackgroundIsolate();
  }

  /// Call this when screen becomes visible/active
  void onScreenVisible() {
    print('VehicleInfoController: Screen became visible');
    _resumeBackgroundRefresh();
  }

  /// Call this when screen becomes hidden/inactive
  void onScreenHidden() {
    print('VehicleInfoController: Screen became hidden');
    _pauseBackgroundRefresh();
  }

  @override
  void onClose() {
    searchController.dispose();
    _stopBackgroundIsolate();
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

  /// Start background isolate for data refresh
  Future<void> _startBackgroundIsolate() async {
    try {
      print('VehicleInfoController: Starting background isolate');

      // Create ReceivePort for communication
      _receivePort = ReceivePort();

      // Get the API token for the isolate
      final token = await SharedPrefHelper.getToken();

      // Create isolate data
      final isolateData = IsolateData(
        sendPort: _receivePort!.sendPort,
        apiToken: token ?? '',
      );

      // Spawn the isolate
      _backgroundIsolate = await Isolate.spawn(
        _backgroundIsolateEntryPoint,
        isolateData,
      );

      // Listen for messages from isolate
      _receivePort!.listen((message) {
        if (message is Map<String, dynamic>) {
          _handleIsolateMessage(message);
        } else if (message is SendPort) {
          // Capture the isolate's SendPort for sending commands
          _isolateSendPort = message;
          print('VehicleInfoController: Received SendPort from isolate');
        }
      });

      print('VehicleInfoController: Background isolate started successfully');
    } catch (e) {
      print('VehicleInfoController: Failed to start background isolate - $e');
    }
  }

  /// Stop background isolate
  void _stopBackgroundIsolate() {
    print('VehicleInfoController: Stopping background isolate');
    _backgroundIsolate?.kill();
    _backgroundIsolate = null;
    _receivePort?.close();
    _receivePort = null;
    _isolateSendPort = null;
    _isRefreshPaused = false;
  }

  /// Pause background refresh (when leaving screen)
  void _pauseBackgroundRefresh() {
    if (!_isRefreshPaused && _isolateSendPort != null) {
      print('VehicleInfoController: Pausing background refresh');
      _isRefreshPaused = true;
      _isolateSendPort!.send({'command': 'pause'});
    }
  }

  /// Resume background refresh (when returning to screen)
  void _resumeBackgroundRefresh() {
    if (_isRefreshPaused && _isolateSendPort != null) {
      print('VehicleInfoController: Resuming background refresh');
      _isRefreshPaused = false;
      _isolateSendPort!.send({'command': 'resume'});
    }
  }

  /// Handle messages received from isolate
  void _handleIsolateMessage(Map<String, dynamic> message) {
    try {
      final type = message['type'] as String;

      switch (type) {
        case 'data_updated':
          final data = message['data'] as List<dynamic>;
          print('VehicleInfoController: Received updated data from isolate');
          _processIsolateData(data);
          break;
        case 'error':
          final error = message['error'] as String;
          print('VehicleInfoController: Isolate error - $error');
          break;
        case 'log':
          final log = message['message'] as String;
          print('VehicleInfoController: Isolate log - $log');
          break;
      }
    } catch (e) {
      print('VehicleInfoController: Error handling isolate message - $e');
    }
  }

  /// Process data received from isolate
  void _processIsolateData(List<dynamic> responseData) {
    try {
      print(
          'VehicleInfoController: Processing ${responseData.length} response items');

      // Convert dynamic data back to VehicleListResponse objects
      final responses = <VehicleListResponse>[];

      for (final item in responseData) {
        if (item is Map<String, dynamic>) {
          final response = VehicleListResponse.fromJson(item);
          responses.add(response);
        }
      }

      print('VehicleInfoController: Converted ${responses.length} responses');
      _handleApiResponse(responses);

      // If user is currently searching, reapply the search filter
      if (isSearching.value && searchQuery.value.isNotEmpty) {
        searchVehicles(searchQuery.value);
      }

      print('VehicleInfoController: Successfully processed isolate data');
    } catch (e) {
      print('VehicleInfoController: Error processing isolate data - $e');
      // Fallback: try direct API call if isolate data processing fails
      _fallbackRefresh();
    }
  }

  /// Fallback refresh if isolate data processing fails
  Future<void> _fallbackRefresh() async {
    try {
      print('VehicleInfoController: Performing fallback refresh');
      await refreshDataEvery10Second();
    } catch (e) {
      print('VehicleInfoController: Fallback refresh also failed - $e');
    }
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

/// Data class for isolate communication
class IsolateData {
  final SendPort sendPort;
  final String apiToken;

  IsolateData({
    required this.sendPort,
    required this.apiToken,
  });
}

/// Background isolate entry point
@pragma('vm:entry-point')
void _backgroundIsolateEntryPoint(IsolateData isolateData) async {
  final sendPort = isolateData.sendPort;
  bool isPaused = false;
  Timer? refreshTimer;

  try {
    // Create ReceivePort for receiving commands from main isolate
    final commandReceivePort = ReceivePort();

    // Send our SendPort to main isolate for bidirectional communication
    sendPort.send(commandReceivePort.sendPort);

    // Listen for commands from main isolate
    commandReceivePort.listen((command) {
      if (command is Map<String, dynamic>) {
        final cmd = command['command'] as String?;
        if (cmd == 'pause') {
          isPaused = true;
          sendPort
              .send({'type': 'log', 'message': 'Background refresh paused'});
        } else if (cmd == 'resume') {
          isPaused = false;
          sendPort
              .send({'type': 'log', 'message': 'Background refresh resumed'});
        }
      }
    });

    // Send log message
    sendPort.send({'type': 'log', 'message': 'Background isolate started'});

    // Create timer for periodic refresh
    refreshTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      // Skip refresh if paused
      if (isPaused) {
        sendPort.send({'type': 'log', 'message': 'Refresh skipped - paused'});
        return;
      }
      try {
        sendPort
            .send({'type': 'log', 'message': 'Starting background refresh...'});

        // Create API client for isolate
        final apiClient = ApiClient();

        // Fetch vehicle data
        final response = await apiClient.getDevices("en", isolateData.apiToken);

        sendPort.send({
          'type': 'log',
          'message': 'Fetched ${response.length} response groups'
        });

        // Convert response to JSON for sending back with proper error handling
        final responseData = <Map<String, dynamic>>[];

        for (int i = 0; i < response.length; i++) {
          try {
            final jsonData = response[i].toJson();
            responseData.add(jsonData);

            sendPort.send({
              'type': 'log',
              'message':
                  'Converted response $i: ${response[i].title} with ${response[i].items?.length ?? 0} items'
            });
          } catch (e) {
            sendPort.send({
              'type': 'error',
              'error': 'Error converting response $i to JSON: $e'
            });
          }
        }

        // Send updated data back to main isolate
        sendPort.send({
          'type': 'data_updated',
          'data': responseData,
        });

        sendPort.send({
          'type': 'log',
          'message': 'Background refresh completed successfully'
        });
      } catch (e) {
        sendPort
            .send({'type': 'error', 'error': 'Background refresh failed: $e'});
      }
    });
  } catch (e) {
    sendPort
        .send({'type': 'error', 'error': 'Isolate initialization failed: $e'});
  } finally {
    // Cleanup
    refreshTimer?.cancel();
  }
}
