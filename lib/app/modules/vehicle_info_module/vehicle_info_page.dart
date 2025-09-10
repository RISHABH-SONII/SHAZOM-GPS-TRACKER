import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/components/vehicle_card_widget.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_controller.dart';
import 'package:shazomgps/app/routes/app_pages.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'package:shazomgps/app/utils/asset_images.dart';
import 'package:shazomgps/app/utils/common.dart';

class VehicleInfoPage extends StatefulWidget {
  VehicleInfoPage({super.key});

  @override
  State<VehicleInfoPage> createState() => _VehicleInfoPageState();
}

class _VehicleInfoPageState extends State<VehicleInfoPage>
    with WidgetsBindingObserver {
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
        controller.onScreenVisible();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        // App paused or screen inactive
        controller.onScreenHidden();
        break;
      case AppLifecycleState.hidden:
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
                    CommonWidget().appBarImage(
                      onTap: () {},
                      image: AppImages.add,
                      color: ApplicationColors.lightRed,
                    ),
                    const SizedBox(width: 10),
                    CommonWidget().appBarImage(
                      onTap: controller.toggleSearch,
                      image: AppImages.search,
                      color: ApplicationColors.lightRed,
                    ),
                    const SizedBox(width: 10),
                    // Debug: Test refresh button
                    CommonWidget().appBarImage(
                      onTap: controller.testBackgroundRefresh,
                      image: AppImages.bell,
                      color: Colors.orange,
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    CommonWidget().appBarImage(
                      onTap: () async {},
                      image: AppImages.filter,
                      color: ApplicationColors.lightRed,
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    CommonWidget().appBarImage(
                      onTap: () {},
                      image: AppImages.bell,
                      color: ApplicationColors.lightBlue,
                    ),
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
                            suffixIcon: Obx(
                                () => controller.searchQuery.value.isNotEmpty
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
                  ? const SizedBox(height: 20)
                  : const SizedBox.shrink()),
              Obx(
                () => RefreshIndicator(
                  onRefresh: controller.refreshData,
                  child: SizedBox(
                    height: 128,
                    child: ListView.builder(
                      padding: const EdgeInsets.only(left: 10, right: 10),
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      itemCount: controller.groupedVehicles.length,
                      itemBuilder: (context, index) {
                        final group = controller.groupedVehicles[index];
                        return CommonWidget().vehicleCategory(
                          color: _getColorForGroup(group.groupName),
                          name: group.groupName,
                          onTap: () async {
                            print("Selected group: ${group.groupName}");
                            controller.selectedGroupIndex.value = index;
                          },
                          data: group.count.toString(),
                          context: context,
                        );
                      },
                    ),
                  ),
                ),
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

                  final selectedGroup = controller
                      .groupedVehicles[controller.selectedGroupIndex.value];
                  final vehicles = selectedGroup.vehicles;
                  final groupName = selectedGroup.groupName;
                  final count = selectedGroup.count;

                  return RefreshIndicator(
                    onRefresh: controller.refreshData,
                    child: ListView.builder(
                      padding: const EdgeInsets.only(left: 10, right: 10),
                      itemCount: vehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle = vehicles[index];
                        return GestureDetector(
                          onTap: () {
                            print(
                                "vehicle object runtime type ::: ${vehicle.runtimeType}");
                            Get.toNamed(Routes.trackVehicleScreen, arguments: {
                              "vehicle": vehicle,
                              "groupName": groupName,
                              "count": count,
                            });
                          },
                          child: Column(
                            children: [
                              VehicleCardWidget(
                                  vehicle: vehicle,
                                  groupName: groupName,
                                  count: count),
                              const SizedBox(
                                height: 10,
                              ),
                            ],
                          ),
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

  Color _getColorForGroup(String? groupName) {
    switch (groupName?.toLowerCase()) {
      case 'all vehicles':
        return ApplicationColors.darkPurple;
      case 'running':
        return ApplicationColors.darkGreen;
      case 'idle':
        return ApplicationColors.lightYellow;
      case 'offline':
        return ApplicationColors.lightRed;
      case 'engine on':
        return ApplicationColors.blueColorCE;
      case 'blocked':
        return ApplicationColors.greyC4C4;
      default:
        return ApplicationColors.darkPurple; // fallback
    }
  }
}
