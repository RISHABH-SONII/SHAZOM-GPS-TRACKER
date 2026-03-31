import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:shazomgps/app/theme/app_colors.dart';
import '../Geofences_module_controller/add_edit_geofence_controller.dart';

class AddEditGeofencePage extends StatelessWidget {
  AddEditGeofencePage({super.key});

  final AddEditGeofenceController controller =
      Get.find<AddEditGeofenceController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // ── Full-screen Google Map ──────────────────────────────────────
          Obx(() => GoogleMap(
                onMapCreated: controller.onMapCreated,
                initialCameraPosition: controller.cameraPosition.value,
                onTap: controller.onMapTapped,
                markers: controller.markers.toSet(),
                polygons: controller.polygons.toSet(),
                circles: controller.circles.toSet(),
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
              )),

          // ── Top bar ────────────────────────────────────────────────────
          _buildTopBar(context),

          // ── Bottom panel ───────────────────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomPanel(controller: controller),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              // Back button
              _CircleButton(
                icon: Icons.arrow_back_ios_new,
                onTap: () => Get.back(),
              ),

              const SizedBox(width: 10),

              // Title
              Expanded(
                child: Obx(() => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        controller.isEditMode.value
                            ? 'Edit Geofence'
                            : 'Add Geofence',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: ApplicationColors.darkBlack,
                        ),
                      ),
                    )),
              ),

              const SizedBox(width: 10),

              // Save button
              Obx(() => controller.isSaving.value
                  ? Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: ApplicationColors.lightRed,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : _CircleButton(
                      icon: Icons.check,
                      color: ApplicationColors.lightRed,
                      iconColor: Colors.white,
                      onTap: controller.save,
                    )),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Bottom sliding panel ────────────────────────────────────────────────────

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({required this.controller});
  final AddEditGeofenceController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // handle bar
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Shape toggle ──────────────────────────────────────
                _ShapeToggle(controller: controller),
                const SizedBox(height: 14),

                // ── Name field ────────────────────────────────────────
                Obx(() => TextField(
                      controller: controller.nameController,
                      decoration: InputDecoration(
                        labelText: 'Geofence Name *',
                        errorText: controller.nameError.value.isEmpty
                            ? null
                            : controller.nameError.value,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                      ),
                      onChanged: (_) {
                        if (controller.nameError.value.isNotEmpty) {
                          controller.nameError.value = '';
                        }
                      },
                    )),
                const SizedBox(height: 12),

                // ── Circle-only: radius control ───────────────────────
                Obx(() => controller.isPolygonMode.value
                    ? _PolygonControls(controller: controller)
                    : _CircleControls(controller: controller)),

                const SizedBox(height: 12),

                // ── Color picker row ──────────────────────────────────
                _ColorPickerRow(controller: controller),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shape toggle ────────────────────────────────────────────────────────────

class _ShapeToggle extends StatelessWidget {
  const _ShapeToggle({required this.controller});
  final AddEditGeofenceController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isPolygon = controller.isPolygonMode.value;
      return Row(
        children: [
          _ToggleChip(
            label: 'Circle',
            icon: Icons.circle_outlined,
            selected: !isPolygon,
            onTap: () => controller.toggleMode(false),
          ),
          const SizedBox(width: 10),
          _ToggleChip(
            label: 'Polygon',
            icon: Icons.pentagon_outlined,
            selected: isPolygon,
            onTap: () => controller.toggleMode(true),
          ),
        ],
      );
    });
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? ApplicationColors.lightRed
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? ApplicationColors.lightRed
                : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Circle radius controls ───────────────────────────────────────────────────

class _CircleControls extends StatelessWidget {
  const _CircleControls({required this.controller});
  final AddEditGeofenceController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Radius',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ApplicationColors.darkBlack),
            ),
            const Spacer(),
            // Editable radius text
            SizedBox(
              width: 70,
              child: TextField(
                controller: controller.radiusTextController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  suffixText: 'm',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 8),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onSubmitted: controller.updateRadiusFromText,
              ),
            ),
          ],
        ),
        Obx(() => SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: ApplicationColors.lightRed,
                thumbColor: ApplicationColors.lightRed,
                inactiveTrackColor:
                    ApplicationColors.lightRed.withValues(alpha: 0.2),
                overlayColor:
                    ApplicationColors.lightRed.withValues(alpha: 0.1),
              ),
              child: Slider(
                value: controller.circleRadius.value.clamp(50.0, 50000.0),
                min: 50,
                max: 50000,
                divisions: 999,
                onChanged: controller.updateRadiusFromSlider,
              ),
            )),
        Obx(() => Text(
              'Tap on map to reposition center  •  ${controller.circleRadius.value.toInt()} m radius',
              style:
                  TextStyle(fontSize: 11, color: Colors.grey[500]),
            )),
      ],
    );
  }
}

