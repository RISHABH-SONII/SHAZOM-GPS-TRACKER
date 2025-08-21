import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/components/dash.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'package:shazomgps/app/utils/asset_images.dart';
import 'package:shazomgps/app/utils/common.dart';
import 'package:shazomgps/app/utils/utils.dart';

class VehicleCardWidget extends StatelessWidget {
  final Items vehicle;
  final String groupName;
  final int count;

  const VehicleCardWidget({
    super.key,
    required this.vehicle,
    required this.groupName,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final imagePath = _getVehicleImagePath();
    final speedText = vehicle.speed?.toStringAsFixed(0).padLeft(2, '0') ?? "0";

    final dashImageColor = _getVehicleImageColor();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding:
                const EdgeInsets.only(left: 30, top: 10, bottom: 10, right: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(imagePath),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        speedText,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            fontFamily: "Digital-7-Regular",
                            color: ApplicationColors.blackColor2E),
                      ),
                      const SizedBox(
                        height: 2,
                      ),
                      // SizedBox(width: 5),
                      const Text(
                        "kmph",
                        style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Poppins-Regular',
                            color: ApplicationColors.blackColor2E),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            width: 20,
          ),
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 15, left: 10, top: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Image.asset("assets/images/car_icon.png",
                              scale: 6, color: dashImageColor),
                          const SizedBox(
                            width: 6,
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: Text(
                              "${vehicle.name?.toUpperCase()}",
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                              textAlign: TextAlign.start,
                              style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Dash(
                            direction: Axis.vertical,
                            length: 10,
                            dashLength: 2,
                            dashColor: Colors.black),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          CommonWidget().iconsDots(
                              status: groupName.toLowerCase() == "running"
                                  ? "RUNNING"
                                  : groupName.toLowerCase() == "offline"
                                      ? "STOPPED"
                                      : groupName.toLowerCase() == "idle"
                                          ? "IDLE"
                                          : groupName.toLowerCase() ==
                                                  "engine on"
                                              ? "NOT_REPORTING"
                                              : groupName.toLowerCase() ==
                                                      "blocked"
                                                  ? "NO_DATA"
                                                  : groupName.toLowerCase() ==
                                                          "all vehicles"
                                                      ? _getIconDots()
                                                      : "NO_DATA"),
                          const SizedBox(width: 8),
                          Text(
                            groupName.toLowerCase() == "running"
                                ? "Running since "
                                : groupName.toLowerCase() == "idle"
                                    ? "Idle since "
                                    : groupName.toLowerCase() == "engine on"
                                        ? "Not Reporting since  "
                                        : groupName.toLowerCase() == "offline"
                                            ? "Stopped since  "
                                            : groupName.toLowerCase() ==
                                                    "blocked"
                                                ? "Blocked since  "
                                                    "${groupName.toLowerCase()} since  "
                                                : groupName.toLowerCase() ==
                                                        "all vehicles"
                                                    ? _getStatus()
                                                    : "N/A",
                            overflow: TextOverflow.visible,
                            maxLines: 1,
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                                fontSize: 10,
                                color: Colors.black,
                                fontWeight: FontWeight.w500),
                          ),
                          Text(
                            // vehicle.time == null
                            //     ? "date_not_available"
                            formatVehicleDate(vehicle.time.toString()),
                            overflow: TextOverflow.visible,
                            maxLines: 1,
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                                fontSize: 10,
                                color: Colors.black,
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Dash(
                            direction: Axis.vertical,
                            length: 10,
                            dashLength: 2,
                            dashColor: Colors.black),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                              "assets/images/clock_icon_vehicle_Page.png",
                              height: 12.5,
                              color: dashImageColor),
                          const SizedBox(
                            width: 4,
                          ),
                          Flexible(
                            child: Text(
                              vehicle.time != "" && vehicle.time != null
                                  ? Utils.timeformat == "12 Hours"
                                      ? "  ${formatVehicleDate(vehicle.time.toString())}"
                                      : "  ${formatVehicleDate(vehicle.time.toString())}"
                                  : " --- ",
                              overflow: TextOverflow.visible,
                              maxLines: 2,
                              textAlign: TextAlign.start,
                              style: const TextStyle(
                                  overflow: TextOverflow.ellipsis,
                                  fontSize: 10,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w400),
                            ),
                          ),
                        ],
                      ),
                      /* SizedBox(height: 5),
                                                                                                                                            SizedBox(height: 0.5,),*/
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Dash(
                            direction: Axis.vertical,
                            length: 10,
                            dashLength: 2,
                            dashColor: Colors.black),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            width: 1,
                          ),
                          Image.asset(AppImages.location,
                              height: 12, color: dashImageColor),
                          const SizedBox(
                            width: 10,
                          ),
                          Flexible(
                            child: Text(
                              vehicle.address == '' || vehicle.address == null
                                  ? ''
                                  : vehicle.address ?? "",
                              overflow: TextOverflow.visible,
                              maxLines: 2,
                              textAlign: TextAlign.start,
                              style: const TextStyle(
                                  overflow: TextOverflow.ellipsis,
                                  fontSize: 10,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w400),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getVehicleImagePath() {
    // First check if we're in a specific group that overrides the icon color
    switch (groupName.toLowerCase()) {
      case 'running':
        return 'assets/images/vehicle/navigatorIcons/running_vehicles.png';
      case 'idle':
        return 'assets/images/vehicle/navigatorIcons/idle_vehicles.png';
      case 'offline':
        return 'assets/images/vehicle/navigatorIcons/stopped_vehicles.png';
      case 'engine on':
        return 'assets/images/vehicle/navigatorIcons/notReporting_vehicles.png';
      case 'blocked':
        return 'assets/images/vehicle/navigatorIcons/blocked_vehicles.png';
      default:
        // For "All vehicles" or other groups, use the icon color
        return _getImagePathByIconColor();
    }
  }

  String _getImagePathByIconColor() {
    switch (vehicle.iconColor?.toLowerCase()) {
      case 'green':
        return 'assets/images/vehicle/navigatorIcons/running_vehicles.png';
      case 'yellow':
        return 'assets/images/vehicle/navigatorIcons/idle_vehicles.png';
      case 'red':
        return 'assets/images/vehicle/navigatorIcons/stopped_vehicles.png';
      case 'blue':
        return 'assets/images/vehicle/navigatorIcons/notReporting_vehicles.png';
      case 'black':
        return 'assets/images/vehicle/navigatorIcons/blocked_vehicles.png';
      default:
        return 'assets/images/vehicle/navigatorIcons/blocked_vehicles.png';
    }
  }

  Color _getVehicleImageColor() {
    // First check if we're in a specific group that overrides the icon color
    switch (groupName.toLowerCase()) {
      case 'running':
        return ApplicationColors.darkGreen;
      case 'idle':
        return ApplicationColors.lightYellow;
      case 'offline':
        return ApplicationColors.lightRed;
      case 'engine on':
        return ApplicationColors.lightBlue2;
      case 'blocked':
        return ApplicationColors.lightBlack;
      default:
        // For "All vehicles" or other groups, use the icon color
        return _getImagePathByIconColor1();
    }
  }

  Color _getImagePathByIconColor1() {
    switch (vehicle.iconColor?.toLowerCase()) {
      case 'green':
        return ApplicationColors.darkGreen;
      case 'yellow':
        return ApplicationColors.lightYellow;
      case 'red':
        return ApplicationColors.lightRed;
      case 'blue':
        return ApplicationColors.lightBlue2;
      case 'black':
        return ApplicationColors.lightBlack;
      default:
        // Default image if no color matches
        return ApplicationColors.lightBlack;
    }
  }

  String _getStatus() {
    switch (vehicle.iconColor?.toLowerCase()) {
      case 'green':
        return "Running since ";
      case 'yellow':
        return "Idle since ";
      case 'red':
        return "Stopped since ";
      case 'blue':
        return "Not Reporting since ";
      case 'black':
        return "Blocked since ";
      default:
        // Default image if no color matches
        return "N/A";
    }
  }

  String _getIconDots() {
    switch (vehicle.iconColor?.toLowerCase()) {
      case 'green':
        return "RUNNING";
      case 'yellow':
        return "IDLE";
      case 'red':
        return "STOPPED";
      case 'blue':
        return "NOT_REPORTING";
      case 'black':
        return "NO_DATA";
      default:
        // Default image if no color matches
        return "NO_DATA";
    }
  }

  String formatVehicleDate(String originalDate) {
    try {
      // Remove any extra whitespace
      final trimmedDate = originalDate.trim();

      // Try several common date formats
      final possibleFormats = [
        DateFormat('dd-MM-yyyy hh:mm:ss a'),
        DateFormat('MM-dd-yyyy hh:mm:ss a'),
        DateFormat('yyyy-MM-dd hh:mm:ss a'),
        DateFormat('dd/MM/yyyy hh:mm:ss a'),
        DateFormat('MM/dd/yyyy hh:mm:ss a'),
      ];

      DateTime? parsedDate;
      for (final format in possibleFormats) {
        try {
          parsedDate = format.parse(trimmedDate);
          break;
        } catch (e) {
          continue;
        }
      }

      if (parsedDate != null) {
        return DateFormat('MMM dd,yyyy hh:mm:ss a').format(parsedDate);
      }

      // If no formats worked, try parsing with DateTime.parse
      try {
        parsedDate = DateTime.parse(trimmedDate);
        return DateFormat('MMM dd,yyyy hh:mm:ss a').format(parsedDate);
      } catch (e) {
        return originalDate;
      }
    } catch (e) {
      debugPrint('Date parsing error for "$originalDate": $e');
      return originalDate;
    }
  }
}
