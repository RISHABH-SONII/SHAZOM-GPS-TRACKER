import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/components/vehicle_card_widget.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_controller.dart';
import 'package:shazomgps/app/routes/app_pages.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'package:shazomgps/app/utils/asset_images.dart';
import 'package:shazomgps/app/utils/common.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';

class VehicleInfoPage extends StatefulWidget {
  const VehicleInfoPage({super.key});

  @override
  State<VehicleInfoPage> createState() => _VehicleInfoPageState();
}

class _VehicleInfoPageState extends State<VehicleInfoPage> with WidgetsBindingObserver {
  final VehicleInfoController controller = Get.put(VehicleInfoController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Screen is visible when first created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.onScreenVisible();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Screen is being hidden/closed
    controller.onScreenHidden();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.resumed:
        // App resumed and this screen is visible
        print("AppLifecycleState changed to: $state");
        controller.onScreenVisible();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        print("AppLifecycleState changed to: $state");
        // App paused or screen inactive - pause background refresh
        controller.onScreenHidden();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade200,
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 10, right: 10),
                child: Row(
                  children: [
                    const Text(
                      "Vehicle List",
                      style: TextStyle(
                          fontFamily: 'Poppins-Bold',
                          fontSize: 20,
                          color: Colors.black,
                          fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    // CommonWidget().appBarImage(
                    //   onTap: () {},
                    //   image: AppImages.add,
                    //   color: ApplicationColors.lightRed,
                    // ),
                    // const SizedBox(width: 20),
                    CommonWidget().appBarImage(
                      onTap: controller.toggleSearch,
                      image: AppImages.search,
                      color: ApplicationColors.lightRed,
                    ),
                    // const SizedBox(width: 20),
                    // CommonWidget().appBarImage(
                    //   onTap: controller.toggleFilter,
                    //   image: AppImages.filter,
                    //   color: ApplicationColors.lightRed,
                    // ),
                    // const SizedBox(width: 20),
                    // CommonWidget().appBarImage(
                    //   onTap: () {},
                    //   image: AppImages.bell,
                    //   color: ApplicationColors.lightBlue,
                    // ),
                  ],
                ),
              ),
              const SizedBox(


                height: 20,
              ),
              // Search TextField (appears when searching)
              Obx(() => controller.isSearching.value
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: ApplicationColors.lightRed,
                            width: 1.5,
                          ),
                        ),
                        child: TextField(
                          controller: controller.searchController,
                          onChanged: controller.searchVehicles,
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: 'Search by vehicle name',
                            hintStyle: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: ApplicationColors.lightRed,
                            ),
                            suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
                                ? IconButton(
                                    onPressed: controller.clearSearch,
                                    icon: const Icon(
                                      Icons.clear,
                                      color: ApplicationColors.lightRed,
                                    ),
                                  )
                                : const SizedBox.shrink()),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink()),
              Obx(() => controller.isSearching.value
                  ? const SizedBox(height: 10)
                  : const SizedBox.shrink()),

              Obx(
                () {
                  // Access the reactive variable to ensure Obx detects changes
                  final selectedIndex = controller.selectedGroupIndex.value;

                  return RefreshIndicator(
                    onRefresh: controller.refreshData,
                    child: SizedBox(
                      height: 100,
                      child: ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: false,
                        itemCount: controller.groupedVehicles.length,
                        itemBuilder: (context, index) {
                          final group = controller.groupedVehicles[index];
                          final isSelected = selectedIndex == index;
                          return SizedBox(
                            width: MediaQuery.of(context).size.width / 5,
                            child: CommonWidget().vehicleCategory(
                              color: _getColorForGroup(group.groupName),
                              name: group.groupName,
                              onTap: () async {
                                print("Selected group: ${group.groupName}");
                                controller.selectedGroupIndex.value = index;
                              },
                              data: group.count.toString(),
                              context: context,
                              isSelected: isSelected,
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 10),
              Divider(
                color: Theme.of(context).cardColor,
                thickness: 2,
              ),
              // LinearProgressIndicator after Divider
              Obx(() {
                return controller.isLoading.value
                    ? LinearProgressIndicator(
                        backgroundColor: Theme.of(context).cardColor,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.grey.withValues(alpha: 0.25)),
                        minHeight: 2,
                      )
                    : const SizedBox.shrink();
              }),
              const SizedBox(height: 10),

              // Vertical vehicle list
              Expanded(
                child: Obx(() {
                  if (controller.groupedVehicles.isEmpty) {
                    return const Center(child: Text("No vehicles found"));
                  }

                  final selectedGroup =
                      controller.groupedVehicles[controller.selectedGroupIndex.value];
                  final vehicles = selectedGroup.vehicles;
                  final groupName = selectedGroup.groupName;
                  final count = selectedGroup.count;

                  return RefreshIndicator(
                    onRefresh: controller.refreshData,
                    child: ListView.separated(
                      padding: const EdgeInsets.only(left: 10, right: 10),
                      itemCount: vehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle = vehicles[index];
                        return GestureDetector(
                          onTap: () async {
                            // Cache vehicle data before navigating
                            await SharedPrefHelper.cacheVehicleDataForTracking(vehicle);

                            final allGroup = controller.groupedVehicles.firstWhere(
                                  (g) => g.groupName == "All",
                              orElse: () => controller.groupedVehicles.first,
                            );

                            Get.toNamed(Routes.trackVehicleScreen, arguments: {
                              "vehicle": vehicle,
                              "groupName": groupName,
                              "count": count,
                              "allVehicles": allGroup.vehicles,
                            });
                          },
                          child: VehicleCardWidget(
                              vehicle: vehicle, groupName: groupName, count: count),
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return const SizedBox(
                          height: 8,
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String getVehicleImage(String? category) {
    switch (category) {
      case 'All':
        return AppImages.allVehicles;
      case 'Running':
        return AppImages.runningVehicles;
      case 'Idle':
        return AppImages.idleVehicles;
      case 'Offline':
        return AppImages.offlineVehicles;
      case 'Engine On':
        return AppImages.notReportingVehicles;
      case 'Blocked':
        return AppImages.blockedVehicles;
      default:
        return AppImages.allVehicles; // fallback
    }
  }

  Color _getColorForGroup(String? groupName) {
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
        return ApplicationColors.darkPurple; // fallback
    }
  }
}
