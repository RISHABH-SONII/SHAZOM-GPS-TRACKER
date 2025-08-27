import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../theme/app_colors.dart';
import '../Geofences_module_controller/Geofences_module_controller.dart';
import 'add_geofence_buttomsheet.dart';

class GeofencesModulePage extends StatelessWidget {
  final GeofencesModuleController controller = Get.put(GeofencesModuleController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f8f8),
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        titleSpacing: 6,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_ios, size: 24, color: Colors.white),
        ),
        title: const Text(
          "Geofencing",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
      ),
      body: Obx(() {
        if (controller.geofenceList.isEmpty) {
          return Container(
            width: double.infinity,
            color: const Color(0xfff8f8f8),
            child: const Center(
              child: Text(
                'No Geofence data found',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ),
          );
        } else {
          return Stack(
            children: [
              // Mock map background
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  image: const DecorationImage(
                    image: NetworkImage('https://via.placeholder.com/400x600/E0E0E0/9E9E9E?text=Map+View'),
                    fit: BoxFit.cover,
                    opacity: 0.3,
                  ),
                ),
              ),
              // Geofence list overlay
              ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.geofenceList.length,
                itemBuilder: (context, index) {
                  final geofence = controller.geofenceList[index];
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: ApplicationColors.greyC4C4)),
                    margin: const EdgeInsets.only(bottom: 8),
                    borderOnForeground: true,
                    child: ListTile(
                      onTap: () {
                        controller.togglePolygonMode(true);
                        showGeofenceBottomSheet(context);
                      },
                      title: Text(
                        geofence.name,
                        style: TextStyle(fontSize: 15, color: ApplicationColors.lightRed),
                      ),
                      subtitle: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 13,
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Text(
                            '${geofence.date ?? ''}',
                            style: TextStyle(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: ApplicationColors.lightRed,
                              size: 23,
                            ),
                            onPressed: () {},
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 23, color: ApplicationColors.lightRed),
                            onPressed: () => controller.removeGeofence(geofence.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        }
      }),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3), // shadow color
              blurRadius: 8, // soften shadow
              spreadRadius: 2, // extend shadow
              offset: const Offset(0, 4), // move shadow down-right
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: FloatingActionButton(
            onPressed: () {
              _showGeofenceBottomSheet(context);
            },
            backgroundColor: ApplicationColors.lightRed, // lightRed equivalent
            elevation: 0, // we handle shadow via BoxDecoration
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ),
    );
  }

  void _showGeofenceBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.35,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Close and Menu icons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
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
                      icon: const Icon(Icons.close, size: 28),
                      onPressed: () => Get.back(),
                    ),
                  ),
                  Container(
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
                      icon: const Icon(Icons.save_outlined, size: 28),
                      onPressed: () {
                        controller.addGeofence(controller.nameController.text, controller.polygonPoints);
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Name field
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextField(
                          controller: controller.nameController,
                          decoration: InputDecoration(
                            labelText: "Name (Required)",
                            errorText: controller.nameError.value,
                          ),
                        ),
                      )),
                ],
              ),
            ),

            const SizedBox(height: 5),

            // Select Polygon Color
            Obx(() => Container(
                  width: 350,
                  height: 5,
                  decoration: BoxDecoration(
                    color: controller.selectedPolygonColor.value,
                    shape: BoxShape.rectangle,
                  ),
                )),
            InkWell(
              onTap: () => _showColorPicker(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  height: 50,
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: ApplicationColors.lightRed.withOpacity(0.05),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Polygon Color',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Add Geofence
            InkWell(
              onTap: () {
                controller.togglePolygonMode(false);
                showGeofenceBottomSheet(context);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  height: 50,
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: ApplicationColors.lightRed.withOpacity(0.05),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Add Geofence',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showColorPicker(BuildContext context) {
    final GeofencesModuleController controller = Get.find<GeofencesModuleController>();
    final TextEditingController hexController = TextEditingController();

    Widget _buildColorSlider(String label, double value, Color color, Function(double) onChanged, BuildContext context) {
      return Row(
        children: [
          // Value display
          Container(
            width: 40,
            alignment: Alignment.centerRight,
            child: Text(
              value.toInt().toString(),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(width: 15),

          // Slider
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                activeTrackColor: color,
                inactiveTrackColor: color.withOpacity(0.3),
                thumbColor: color,
                overlayColor: color.withOpacity(0.2),
              ),
              child: Slider(
                value: value,
                min: 0,
                max: 255,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      );
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(),
        contentPadding: const EdgeInsets.all(0),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Color preview
            Obx(() => Container(
                  width: double.infinity,
                  height: 100,
                  decoration: BoxDecoration(
                    color: controller.selectedPolygonColor.value,
                  ),
                )),

            const SizedBox(height: 15),

            // Red Slider
            Obx(() => _buildColorSlider('R', controller.redValue.value, Colors.red, controller.updateRedValue, context)),

            const SizedBox(height: 20),

            // Green Slider
            Obx(() => _buildColorSlider('G', controller.greenValue.value, Colors.green, controller.updateGreenValue, context)),

            const SizedBox(height: 20),

            // Blue Slider
            Obx(() => _buildColorSlider('B', controller.blueValue.value, Colors.blue, controller.updateBlueValue, context)),

            const SizedBox(height: 15),

            // Hex input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '# ',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: hexController,
                      decoration: InputDecoration(
                        border: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.orange, width: 2),
                        ),
                        hintText: '9B9B9B',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                      ),
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                      onChanged: (value) {
                        controller.updateColorFromHex(value);
                      },
                    ),
                  ),
                  // Select Button
                  Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: SizedBox(
                      width: 120,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () {
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: const RoundedRectangleBorder(),
                          elevation: 2,
                        ),
                        child: const Text(
                          'SELECT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
          ],
        ),
      ),
    );
  }

  void _showAddGeofenceDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Geofence'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Geofence Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tap on the map to create polygon points',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                // Mock coordinates for demo
                List<LatLng> mockCoordinates = [
                  const LatLng(23.2599, 77.4126),
                  const LatLng(23.2699, 77.4226),
                  const LatLng(23.2799, 77.4126),
                  const LatLng(23.2699, 77.4026),
                ];
                controller.addGeofence(nameController.text.trim(), mockCoordinates);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
