import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../general_settings_controller/general_settings_controller.dart';

class GeneralSettingsModulePage extends StatelessWidget {
  final GeneralSettingsController controller = Get.put(GeneralSettingsController());

  GeneralSettingsModulePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          backgroundColor: controller.isDarkMode.value ? Colors.grey[900] : Colors.grey[100],
          appBar: AppBar(
            backgroundColor: controller.isDarkMode.value ? Colors.grey[800] : Colors.transparent,
            titleSpacing: 6,
            leading: InkWell(
              onTap: Get.back,
              child: const Icon(
                color: ApplicationColors.lightRed,
                Icons.arrow_back_ios,
                size: 24,
              ),
            ),
            title: const Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Card(
              color: controller.isDarkMode.value ? Colors.grey[800] : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildToggleTile(
                      icon: "assets/images/colorful_icon/theme.png",
                      iconColor: Colors.orange,
                      title: 'Light Theme',
                      value: !controller.isDarkMode.value,
                      onToggle: (value) => controller.toggleTheme(value),
                    ),

                    // Vehicle Icon Size
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/car_size.png",
                      iconColor: Colors.blue,
                      title: 'Vehicle Icon Size',
                      value: controller.vehicleIconSize.value,
                      onTap: () => controller.showSelectionDialog(
                        'Vehicle Icon Size',
                        controller.vehicleIconSizeOptions,
                        controller.vehicleIconSize,
                      ),
                    ),

                    // Time Format
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/time.png",
                      iconColor: Colors.red,
                      title: 'Time Format',
                      value: controller.timeFormat.value,
                      onTap: () => controller.showSelectionDialog(
                        'Time Format',
                        controller.timeFormatOptions,
                        controller.timeFormat,
                      ),
                    ),

