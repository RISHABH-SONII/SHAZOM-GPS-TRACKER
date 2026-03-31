import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/routes/app_pages.dart';

import '../../../theme/app_colors.dart';
import '../Geofences_module_controller/Geofences_module_controller.dart';

class GeofencesModulePage extends StatelessWidget {
  GeofencesModulePage({super.key});

  final GeofencesModuleController controller =
      Get.put(GeofencesModuleController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f8f8),
      appBar: AppBar(
        backgroundColor: ApplicationColors.lightRed,
        titleSpacing: 6,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(Icons.arrow_back_ios,
              size: 24, color: Colors.white),
        ),
        title: const Text(
          'Geofencing',
          style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: Colors.white),
        ),
      ),
      body: Obx(() {
        if (!controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
                color: ApplicationColors.lightRed),
          );
        }
        if (controller.geofenceList.isEmpty) {
          return const Center(
            child: Text(
              'No geofences found.\nTap + to add one.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.geofenceList.length,
          itemBuilder: (context, index) {
            final geofence = controller.geofenceList[index];
            final isCircle =
                (geofence.type ?? 'polygon').toLowerCase() == 'circle';
            final colorHex = geofence.polygonColor ?? '#FF9800';

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(
                    color: ApplicationColors.greyC4C4),
              ),
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                leading: _ColorDot(hex: colorHex),
                title: Text(
                  geofence.name ?? '',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: ApplicationColors.lightRed),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 3),
                    // Type badge
                    _TypeBadge(isCircle: isCircle),
                    const SizedBox(height: 4),
                    // Created date
                    Row(
                      children: [
                        const Icon(Icons.access_time,
                            size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(geofence.createdAt),
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Edit
                    IconButton(
                      icon: const Icon(Icons.edit,
                          color: ApplicationColors.lightRed, size: 22),
                      tooltip: 'Edit',
                      onPressed: () async {
                        final refreshed = await Get.toNamed(
                          Routes.addEditGeofenceScreen,
                          arguments: {
                            'isEdit': true,
                            'geofence': geofence,
                          },
                        );
                        if (refreshed == true) {
                          controller.getGeofenceList();
                        }
                      },
                    ),
                    // Delete
                    IconButton(
                      icon: const Icon(Icons.delete,
                          color: ApplicationColors.lightRed, size: 22),
                      tooltip: 'Delete',
                      onPressed: () =>
                          _confirmDelete(context, '${geofence.id}'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final refreshed = await Get.toNamed(
            Routes.addEditGeofenceScreen,
            arguments: {
              'isEdit': false,
              'lat': controller.lat,
              'lng': controller.lng,
            },
          );
          if (refreshed == true) {
            controller.getGeofenceList();
          }
        },
        backgroundColor: ApplicationColors.lightRed,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}';
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Geofence'),
        content: const Text(
            'Are you sure you want to delete this geofence?'),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.removeGeofence(id);
            },
            style: TextButton.styleFrom(
                foregroundColor: ApplicationColors.lightRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ── Small colored circle showing geofence color ──────────────────────────────

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.hex});
  final String hex;

  @override
  Widget build(BuildContext context) {
    Color color;
    try {
      final clean = hex.replaceAll('#', '');
      color = Color(int.parse('FF$clean', radix: 16));
    } catch (_) {
      color = Colors.orange;
    }
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: Icon(
        Icons.place,
        color: color,
        size: 18,
      ),
    );
  }
}

// ── Circle / Polygon type badge ───────────────────────────────────────────────

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.isCircle});
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isCircle
            ? Colors.blue.withValues(alpha: 0.1)
            : Colors.teal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCircle
              ? Colors.blue.withValues(alpha: 0.4)
              : Colors.teal.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCircle ? Icons.circle_outlined : Icons.pentagon_outlined,
            size: 11,
            color: isCircle ? Colors.blue : Colors.teal,
          ),
          const SizedBox(width: 4),
          Text(
            isCircle ? 'Circle' : 'Polygon',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isCircle ? Colors.blue : Colors.teal,
            ),
          ),
        ],
      ),
    );
  }
}