// ── Polygon controls ─────────────────────────────────────────────────────────

class _PolygonControls extends StatelessWidget {
  const _PolygonControls({required this.controller});
  final AddEditGeofenceController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = controller.polygonPoints.length;
      return Row(
        children: [
          Icon(Icons.info_outline, size: 14, color: Colors.grey[500]),
          const SizedBox(width: 6),
          Text(
            count < 3
                ? 'Tap map to add points (${3 - count} more needed)'
                : '$count points  •  polygon ready',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const Spacer(),
          if (count > 0)
            TextButton.icon(
              onPressed: controller.undoLastPoint,
              icon: const Icon(Icons.undo, size: 16),
              label: const Text('Undo', style: TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(
                foregroundColor: ApplicationColors.lightRed,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          if (count > 0)
            TextButton.icon(
              onPressed: controller.clearPolygon,
              icon: const Icon(Icons.clear, size: 16),
              label: const Text('Clear', style: TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey[600],
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
        ],
      );
    });
  }
}

// ── Color picker row ─────────────────────────────────────────────────────────

class _ColorPickerRow extends StatelessWidget {
  const _ColorPickerRow({required this.controller});
  final AddEditGeofenceController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Color',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ApplicationColors.darkBlack),
        ),
        const SizedBox(width: 12),
        // Color preview swatch
        Obx(() => GestureDetector(
              onTap: () => _showColorDialog(context),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: controller.selectedColor.value,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey[300]!),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            )),
        const SizedBox(width: 10),
        // Hex display
        Obx(() => Text(
              _hexLabel(controller.selectedColor.value),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontFamily: 'monospace',
              ),
            )),
        const Spacer(),
        TextButton(
          onPressed: () => _showColorDialog(context),
          style: TextButton.styleFrom(
            foregroundColor: ApplicationColors.lightRed,
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Change', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }

  String _hexLabel(Color c) {
    final r = (c.r * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final g = (c.g * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final b = (c.b * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    return '#${(r + g + b).toUpperCase()}';
  }

  void _showColorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _ColorPickerDialog(controller: controller),
    );
  }
}

// ── Color picker dialog ──────────────────────────────────────────────────────

class _ColorPickerDialog extends StatelessWidget {
  const _ColorPickerDialog({required this.controller});
  final AddEditGeofenceController controller;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Preview bar
          Obx(() => ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: Container(
                  width: double.infinity,
                  height: 80,
                  color: controller.selectedColor.value,
                ),
              )),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Obx(() => _buildSliderRow('R', controller.redValue.value,
                    Colors.red, controller.updateRedValue, context)),
                const SizedBox(height: 12),
                Obx(() => _buildSliderRow('G', controller.greenValue.value,
                    Colors.green, controller.updateGreenValue, context)),
                const SizedBox(height: 12),
                Obx(() => _buildSliderRow('B', controller.blueValue.value,
                    Colors.blue, controller.updateBlueValue, context)),
                const SizedBox(height: 16),
                // Hex input row
                Row(
                  children: [
                    const Text('#',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: controller.hexController,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9a-fA-F]')),
                          LengthLimitingTextInputFormatter(6),
                        ],
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'FF9800',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                        ),
                        onChanged: controller.updateColorFromHex,
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ApplicationColors.lightRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderRow(String label, double value, Color trackColor,
      void Function(double) onChanged, BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          child: Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: trackColor,
                  fontSize: 13)),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 32,
          child: Text(value.toInt().toString(),
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 7),
              activeTrackColor: trackColor,
              inactiveTrackColor: trackColor.withValues(alpha: 0.25),
              thumbColor: trackColor,
              overlayShape: SliderComponentShape.noOverlay,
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
}

// ── Small reusable circle icon button ────────────────────────────────────────

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
    this.iconColor = ApplicationColors.darkBlack,
  });
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }
}
