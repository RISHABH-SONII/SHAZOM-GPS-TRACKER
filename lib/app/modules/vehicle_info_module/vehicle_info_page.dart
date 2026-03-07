import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/components/vehicle_card_widget.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_controller.dart';
import 'package:shazomgps/app/routes/app_pages.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'package:shazomgps/app/utils/asset_images.dart';
import 'package:shazomgps/app/utils/common.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';

/// Vehicle info / list screen.
class VehicleInfoPage extends StatefulWidget {
  const VehicleInfoPage({super.key});

  @override
  State<VehicleInfoPage> createState() => _VehicleInfoPageState();
}

class _VehicleInfoPageState extends State<VehicleInfoPage>
    with WidgetsBindingObserver {
  late final VehicleInfoController controller =
      Get.find<VehicleInfoController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => controller.onScreenVisible());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.onScreenHidden();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      controller.onScreenVisible();
    } else {
      controller.onScreenHidden();
    }
  }

  // ── Filter dialog ────────────────────────────────────────────────────────

  void _showFilterDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.filter_list,
                      color: ApplicationColors.lightRed, size: 24),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Filter by Status',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87),
                    ),
                  ),
                  IconButton(
                    onPressed: Get.back,
                    icon:
                        const Icon(Icons.close, color: Colors.grey, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...VehicleInfoController.filterOptions.map(
                (option) => Obx(() {
                  final isSelected =
                      controller.selectedFilter.value == option ||
                          (option == 'Clear Filter' &&
                              controller.selectedFilter.value == 'All Vehicle');
                  return _FilterOption(
                    label: option,
                    icon: controller.iconForFilter(option),
                    isSelected: isSelected,
                    onTap: () {
                      controller.applyFilter(option);
                      Get.back();
                    },
                  );
                }),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        // Slightly blue-grey background — makes white cards pop professionally.
        backgroundColor: const Color(0xFFF0F2F5),
        body: Column(
          children: [
            _buildAppBar(),
            _buildSearchField(),
            _buildCategoryStrip(),
            _buildLoadingBar(),
            Expanded(child: _buildVehicleList()),
          ],
        ),
      ),
    );
  }

  // ── App bar (owns SafeArea so it sits flush with the status bar) ─────────

  Widget _buildAppBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Title + active filter chip
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Vehicle List',
                    style: TextStyle(
                      fontFamily: 'Poppins-Bold',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  // Show active filter pill when a filter is applied
                  Obx(() {
                    final filter = controller.selectedFilter.value;
                    if (filter == 'All Vehicle') return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: ApplicationColors.lightRed
                              .withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: ApplicationColors.lightRed, width: 0.8),
                        ),
                        child: Text(
                          filter,
                          style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'Poppins-Regular',
                            color: ApplicationColors.lightRed,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),

              const Spacer(),

              // Search icon button
              _buildIconButton(
                image: AppImages.search,
                onTap: controller.toggleSearch,
              ),
              const SizedBox(width: 6),
              // Filter icon button
              _buildIconButton(
                image: AppImages.filter,
                onTap: _showFilterDialog,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Icon button with a soft grey background — more tappable and polished
  /// than a raw image.
  Widget _buildIconButton({
    required String image,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Image.asset(
            image,
            width: 20,
            height: 20,
            color: ApplicationColors.lightRed,
          ),
        ),
      ),
    );
  }

  // ── Search field ─────────────────────────────────────────────────────────

  Widget _buildSearchField() {
    return Obx(() {
      if (!controller.isSearching.value) return const SizedBox.shrink();
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border:
                Border.all(color: ApplicationColors.lightRed, width: 1.5),
          ),
          child: TextField(
            controller: controller.searchController,
            onChanged: controller.searchVehicles,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search by vehicle name',
              hintStyle:
                  const TextStyle(color: Colors.grey, fontSize: 14),
              prefixIcon: const Icon(Icons.search,
                  color: ApplicationColors.lightRed),
              suffixIcon: Obx(() =>
                  controller.searchQuery.value.isNotEmpty
                      ? IconButton(
                          onPressed: controller.clearSearch,
                          icon: const Icon(Icons.clear,
                              color: ApplicationColors.lightRed),
                        )
                      : const SizedBox.shrink()),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
            ),
          ),
        ),
      );
    });
  }

  // ── Category / status strip ──────────────────────────────────────────────

  Widget _buildCategoryStrip() {
    return Obx(() {
      // Read BOTH observables here, at the top of the Obx builder, so GetX
      // registers them as dependencies during the build phase.
      // Reading selectedGroupIndex.value inside itemBuilder doesn't work
      // because itemBuilder is called during Flutter's layout phase —
      // after the Obx build phase has ended — so GetX never tracks it.
      final selectedIdx = controller.selectedGroupIndex.value;
      final groups = controller.groupedVehicles;

      return Container(
        color: Colors.white,
        padding: const EdgeInsets.only(top: 10, bottom: 12),
        child: SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              final isSelected = selectedIdx == index;
              return SizedBox(
                width: MediaQuery.of(context).size.width / 5,
                child: CommonWidget().vehicleCategory(
                  color: _colorForGroup(group.groupName),
                  name: group.groupName,
                  data: group.count.toString(),
                  context: context,
                  isSelected: isSelected,
                  onTap: () => controller.selectGroup(index),
                ),
              );
            },
          ),
        ),
      );
    });
  }

  // ── Loading bar ──────────────────────────────────────────────────────────

  Widget _buildLoadingBar() {
    return Obx(() => controller.isLoading.value
        ? LinearProgressIndicator(
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(
                ApplicationColors.lightRed),
            minHeight: 2,
          )
        : const SizedBox.shrink());
  }

  // ── Vehicle list ─────────────────────────────────────────────────────────

  Widget _buildVehicleList() {
    return Obx(() {
      if (controller.groupedVehicles.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.directions_car_outlined,
                  size: 52, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text(
                'No vehicles found',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade500,
                  fontFamily: 'Poppins-Regular',
                ),
              ),
            ],
          ),
        );
      }

      final safeIndex = controller.selectedGroupIndex.value
          .clamp(0, controller.groupedVehicles.length - 1);
      final selectedGroup = controller.groupedVehicles[safeIndex];
      final vehicles = selectedGroup.vehicles;
      final groupName = selectedGroup.groupName;
      final count = selectedGroup.count;

      if (vehicles.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off, size: 52, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text(
                'No vehicles in this group',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade500,
                  fontFamily: 'Poppins-Regular',
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color: ApplicationColors.lightRed,
        onRefresh: controller.loadVehicleData,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
          itemCount: vehicles.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final vehicle = vehicles[index];
            return GestureDetector(
              onTap: () async {
                await SharedPrefHelper.cacheVehicleDataForTracking(vehicle);
                final allGroup = controller.groupedVehicles.firstWhere(
                  (g) => g.groupName == 'All',
                  orElse: () => controller.groupedVehicles.first,
                );
                Get.toNamed(Routes.trackVehicleScreen, arguments: {
                  'vehicle': vehicle,
                  'groupName': groupName,
                  'count': count,
                  'allVehicles': allGroup.vehicles,
                });
              },
              child: VehicleCardWidget(
                vehicle: vehicle,
                groupName: groupName,
                count: count,
              ),
            );
          },
        ),
      );
    });
  }

  static Color _colorForGroup(String? groupName) {
    switch (groupName?.toLowerCase()) {
      case 'all':
        return ApplicationColors.darkPurple;
      case 'running':
        return ApplicationColors.darkGreen;
      case 'idle':
        return ApplicationColors.lightBlue2;
      case 'offline':
        return ApplicationColors.lightRed;
      case 'stop':
        return ApplicationColors.lightYellow;
      case 'blocked':
        return ApplicationColors.greyC4C4;
      default:
        return ApplicationColors.darkPurple;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter option row (used inside the dialog)
// ─────────────────────────────────────────────────────────────────────────────

class _FilterOption extends StatelessWidget {
  const _FilterOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        isSelected ? ApplicationColors.lightRed : Colors.grey.shade600;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? ApplicationColors.lightRed.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? ApplicationColors.lightRed
                  : Colors.grey.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? ApplicationColors.lightRed
                        : Colors.black87,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check,
                    color: ApplicationColors.lightRed, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
