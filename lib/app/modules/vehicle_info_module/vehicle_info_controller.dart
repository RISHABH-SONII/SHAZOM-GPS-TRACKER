import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart' as vehicle;
import 'package:shazomgps/app/modules/vehicle_info_module/components/GroupedVehicleModel/grouped_vehicle_model.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/networking/dio_interceptor.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';
import 'package:flutter/material.dart';

class VehicleInfoController extends GetxController {

  // ── State ────────────────────────────────────────────────────────────────

  final groupedVehicles         = <GroupedVehicles>[].obs;
  final originalGroupedVehicles = <GroupedVehicles>[].obs;
  final selectedGroupIndex      = 0.obs;
  final isLoading               = false.obs;
  final errorMessage            = ''.obs;

  final RefreshController refreshController =
      RefreshController(initialRefresh: false);

  // ── Search ───────────────────────────────────────────────────────────────

  final searchController = TextEditingController();
  final isSearching      = false.obs;
  final searchQuery      = ''.obs;

  // ── Filter ───────────────────────────────────────────────────────────────

  final selectedFilter = 'All Vehicle'.obs;

  /// Exposed to the page so the dialog can be built there (no widgets in controllers).
  static const filterOptions = [
    'All Vehicle', 'Running', 'Idle', 'Offline', 'Engine On', 'Blocked', 'Clear Filter',
  ];

  static const _filterIcons = <String, IconData>{
    'All Vehicle':   Icons.directions_car,
    'Running':       Icons.directions_run,
    'Idle':          Icons.pause_circle,
    'Offline':       Icons.wifi_off,
    'Engine On':     Icons.power,
    'Blocked':       Icons.block,
    'Clear Filter':  Icons.clear_all,
  };

  IconData iconForFilter(String filter) =>
      _filterIcons[filter] ?? Icons.filter_list;

  // ── Background refresh ───────────────────────────────────────────────────

  Timer? _backgroundRefreshTimer;
  bool   _isScreenVisible = false;

  // ── Dependencies ─────────────────────────────────────────────────────────

  final _apiClient = ApiClient();

