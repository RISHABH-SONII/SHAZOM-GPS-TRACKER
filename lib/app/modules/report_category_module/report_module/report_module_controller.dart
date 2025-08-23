import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shazomgps/app/data_models/raise_ticket_model/vehicle_model.dart';

class ReportModuleController extends GetxController {



  // Top bar
  final RxString reportName = 'N/A'.obs;

  // Export popup
  final RxBool showPopupMenu = false.obs;
  final RxString popupSelectedOption = ''.obs;

  // “Fake” input in the pill
  final TextEditingController searchTextFieldController = TextEditingController();

  // Dialog search field
  final TextEditingController vehicleSearchController = TextEditingController();

  // Persisted selected vehicles
  final RxList<Vehicle> selectedVehicles = <Vehicle>[].obs;

  // For observing filtered list in dialog
  final RxList<Vehicle> filteredVehicles = <Vehicle>[].obs;

  // Full master list (replace with API data)
  final List<Vehicle> availableVehicles = [
    Vehicle(id: '1', number: 'TN37BR5099', type: '', location: ''),
    Vehicle(id: '2', number: 'MH12RK8741', type: '', location: ''),
    Vehicle(id: '3', number: 'BR09GB6140', type: '', location: ''),
    Vehicle(id: '4', number: 'UP66V2733', type: 'TIAGO', location: ''),
    Vehicle(id: '5', number: 'Truck', type: '', location: ''),
    Vehicle(id: '6', number: 'Lec', type: '', location: '6921'),
    Vehicle(id: '7', number: 'LEE3804', type: '', location: ''),
    Vehicle(id: '8', number: 'MP17G2865', type: '', location: ''),
    Vehicle(id: '9', number: '5612', type: '', location: ''),
    Vehicle(id: '10', number: '68080', type: '', location: ''),
    Vehicle(id: '11', number: 'KL45Q8460', type: '', location: ''),
  ];

  final RxString selectedPeriod = ''.obs;

  final List reportPeriod = [
    'Today',
    'Yesterday',
    'Week',
    'Month'
  ];

  final DateFormat _fmt = DateFormat("dd MMM yyyy hh:mm a");

  // Keep canonical DateTimes
  final Rx<DateTime> fromDateTime = DateTime.now().obs;
  final Rx<DateTime> toDateTime   = DateTime.now().obs;

  // Text shown in UI (kept in sync below)
  final RxString fromDate = ''.obs;
  final RxString toDate   = ''.obs;

  // final RxString fromDate = DateFormat("dd MMM yyyy hh:mm a").format(DateTime.now()).obs;
  // final RxString toDate = DateFormat("dd MMM yyyy hh:mm a").format(DateTime.now()).obs;

  @override
  void onInit() {
    super.onInit();
    // safer args extraction
    final args = Get.arguments;
    final String? name = (args is Map) ? args['reportCategory'] as String? : null;
    reportName.value = (name == null || name.trim().isEmpty) ? 'N/A' : name.trim();

    // initialize filtered list
    filteredVehicles.assignAll(availableVehicles);

    fromDate.value = _fmt.format(fromDateTime.value);
    toDate.value   = _fmt.format(toDateTime.value);
  }

  @override
  void onClose() {
    searchTextFieldController.dispose();
    vehicleSearchController.dispose();
    super.onClose();
  }

  // Search filter used by dialog input
  void filterVehicles(String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) {
      filteredVehicles.assignAll(availableVehicles);
      return;
    }
    filteredVehicles.assignAll(
      availableVehicles.where((v) =>
      v.number.toLowerCase().contains(query) ||
          v.type.toLowerCase().contains(query) ||
          v.location.toLowerCase().contains(query),
      ),
    );
  }

  // Open the dialog
  Future<void> showVehicleSelectionDialog() async {
    vehicleSearchController.clear();
    filterVehicles(''); // reset to full list

    // Build a local set of selected ids from persisted selection
    final initiallySelectedIds = selectedVehicles.map((e) => e.id).toSet();

    const dialogColor = Color(0xffF84A67);

    await Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 60),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(20),
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              // local, mutable set drives check UI
              final Set<String> selectedIds = initiallySelectedIds;

              return Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() => selectedIds.clear());
                          },
                          child: const Text(
                            'Clear All',
                            style: TextStyle(
                              color: dialogColor, fontSize: 16, fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: dialogColor, width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: vehicleSearchController,
                      onChanged: filterVehicles,
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // List (reacts to filtering)
                  Expanded(
                    child: Obx(() => ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filteredVehicles.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final v = filteredVehicles[i];
                        final isSelected = selectedIds.contains(v.id);

                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                selectedIds.remove(v.id);
                              } else {
                                selectedIds.add(v.id);
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                // square checkbox
                                Container(
                                  width: 24, height: 24,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: isSelected ? dialogColor : Colors.grey.shade600, width: 2),
                                    borderRadius: BorderRadius.circular(4),
                                    color: isSelected ? dialogColor : Colors.transparent,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    v.displayText,
                                    style: const TextStyle(
                                        fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )),
                  ),

                  // Buttons
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: () => Get.back(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: dialogColor, foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                                elevation: 0,
                              ),
                              child: const Text('CANCEL',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 1)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: () {
                                // Persist chosen items
                                final chosen = availableVehicles
                                    .where((v) => selectedIds.contains(v.id))
                                    .toList();
                                selectedVehicles.assignAll(chosen);

                                // Update pill text
                                searchTextFieldController.text =
                                    chosen.map((e) => e.number).join(', ');

                                Get.back();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: dialogColor, foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                                elevation: 0,
                              ),
                              child: const Text('Apply',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  // ---- Pickers ----
  Future<void> pickFromDateTime(BuildContext context) async {
    final d0 = fromDateTime.value;
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: d0,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select date',
    );
    if (date == null) return;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(d0),
      helpText: 'Select time',
    );
    if (time == null) return;

    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    fromDateTime.value = dt;
    fromDate.value = _fmt.format(dt);
  }

  Future<void> pickToDateTime(BuildContext context) async {
    final d0 = toDateTime.value;
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: d0,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select date',
    );
    if (date == null) return;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(d0),
      helpText: 'Select time',
    );
    if (time == null) return;

    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    toDateTime.value = dt;
    toDate.value = _fmt.format(dt);
  }

// (keep your other code: vehicles, dialog, filtering, etc.)

}
