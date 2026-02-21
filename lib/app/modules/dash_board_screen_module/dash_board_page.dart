import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/dash_board_screen_module/dash_board_controller.dart';
import 'package:shazomgps/app/modules/report_category_module/report_category_module_screen.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_page.dart';

import '../account_screen_module/account_module_page/account_module_page.dart';
import '../home_screen_module/home_screen_module_page/home_screen_module_page.dart';
import '../location_module/location_module_controller/location_module_controller.dart';
import '../location_module/location_module_page/location_module_page.dart';

/// Total number of bottom-nav tabs.
const int _kTabCount = 5;

class DashBoardPage extends StatefulWidget {
  const DashBoardPage({super.key});

  @override
  State<DashBoardPage> createState() => _DashBoardPageState();
}

class _DashBoardPageState extends State<DashBoardPage> {
  late final DashBoardController _controller;
  late final LocationModuleController _locationController;

  /// Tracks which tabs have been visited at least once.
  /// A tab is only built the first time the user navigates to it.
  /// After that, IndexedStack keeps it alive so there is no re-init on switch.
  final List<bool> _visited = List.filled(_kTabCount, false);

  @override
  void initState() {
    super.initState();
    // All controllers are registered by DashBoardBinding via lazyPut — find them.
    _controller         = Get.find<DashBoardController>();
    _locationController = Get.find<LocationModuleController>();

    // Mark the initial tab as already visited so it renders immediately.
    _visited[_controller.currentIndex.value] = true;
  }

  // ── Lazy tab builder ────────────────────────────────────────────────────
  // Returns the real screen widget for visited tabs; a zero-size placeholder
  // for tabs the user hasn't opened yet.  Once visited, the widget is kept
  // alive by IndexedStack — no re-init or extra API calls on tab switches.

  Widget _buildTab(int index) {
    if (!_visited[index]) return const SizedBox.shrink();

    switch (index) {
      case 0: return const HomeScreenModulePage();
      case 1: return LocationModulePage();
      case 2: return const VehicleInfoPage();
      case 3: return ReportCategoryModuleScreen();
      case 4: return const AccountModulePage();
      default: return const SizedBox.shrink();
    }
  }

  // ── Tab-tap handler ─────────────────────────────────────────────────────

  void _onTabTapped(int index) {
    // Mark the tab visited before switching so IndexedStack renders it.
    if (!_visited[index]) {
      setState(() => _visited[index] = true);
    }

    // Location tab: refresh vehicle markers each time it is opened.
    if (index == 1) {
      _locationController.loadVehicles();
    }

    _controller.switchTab(index);
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        extendBody: true,
        body: Obx(() {
          return IndexedStack(
            index: _controller.currentIndex.value,
            children: List.generate(_kTabCount, _buildTab),
          );
        }),
        bottomNavigationBar: Obx(() {
          return Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.55),
                  blurRadius: 10,
                  spreadRadius: 10,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: CurvedNavigationBar(
              index: _controller.currentIndex.value,
              height: 65,
              backgroundColor: Colors.transparent,
              color: Colors.white,
              buttonBackgroundColor: Colors.black,
              animationDuration: const Duration(milliseconds: 300),
              items: const [
                Icon(Icons.dashboard,              size: 28, color: Colors.red),
                Icon(Icons.location_on,            size: 28, color: Colors.red),
                Icon(Icons.directions_car,         size: 28, color: Colors.red),
                Icon(Icons.my_library_books_rounded, size: 28, color: Colors.red),
                Icon(Icons.settings,               size: 28, color: Colors.red),
              ],
              onTap: _onTabTapped,
            ),
          );
        }),
      ),
    );
  }
}