  // ── Lifecycle ────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    // Load cached data immediately for instant display, then fetch fresh data.
    SharedPrefHelper.getGroupedVehicles().then((cached) {
      if (cached.isNotEmpty) groupedVehicles.value = cached;
    });
    loadVehicleData();
    _startBackgroundTimer();
  }

  @override
  void onClose() {
    searchController.dispose();
    refreshController.dispose();
    _stopBackgroundTimer();
    super.onClose();
  }

  // ── Screen visibility ────────────────────────────────────────────────────

  void onScreenVisible() {
    _isScreenVisible = true;
    _backgroundRefreshTimer ??= _createTimer();
  }

  void onScreenHidden() {
    _isScreenVisible = false;
    _stopBackgroundTimer();
  }

  // ── Background timer ─────────────────────────────────────────────────────

  void _startBackgroundTimer() {
    _isScreenVisible = true;
    // R1 #11: cancel any existing timer before creating a new one.
    // Without this, rapid calls could leave the old Timer running alongside
    // the new one, causing double-speed background refreshes.
    _backgroundRefreshTimer?.cancel();
    _backgroundRefreshTimer = _createTimer();
  }

  Timer _createTimer() {
    return Timer.periodic(const Duration(seconds: 30), (_) {
      if (_isScreenVisible) _performBackgroundRefresh();
    });
  }

  void _stopBackgroundTimer() {
    _backgroundRefreshTimer?.cancel();
    _backgroundRefreshTimer = null;
  }

  Future<void> _performBackgroundRefresh() async {
    try {
      final token = await _getValidToken();
      final response = await _apiClient.getDevices("en", token);
      _handleApiResponse(response);
      // Re-apply active search after background refresh
      if (isSearching.value && searchQuery.value.isNotEmpty) {
        searchVehicles(searchQuery.value);
      }
    } on DioException catch (e) {
      debugPrint('VehicleInfo: background refresh DioException — ${e.message}');
    } on TimeoutException {
      debugPrint('VehicleInfo: background refresh timeout');
    } catch (e) {
      debugPrint('VehicleInfo: background refresh error — $e');
    }
  }

  // ── Data loading ─────────────────────────────────────────────────────────

  Future<void> loadVehicleData() async {
    _setLoadingState(true);
    try {
      final token    = await _getValidToken();
      final response = await _apiClient.getDevices("en", token);
      _handleApiResponse(response);
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
      errorMessage.value = DioInterceptor.getCustomErrorMessage(e);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(title: 'Timeout', message: 'Request took too long');
    } catch (e) {
      errorMessage.value = e.toString();
      SnackBarHelper.showSnackbar(title: 'Error', message: e.toString());
    } finally {
      _setLoadingState(false);
    }
  }

  Future<String> _getValidToken() async {
    final token = SharedPrefHelper.getToken();
    if (token == null || token.isEmpty) {
      throw 'Session expired. Please login again.';
    }
    return token;
  }

  void _handleApiResponse(List<dynamic> response) {
    // Collect ALL vehicles from ALL groups (admin accounts have named groups,
    // not just 'Ungrouped'). Flattening ensures every account type sees its vehicles.
    final allItems = <vehicle.Items>[];
    for (final group in response) {
      if (group is vehicle.VehicleListResponse && group.items != null) {
        allItems.addAll(group.items!);
      }
    }
    final combined = vehicle.VehicleListResponse(items: allItems);
    _groupVehicles(combined);
  }

  void _groupVehicles(vehicle.VehicleListResponse response) {
    final items = response.items;
    if (items == null || items.isEmpty) throw 'No vehicles found';

    // Sort: running (green) first
    final sorted = List<vehicle.Items>.from(items)
      ..sort((a, b) {
        final aScore = a.iconColor?.toLowerCase() == 'green' ? 0 : 1;
        final bScore = b.iconColor?.toLowerCase() == 'green' ? 0 : 1;
        return aScore.compareTo(bScore);
      });

    final moving  = <vehicle.Items>[];
    final stopped = <vehicle.Items>[];
    final offline = <vehicle.Items>[];
    final engine  = <vehicle.Items>[];
    final blocked = <vehicle.Items>[];

    for (final v in sorted) {
      switch (v.iconColor?.toLowerCase()) {
        case 'green':  moving.add(v);  break;
        case 'yellow': stopped.add(v); break;
        case 'red':    offline.add(v); break;
        case 'blue':   engine.add(v);  break;
        case 'black':  blocked.add(v); break;
      }
    }

    final result = [
      GroupedVehicles(groupName: 'All',     count: sorted.length,  vehicles: sorted),
      GroupedVehicles(groupName: 'Running', count: moving.length,  vehicles: moving),
      GroupedVehicles(groupName: 'Stop',    count: stopped.length, vehicles: stopped),
      GroupedVehicles(groupName: 'Idle',    count: engine.length,  vehicles: engine),
      GroupedVehicles(groupName: 'Offline', count: offline.length, vehicles: offline),
    ];

    originalGroupedVehicles.assignAll(result);

    final displayed = selectedFilter.value != 'All Vehicle'
        ? _applyFilterToGroups(result)
        : result;

    groupedVehicles.assignAll(displayed);
    SharedPrefHelper.saveGroupedVehicles(displayed);
  }

  void _setLoadingState(bool loading) {
    isLoading.value = loading;
    if (loading) errorMessage.value = '';
  }

  // ── Filter ───────────────────────────────────────────────────────────────

  /// Called by the page after the user selects a filter from the dialog.
  ///
  /// Filtering is applied locally against [originalGroupedVehicles] — no API
  /// call is made. [loadVehicleData] is only ever triggered by pull-to-refresh
  /// or the background timer, keeping the UI instant.
  void applyFilter(String filterType) {
    if (filterType == 'Clear Filter') {
      selectedFilter.value = 'All Vehicle';
    } else {
      selectedFilter.value = filterType;
    }

    // Guard: if original data hasn't loaded yet, do nothing.
    if (originalGroupedVehicles.isEmpty) return;

    if (selectedFilter.value == 'All Vehicle') {
      // Restore the full unfiltered list.
      groupedVehicles.assignAll(originalGroupedVehicles);
    } else {
      // Apply filter client-side — zero network cost.
      final filtered = _applyFilterToGroups(originalGroupedVehicles.toList());
      groupedVehicles.assignAll(filtered);
    }

    // Reset group tab to "All" so the count strip stays in sync.
    selectedGroupIndex.value = 0;
  }

  List<GroupedVehicles> _applyFilterToGroups(List<GroupedVehicles> groups) {
    return groups
        .map((g) {
          final filtered = g.vehicles.where((v) => _matchesFilter(v)).toList();
          return GroupedVehicles(
            groupName: g.groupName,
            count: filtered.length,
            vehicles: filtered,
          );
        })
        .where((g) => g.vehicles.isNotEmpty)
        .toList();
  }

  bool _matchesFilter(vehicle.Items v) {
    switch (selectedFilter.value) {
      case 'Running':   return v.iconColor?.toLowerCase() == 'green';
      case 'Idle':      return v.iconColor?.toLowerCase() == 'yellow';
      case 'Offline':   return v.iconColor?.toLowerCase() == 'red';
      case 'Engine On': return v.iconColor?.toLowerCase() == 'blue';
      case 'Blocked':   return v.iconColor?.toLowerCase() == 'black';
      default:          return true;
    }
  }

  // ── Search ───────────────────────────────────────────────────────────────

  void toggleSearch() {
    if (isSearching.value) {
      clearSearch();
      isSearching.value = false;
    } else {
      isSearching.value = true;
    }
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';

    if (selectedFilter.value != 'All Vehicle') {
      // Reapply filter without search
      final filtered = _applyFilterToGroups(originalGroupedVehicles.toList());
      groupedVehicles.assignAll(filtered);
    } else if (originalGroupedVehicles.isNotEmpty) {
      groupedVehicles.assignAll(originalGroupedVehicles);
    }
  }

  void searchVehicles(String query) {
    searchQuery.value = query.trim();

    // Snapshot original data on first search
    if (originalGroupedVehicles.isEmpty && groupedVehicles.isNotEmpty) {
      originalGroupedVehicles.assignAll(groupedVehicles);
    }

    if (searchQuery.value.isEmpty) {
      if (originalGroupedVehicles.isNotEmpty) {
        groupedVehicles.assignAll(originalGroupedVehicles);
      }
      return;
    }

    final source = originalGroupedVehicles.isNotEmpty
        ? originalGroupedVehicles
        : groupedVehicles;

    final lower = searchQuery.value.toLowerCase();

    final filtered = source.map((group) {
      final vehicles = group.vehicles
          .where((v) => (v.name?.toLowerCase() ?? '').contains(lower))
          .toList();
      return GroupedVehicles(
        groupName: group.groupName,
        count: vehicles.length,
        vehicles: vehicles,
      );
    }).toList();

    groupedVehicles.assignAll(filtered);
  }

  // ── Group selection ───────────────────────────────────────────────────────

  void selectGroup(int index) => selectedGroupIndex.value = index;

  // ── Convenience accessor used by LocationModuleController & ReportModuleController ──
  // Returns the flat list of every vehicle from the unfiltered "All" group.
  // Uses originalGroupedVehicles (never filtered) so callers always get the full set.
  List<vehicle.Items> get allVehicles {
    final src = originalGroupedVehicles.isNotEmpty
        ? originalGroupedVehicles
        : groupedVehicles;
    try {
      return src.firstWhere((g) => g.groupName == 'All').vehicles;
    } catch (_) {
      // Flatten everything if no "All" group exists yet.
      return src.expand((g) => g.vehicles).toList();
    }
  }
}