                    // Speedo Meter
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/sppedo.png",
                      iconColor: Colors.purple,
                      title: 'Speedo Meter',
                      value: controller.speedoMeter.value,
                      onTap: () => controller.showSelectionDialog(
                        'Speedo Meter',
                        controller.speedoMeterOptions,
                        controller.speedoMeter,
                      ),
                    ),

                    // Default Page
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/page.png",
                      iconColor: Colors.grey,
                      title: 'Default Page',
                      value: controller.defaultPage.value,
                      onTap: () => controller.showSelectionDialog(
                        'Default Page',
                        controller.defaultPageOptions,
                        controller.defaultPage,
                      ),
                    ),

                    // Map Type
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/map.png",
                      iconColor: Colors.green,
                      title: 'Map Type',
                      value: controller.mapType.value,
                      onTap: () => controller.showSelectionDialog(
                        'Map Type',
                        controller.mapTypeOptions,
                        controller.mapType,
                      ),
                    ),

                    // Fuel Unit
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/fuel.png",
                      iconColor: Colors.red,
                      title: 'Fuel Unit',
                      value: controller.fuelUnit.value,
                      onTap: () => controller.showSelectionDialog(
                        'Fuel Unit',
                        controller.fuelUnitOptions,
                        controller.fuelUnit,
                      ),
                    ),

                    // Language
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/languages.png",
                      iconColor: Colors.blue,
                      title: 'Language',
                      value: controller.language.value,
                      onTap: () => controller.showSelectionDialog(
                        'Language',
                        controller.languageOptions,
                        controller.language,
                      ),
                    ),

                    // Speed
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/speed_report.png",
                      iconColor: Colors.green,
                      title: 'Speed',
                      value: controller.speed.value,
                      onTap: () => controller.showSelectionDialog(
                        'Speed Unit',
                        controller.speedOptions,
                        controller.speed,
                      ),
                    ),

                    // Distance
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/distance.png",
                      iconColor: Colors.orange,
                      title: 'Distance',
                      value: controller.distance.value,
                      onTap: () => controller.showSelectionDialog(
                        'Distance Unit',
                        controller.distanceOptions,
                        controller.distance,
                      ),
                    ),

                    // Voice Command
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/voice.png",
                      iconColor: Colors.yellow[700]!,
                      title: 'Voice Command',
                      value: controller.voiceCommand.value,
                      onTap: () => controller.showSelectionDialog(
                        'Voice Command',
                        controller.onOffOptions,
                        controller.voiceCommand,
                      ),
                    ),

                    // Currency
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/currency.png",
                      iconColor: Colors.amber,
                      title: 'Currency',
                      value: controller.currency.value,
                      onTap: () => controller.showSelectionDialog(
                        'Currency',
                        controller.currencyOptions,
                        controller.currency,
                      ),
                    ),

                    // Live Page Trail
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/live_page.png",
                      iconColor: Colors.blue,
                      title: 'Live Page Trail',
                      value: controller.livePageTrail.value,
                      onTap: () => controller.showSelectionDialog(
                        'Live Page Trail',
                        controller.onOffOptions,
                        controller.livePageTrail,
                      ),
                    ),

                    // Show History on Live
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/history.png",
                      iconColor: Colors.red,
                      title: 'Show History on Live',
                      value: controller.showHistoryOnLive.value,
                      onTap: () => controller.showSelectionDialog(
                        'Show History on Live',
                        controller.onOffOptions,
                        controller.showHistoryOnLive,
                      ),
                    ),

                    // Notification
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/notification.png",
                      iconColor: Colors.orange,
                      title: 'Notification',
                      value: controller.notification.value,
                      onTap: () => controller.showSelectionDialog(
                        'Notification',
                        controller.onOffOptions,
                        controller.notification,
                      ),
                    ), // History Route Color
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/distance.png",
                      iconColor: Colors.orange,
                      title: 'History Route Color',
                      value: controller.historyRouteColor.value,
                      onTap: () => controller.showSelectionDialog(
                        'History Route Color',
                        controller.historyRouteColorOptions,
                        controller.historyRouteColor,
                      ),
                    ), // App Color
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/theme_icon.png",
                      iconColor: Colors.orange,
                      title: 'App Color',
                      value: controller.appColor.value,
                      onTap: () => controller.showSelectionDialog(
                        'App Color',
                        controller.appColorOptions,
                        controller.appColor,
                      ),
                    ), // Relay password
                    _buildDropdownTile(
                      icon: "assets/images/colorful_icon/reset-password2.png",
                      iconColor: Colors.orange,
                      title: 'Relay password',
                      value: controller.setPassword.value,
                      onTap: () => controller.showSelectionDialog(
                        'Set password',
                        controller.setPasswordOptions,
                        controller.setPassword,
                      ),
                    ),

                    _buildDropdownTileSlider(
                      icon: "assets/images/colorful_icon/zoom.png",
                      iconColor: Colors.orange,
                      title: 'Zoom Level',
                      value: controller.notification.value,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
  }

  Widget _buildToggleTile({
    required String icon,
    required Color iconColor,
    required String title,
    required bool value,
    required Function(bool) onToggle,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        // color: controller.isDarkMode.value ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            child: Image.asset(
              icon,
              width: 30,
              height: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: controller.isDarkMode.value ? Colors.white : Colors.black.withOpacity(0.7),
              ),
            ),
          ),
          InkWell(
            onTap: () {
              onToggle(!value); // Toggle the current value
            },
            child: SizedBox(
              width: 25,
              height: 25,
              child: value ? Image.asset("assets/images/colorful_icon/night_mode.png") : Image.asset("assets/images/colorful_icon/sun.png"),
            ),
          ),
          // Switch(
          //   value: value,
          //   onChanged: (_) => onToggle(),
          //   activeColor: Colors.red,
          // ),
        ],
      ),
    );
  }

  Widget _buildDropdownTile({
    required String icon,
    required Color iconColor,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return Container(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            // color: controller.isDarkMode.value ? Colors.grey[800] : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                child: Image.asset(
                  icon,
                  width: 30,
                  height: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: controller.isDarkMode.value ? Colors.white : Colors.black.withOpacity(0.7),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_drop_down,
                    color: Colors.red,
                    size: 26,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownTileSlider({
    required String icon,
    required Color iconColor,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return Container(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            // color: controller.isDarkMode.value ? Colors.grey[800] : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Obx(
            () => Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(
                    icon,
                    width: 30,
                    height: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: controller.isDarkMode.value ? Colors.white : Colors.black.withOpacity(0.7),
                    ),
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: controller.zoomLevel.value,
                    min: 0,
                    max: 20,
                    divisions: 20,
                    label: controller.zoomLevel.value.round().toString(),
                    onChanged: (value) {
                      controller.zoomLevel.value = value;
                    },
                    activeColor: ApplicationColors.lightRed,
                    inactiveColor: Colors.grey[700],
                  ),
                ),

                // Plus icon

                // Display current zoom level
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text(
                    controller.zoomLevel.value.toInt().toString(),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
