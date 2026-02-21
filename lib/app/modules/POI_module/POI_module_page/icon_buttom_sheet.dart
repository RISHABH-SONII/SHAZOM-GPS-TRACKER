import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

import '../POI_module_controller/POI_module_controller.dart';

void showIconsListBottomSheet(BuildContext context) {
  final PoiModuleController controller = Get.put(PoiModuleController());
  bool isListMode = false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      height: MediaQuery.of(context).size.height,
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 13, top: 15, bottom: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.close,
                    weight: 4,
                  ),
                  onPressed: () => Get.back(),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: GridView.builder(
                  itemCount: controller.icons.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isListMode ? 1 : 6, // 👈 5 per row (like your screenshot)
                    childAspectRatio: isListMode ? 5 : 1,
                    crossAxisSpacing: 17, // spacing between columns
                    mainAxisSpacing: 17, // spacing between rows
                  ),
                  itemBuilder: (context, index) {
                    final icon = controller.icons[index];
                    return InkWell(
                      onTap: () {
                        debugPrint(">>>>>>>>${index}");
                        debugPrint(controller.icons[index].toString());
                        debugPrint(controller.icons[4].toString());
                        Get.back();
                      },
                      child: Container(
                        decoration: BoxDecoration(border: Border.all(color: ApplicationColors.greyC4C4), borderRadius: BorderRadius.circular(50)),
                        alignment: Alignment.center,
                        child: Icon(
                          icon['icon'],
                          size: 28,
                          color: Colors.black,
                        ),
                      ),
                    );
                  },
                ),
              ),
            )
          ],
        ),
      ),
    ),
  );
}
