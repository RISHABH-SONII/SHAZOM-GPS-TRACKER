import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'package:shazomgps/app/utils/asset_images.dart';

class CommonWidget {
  CupertinoButton appBarImage({
    Function()? onTap,
    String? image,
    Color? color,
  }) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minSize: 30,
      onPressed: onTap,
      child: Image.asset(
        image ?? "",
        width: 24,
        height: 24,
        color: color,
      ),
    );
  }

  Widget iconsDots({
    String? status,
  }) {
    return "${status}" == 'RUNNING'
        ? Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ApplicationColors.darkGreen.withOpacity(0.5),
            ),
            padding: const EdgeInsets.all(1),
            child: const Icon(Icons.circle,
                color: ApplicationColors.darkGreen, size: 12),
          )
        : "$status" == 'STOP'
            ? Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ApplicationColors.lightYellow.withOpacity(0.3),
                ),
                padding: const EdgeInsets.all(1),
                child: const Icon(Icons.circle,
                    color: ApplicationColors.lightYellow, size: 12),
              )
            : "$status" == 'IDLE'
                ? Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ApplicationColors.lightBlue2.withOpacity(0.5),
                    ),
                    padding: const EdgeInsets.all(1),
                    child: const Icon(Icons.circle,
                        color: ApplicationColors.lightBlue2, size: 13),
                  )
                : "$status" == 'EXPIRED'
                    ? Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ApplicationColors.darkOrange.withOpacity(0.3),
                        ),
                        padding: const EdgeInsets.all(1),
                        child: const Icon(Icons.circle,
                            color: ApplicationColors.darkOrange, size: 13),
                      )
                    : "$status" == 'NOT_REPORTING'
                        ? Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  ApplicationColors.lightBlue2.withOpacity(0.3),
                            ),
                            padding: const EdgeInsets.all(1),
                            child: const Icon(Icons.circle,
                                color: ApplicationColors.lightBlue2, size: 13),
                          )
                        : "$status" == 'NO_DATA'
                            ? Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ApplicationColors.lightBlack
                                      .withOpacity(0.3),
                                ),
                                padding: const EdgeInsets.all(1),
                                child: const Icon(Icons.circle,
                                    color: ApplicationColors.lightBlack,
                                    size: 13),
                              )
                            : "$status" == "--"
                                ? Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ApplicationColors.lightBlack
                                          .withOpacity(0.3),
                                    ),
                                    padding: const EdgeInsets.all(1),
                                    child: const Icon(Icons.circle,
                                        color: ApplicationColors.lightBlack,
                                        size: 13),
                                  )
                                : Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ApplicationColors.lightRed2
                                          .withOpacity(0.3),
                                    ),
                                    padding: const EdgeInsets.all(1),
                                    child: const Icon(Icons.circle,
                                        color: ApplicationColors.lightRed2,
                                        size: 13),
                                  );
  }

  IconsDefault({
    BuildContext? context,
    IconData? image,
    Color? color,
  }) {
    return Container(
      //margin: EdgeInsets.only(right: 3),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context!).cardColor,
        boxShadow: [
          BoxShadow(
            offset: const Offset(1, 13),
            blurRadius: 10,
            color: Colors.black.withOpacity(.1),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).primaryColorLight,
        ),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Icon(
        image,
        // width: 13,
        size: 13,
        color: color,
      ),
    );
  }

  Padding vehicleCategory({
    Function()? onTap,
    String? data,
    String? name,
    BuildContext? context,
    Color? color,
    bool isSelected = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context!).cardColor,
            borderRadius: BorderRadius.circular(6.35),
            border: isSelected ? Border.all(color: color!, width: 2) : null,

          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                getVehicleImage(name),
                width: 24,
              ),
              Center(
                child: Text(
                  data ?? "N/A",
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Poppins-Bold',
                    color: isSelected ? color : Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Center(
                child: Text(
                  name ?? "N/A",
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Poppins-Regular',
                    color: isSelected ? color : Colors.black,
                  ),
                ),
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
      case 'Stop':
        return AppImages.idleVehicles;
      case 'Offline':
        return AppImages.offlineVehicles;
      case 'Idle':
        return AppImages.notReportingVehicles;
      case 'Blocked':
        return AppImages.blockedVehicles;
      default:
        return AppImages.allVehicles; // fallback
    }
  }
}
