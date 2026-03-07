import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lottie/lottie.dart' as lottie;
import 'package:shazomgps/app/data_models/device_history/device_history_model.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart'
    as vehicle_response;
import 'package:shazomgps/app/modules/track_vehicle_module/components/playback_page/playback_page_controller.dart';
import 'package:shazomgps/app/routes/app_pages.dart';
import 'package:table_calendar/table_calendar.dart';

class PlaybackPageScreen extends StatefulWidget {
  final int? deviceId;
  final String? vehicleName;
  final vehicle_response.DeviceData? info;

  const PlaybackPageScreen({super.key, this.deviceId, this.vehicleName, this.info});

  @override
  State<PlaybackPageScreen> createState() => _PlaybackPageScreenState();
}

class _PlaybackPageScreenState extends State<PlaybackPageScreen> {
  final controller = Get.put(PlaybackPageController());
  bool _hasShownInitialCalendar = false;
  late ScrollController _dateListScrollController;
  // Debounce timer — prevents stacked API calls when the user taps through
  // the date chip strip quickly (Issue #6).
  Timer? _dateSelectDebounce;

  @override
  void initState() {
    super.initState();

    // Initialize scroll controller
    _dateListScrollController = ScrollController();

    // Set deviceId and vehicleName immediately if provided
    if (widget.deviceId != null) {
      controller.deviceId = widget.deviceId;
      debugPrint("PlaybackPageScreen - Device ID set from widget: ${widget.deviceId}");
    }
    if (widget.vehicleName != null) {
      controller.vehicleName.value = widget.vehicleName!;
      debugPrint("PlaybackPageScreen - Vehicle name set from widget: ${widget.vehicleName}");
    }
    if (widget.info != null) {
      controller.info?.value = widget.info!;
      debugPrint("PlaybackPageScreen - Vehicle name set from widget: ${widget.vehicleName}");
    }

    // Auto-load today's playback data — no calendar pop-up on first open.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasShownInitialCalendar) {
        _hasShownInitialCalendar = true;
        controller.getPlayBackHistory(deviceId: controller.deviceId);
      }
    });
  }

  @override
  void dispose() {
    _dateSelectDebounce?.cancel();
    _dateListScrollController.dispose();
    super.dispose();
  }

  // Method to scroll to selected date
  void _scrollToSelectedDate() {
    if (controller.dateList.isEmpty) return;

    // Find the index of the selected date
    int selectedIndex = -1;
    for (int i = 0; i < controller.dateList.length; i++) {
      final date = controller.dateList[i];
      if (date.day == controller.selectedDate.value.day &&
          date.month == controller.selectedDate.value.month &&
          date.year == controller.selectedDate.value.year) {
        selectedIndex = i;
        break;
      }
    }

    if (selectedIndex != -1 && _dateListScrollController.hasClients) {
      // Calculate the position to center the selected item
      final itemWidth = 68.0; // 60 + 8 margin
      final screenWidth = MediaQuery.of(context).size.width;
      final targetOffset =
          (selectedIndex * itemWidth) - (screenWidth / 2) + (itemWidth / 2);

      _dateListScrollController.animateTo(
        targetOffset.clamp(0.0, _dateListScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          centerTitle: true,
          leading: InkWell(
           onTap: (){
             Get.back(closeOverlays: true);
           },
            child: const Icon(
              Icons.arrow_back_ios,
              size: 24,
            ),
          ),
          title: Obx(
            () => Text(
              controller.vehicleName.value,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          // bottom: PreferredSize(
          //     preferredSize: const Size(double.infinity, 50), child: _timeSpeedInfoBar()),
        ),
        body: Stack(children: [
          Obx(
            () => Center(
              child: controller.isLoading.value
                  ? lottie.Lottie.asset(
                      'assets/images/map_search.json',
                    )
                  : _mapWidget(),
            ),
          ),
          _buildMapControls(),
          _sheet()
        ]),
      ),
    );
  }

  Widget _mapWidget() {
    return Obx(
      () => GoogleMap(

        onMapCreated: controller.onMapCreated,
        initialCameraPosition: controller.initialPosition,
        mapType: controller.mapType.value,
        markers: controller.markers.value,
        polylines: controller.polylines.value,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: true,
        mapToolbarEnabled: false,
        padding: const EdgeInsets.only(bottom: 250, right: 10),
      ),
    );
  }

  Widget _sheet() {
    return Obx(
      () => controller.isLoading.value
          ? const SizedBox.shrink()
          : DraggableScrollableSheet(
              initialChildSize: 0.4,
              minChildSize: 0.1,
              maxChildSize: 0.7,
              builder: (context, scrollController) {
                return Container(
                    decoration: const BoxDecoration(
                      color: Color(0xffffffff),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                    ),
                    child: CustomScrollView(
                      controller: scrollController,
                      slivers: [
                        SliverToBoxAdapter(
                          child: _infoContainer(),
                        ),
                        SliverToBoxAdapter(
                          child: _bottomRow(context),
                        ),
                        SliverToBoxAdapter(
                          child: _tripHistoryListWidget(),
                        ),
                      ],
                    ));
              },
            ),
    );
  }

  Widget _buildMapControls() {
    return Positioned(
      top: 40,
      right: 20,
      child: Column(
        children: [
          GestureDetector(
            onTap: controller.switchMapType,
            child: Container(
              width: 45,
              height: 45,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Obx(
                () => Icon(
                    controller.mapType.value == MapType.normal
                        ? Icons.layers_outlined
                        : Icons.map,
                    color: Colors.grey[700],
                    size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tripHistoryListWidget() {
    return Obx(() {
      if (controller.historyListItems.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Recent History',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[100]!, width: 1),
                ),
                child: const Center(
                  child: Text(
                    'No history data available',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Recent History',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...controller.historyListItems
                .map((item) => _buildHistoryItemWithNavigation(item)),
          ],
        ),
      );
    });
  }

  // Add method to show calendar bottom sheet
  void _showCalendarBottomSheet(BuildContext context) {

    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Padding(

        padding: EdgeInsets.only(bottom: bottomPadding),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.6 + bottomPadding,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Calendar
              Expanded(
                child: Obx(() => TableCalendar(
                  firstDay: DateTime.utc(2000, 1, 1),
                  lastDay: DateTime.now(),
                  focusedDay: controller.focusedDay.value,
                  selectedDayPredicate: (day) =>
                      isSameDay(controller.selectedDate.value, day),
                  onDaySelected: (selected, focused) {
                    controller.updateSelectedDate(selected);
                  },
                  calendarStyle: const CalendarStyle(
                    selectedDecoration: BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    isTodayHighlighted: false,
                  ),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                  ),
                )),
              ),


              Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 16 + bottomPadding),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Use the sheet's own context so the bottom sheet
                      // is popped correctly without affecting the page below.
                      Navigator.of(sheetContext).pop();
                      controller.getPlayBackHistory(
                          deviceId: controller.deviceId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'OK',

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }




  Widget _infoContainer() {
    return Card(
      elevation: 0.4,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 15),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(23)),
          gradient: LinearGradient(
            begin: Alignment.topCenter, // Start of the gradient
            end: Alignment.bottomCenter, // End of the gradient
            colors: [
              Color(0xffc5e7fd),
              Color(0xfff3faff),
              //Colors.cyan[50]!,
            ],
          ),
        ),
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
              Text(
                controller.vehicleName.value,
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.blue.withValues(alpha: 0.5),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(
                height: 5,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Current Time
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.access_time_outlined,
                            size: 18, color: Colors.black),
                        const SizedBox(width: 5),
                        Text(
                          controller.currentTime.value,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.cyan),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // Current Speed
                  Row(
                    children: [
                      const Icon(Icons.speed, size: 18, color: Colors.black),
                      const SizedBox(width: 4),
                      Text(
                        "${controller.currentSpeed.value.toStringAsFixed(1)} km/h",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.cyan,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _playControlSection(),
              _circlePlayButton(),
              Flexible(child: _speedControlSection()),
            ],
          ),
          // Date list widget
          _dateListWidget(),
          _todayTripDetails()
        ],
      ),
    );
  }

  Widget _speedControlSection() {
    return Obx(
      () => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _speedSlider(),
          const SizedBox(width: 10),
          // Divider
          Container(
            height: 30,
            width: 1,
            color: Colors.blue.withValues(alpha: 0.3),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.directions_car, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    controller.vehicleName.value,
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: Colors.blue.withValues(alpha: 0.5),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }

  Widget _playControlSection() {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black,
          boxShadow: [
            BoxShadow(
              color: (controller.isPlaying.value ? Colors.grey : Colors.grey)
                  .withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IconButton(
          icon: Icon(
            controller.isPlaying.value ? Icons.pause : Icons.play_arrow_outlined,
            color: Colors.white,
            size: 32,
          ),
          onPressed: () {
            if (controller.isPlaying.value) {
              controller.stopPlayback();
            } else {
              controller.startPlayback();
            }
          },
        ),
      ),
    );
  }

  Widget _speedSlider() {
    return Obx(
      () => SizedBox(
        width: controller.isPlaying.value ? 140 : 190,
        child: Column(
          // crossAxisAlignment: CrossAxisAlignment.start,
          // mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SliderTheme(
              data: SliderTheme.of(Get.context!).copyWith(
                trackHeight: 10,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                activeTrackColor: Colors.blue,
                inactiveTrackColor: Colors.grey.shade300,
                thumbColor: Colors.blue,
                overlayColor: Colors.blue.withValues(alpha: 0.2),
                valueIndicatorColor: Colors.blue,
                tickMarkShape: SliderTickMarkShape.noTickMark,
              ),
              child: Slider(
                value: controller.playbackSpeed.value.toDouble(),
                min: 0,
                max: 6,
                divisions: 6,
                activeColor: Colors.blue,
                inactiveColor: Colors.blue.shade100,
                label: "${controller.playbackSpeed.value}x",
                onChanged: (value) {
                  // Update the reactive value immediately so the label and
                  // tick marks reflect the new speed while dragging.
                  int newValue = value.round();
                  if (newValue < 1) newValue = 1;
                  controller.playbackSpeed.value = newValue;
                  // NOTE: timer restart intentionally moved to onChangeEnd
                  // to avoid stop/start on every tiny drag movement (R2 #11).
                },
                onChangeEnd: (value) {
                  // Restart the timer only once the user lifts their finger.
                  // Firing stopPlayback+startPlayback on every onChanged tick
                  // left a window where both the old and new timers existed
                  // simultaneously, causing double-speed animation (R2 #11).
                  if (controller.isPlaying.value) {
                    controller.stopPlayback();
                    controller.startPlayback();
                  }
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(6, (i) {
                final speed = i + 1;
                return Text(
                  "${speed}x",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: controller.playbackSpeed.value == speed
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: controller.playbackSpeed.value == speed
                        ? Colors.blue
                        : Colors.grey,
                  ),
                );
              }),
            )
          ],
        ),
      ),
    );
  }

  Widget _circlePlayButton() {
    return Obx(
      () => controller.isPlaying.value
          ? Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
              ),
              child: IconButton(
                icon: const Icon(Icons.stop, color: Colors.white, size: 30),
                onPressed: () {
                  if (controller.isPlaying.value) {
                    controller.resetPlayback();
                  }
                },
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _dateListWidget() {
    return Obx(
      () {
        // Scroll to selected date when the list changes or selected date changes
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToSelectedDate();
        });

        return Container(
          margin: const EdgeInsets.only(top: 16),
          height: 50,
          child: Row(
            children: [
              controller.dateList.isEmpty
                  ? Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[100]!, width: 1),
                        ),
                        child: const Text(
                          'Select a date from calendar to view history',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : Expanded(
                      child: ListView.builder(
                        controller:
                            _dateListScrollController, // Use local scroll controller
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.dateList.length,
                        itemBuilder: (context, index) {
                          final date = controller.dateList[index];

                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () {
                                // Update selection + scroll immediately for
                                // instant visual feedback.
                                controller.updateSelectedDate(date);
                                _scrollToSelectedDate();

                                // Debounce the API call so rapid taps through
                                // the date strip don't stack concurrent
                                // getPlayBackHistory() requests (Issue #6).
                                _dateSelectDebounce?.cancel();
                                _dateSelectDebounce = Timer(
                                  const Duration(milliseconds: 400),
                                  () => controller.getPlayBackHistory(
                                      deviceId: controller.deviceId),
                                );
                              },
                              child: Obx(() {
                                // Check if this date is selected by comparing with selectedDate - now inside Obx
                                final isSelected = controller.selectedDate.value.day ==
                                        date.day &&
                                    controller.selectedDate.value.month == date.month &&
                                    controller.selectedDate.value.year == date.year;
                                return Container(
                                  width: 60,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isSelected ? Colors.blue : Colors.grey[90],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.blueAccent
                                          : Colors.grey[200]!,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _getDayAbbreviation(date.weekday),
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.grey[600],
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}',
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : Colors.black,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          );
                        },
                      ),
                    ),
              GestureDetector(
                onTap: () => _showCalendarBottomSheet(context),
                child: Container(
                  width: 60,
                  height: 60,
                  margin: const EdgeInsets.only(left: 5),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  child: const Icon(
                    Icons.calendar_month,
                    color: Colors.black87,
                    size: 30,
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _todayTripDetails() {
    return Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.grey[90],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.grey[200]!,
          ),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Column(
            children: [
              Container(
                width: 25,
                height: 25,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.directions_car,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(
                height: 5,
              ),
              Text(
                controller.moveDuration.value,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              )
            ],
          ),
          Column(
            children: [
              Container(
                width: 25,
                height: 25,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.moving,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(
                height: 5,
              ),
              Text(
                controller.distanceSum.value,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              )
            ],
          ),
          Column(
            children: [
              Container(
                width: 25,
                height: 25,
                decoration: const BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.speed_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(
                height: 5,
              ),
              Text(
                controller.topSpeedDeviceData.value,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              )
            ],
          ),
          Column(
            children: [
              Container(
                width: 25,
                height: 25,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.pause,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(
                height: 5,
              ),
              Text(
                controller.stopDuration.value,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              )
            ],
          ),
        ]));
  }

  String _getDayAbbreviation(int weekday) {
    switch (weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }

  Widget _buildHistoryItemWithNavigation(HistoryListItem item) {
    debugPrint('ITEM MESSAGE : ${item.message ?? "null"} ${item.eventType}');
    return InkWell(
      onTap: () {
        debugPrint('Tapped ${item.eventType} ${item.status}');

        // Use the originalOuterItem reference directly instead of searching by status
        if (item.originalOuterItem != null &&
            item.originalOuterItem!.innerItems.isNotEmpty) {
          final outerItem = item.originalOuterItem!;
          debugPrint(
              'Route tapped ${outerItem.status} with ${outerItem.innerItems.length} inner items');

          // Get device data from historyData if available
          final history =
              controller.historyData.isNotEmpty ? controller.historyData.first : null;

          // Navigate to history route record screen with the specific OuterItem data
          Get.toNamed(Routes.historyRouteRecordScreen, arguments: {
            'id': controller.deviceId,
            'name': controller.vehicleName.value,
            'innerItems': outerItem.innerItems,
            'topSpeed': outerItem.topSpeed,
            'fuelConsumption': outerItem.fuelConsumption,
            'startTime': outerItem.show,
            'stopTime': outerItem.left,
            'routeLength': outerItem.distance,
            'duration': outerItem.time,
            'status': outerItem.status,
            'distanceSum':
                history?.deviceData.distanceSum ?? controller.distanceSum.value,
            'topSpeedDeviceData':
                history?.deviceData.topSpeed ?? controller.topSpeedDeviceData.value,
            'moveDuration':
                history?.deviceData.moveDuration ?? controller.moveDuration.value,
            'stopDuration':
                history?.deviceData.stopDuration ?? controller.stopDuration.value,
            'engineHours': history?.deviceData.engineHours ?? '-',
            'engineIdle': history?.deviceData.engineIdle ?? '-',
            'engineWork': history?.deviceData.engineWork ?? '-',
            'fuelConsumptionDeviceData': history?.deviceData.fuelConsumption ?? '-',
          });
        } else {
          // Add debugging information
          debugPrint('originalOuterItem: ${item.originalOuterItem != null}');
          if (item.originalOuterItem != null) {
            debugPrint('innerItems.length: ${item.originalOuterItem!.innerItems.length}');
          }

          // Fallback: Find the corresponding OuterItems from the historyData
          debugPrint('Falling back to status-based matching for status: ${item.status}');
          if (controller.historyData.isNotEmpty) {
            final history = controller.historyData.first;
            OuterItems? matchedOuterItem;

            // Try to find a more specific match first by looking at the item's unique properties
            for (final outerItem in history.items) {
              // Match by status and check if it has inner items
              if (outerItem.status == item.status && outerItem.innerItems.isNotEmpty) {
                // Additional check: try to match by time or other unique properties
                if (outerItem.show == '${item.date} ${item.time}' ||
                    outerItem.show.contains(item.time) ||
                    outerItem.show.contains(item.date)) {
                  matchedOuterItem = outerItem;
                  debugPrint('Found specific match by time/date for status: ${item.status}');
                  break;
                } else if (matchedOuterItem == null) {
                  // Keep the first match as fallback
                  matchedOuterItem = outerItem;
                }
              }
            }

            if (matchedOuterItem != null) {
              debugPrint(
                  'Fallback match found: ${matchedOuterItem.status} with ${matchedOuterItem.innerItems.length} inner items');

              // Navigate to history route record screen with the matched OuterItem data
              Get.toNamed(Routes.historyRouteRecordScreen, arguments: {
                'id': controller.deviceId,
                'name': controller.vehicleName.value,
                'innerItems': matchedOuterItem.innerItems,
                'topSpeed': matchedOuterItem.topSpeed,
                'fuelConsumption': matchedOuterItem.fuelConsumption,
                'startTime': matchedOuterItem.show,
                'stopTime': matchedOuterItem.left,
                'routeLength': matchedOuterItem.distance,
                'duration': matchedOuterItem.time,
                'status': matchedOuterItem.status,
                'distanceSum': history.deviceData.distanceSum,
                'topSpeedDeviceData': history.deviceData.topSpeed,
                'moveDuration': history.deviceData.moveDuration,
                'stopDuration': history.deviceData.stopDuration,
                'engineHours': history.deviceData.engineHours,
                'engineIdle': history.deviceData.engineIdle,
                'engineWork': history.deviceData.engineWork,
                'fuelConsumptionDeviceData': history.deviceData.fuelConsumption,
              });
            } else {
              debugPrint('No matching outerItem found for status: ${item.status}');
            }
          } else {
            debugPrint('No historyData available for fallback matching');
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xfff8f8ff),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!, width: 1),
        ),
        child: Row(

          children: [
           //left side content
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // History page style icon (status-based)
                item.status == 3 || item.status == 4
                    ? Padding(
                  padding: const EdgeInsets.only(left: 4.0),
                  child: Image.asset(
                    _getImage(item.status),
                    height: 18,
                    width: 18,
                  ),
                )
                    : _getContainer(item.status),
                const SizedBox(height: 4),
                // Date and Time on the left
                Text(
                  item.date,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  item.time,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            const SizedBox(width: 20),

            // Event details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.eventType == HistoryEventType.drive) ...[
                    // DRIVE CARD: datetime icon + time + distance
                    Row(
                      children: [
                        const Icon(Icons.access_time, color: Colors.black, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          item.duration,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (item.distance != null) ...[
                          const SizedBox(width: 12),
                          const Icon(Icons.straighten, color: Colors.black, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            item.distance!,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Top speed for drive events
                    if (item.maxSpeed != null) ...[
                      Row(
                        children: [
                          const Icon(Icons.speed, color: Colors.black, size: 14),
                          const SizedBox(width: 4),
                          const Text(
                            'Top Speed: ',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            item.maxSpeed!,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],

                    // Route information
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey, size: 12),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.address,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ] else if (item.eventType == HistoryEventType.stop) ...[
                    // STOP CARD: time + top speed + average speed
                    Row(
                      children: [
                        const Icon(Icons.access_time, color: Colors.black, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          item.duration,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Top speed  for stop events
                 Row(
                      children: [
                        if (item.maxSpeed != null) ...[
                          const Icon(Icons.speed, color: Colors.black, size: 14),
                          const SizedBox(width: 4),
                          const Text(
                            'Top Speed: ',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            item.maxSpeed!,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (item.maxSpeed != null && item.averageSpeed != null)
                    const SizedBox(height: 4),
                    //Avg speed for stop events
                    Row(
                      children: [
                        if (item.averageSpeed != null) ...[
                          const Icon(Icons.trending_up, color: Colors.black, size: 14),
                          const SizedBox(width: 4),
                          const Text(
                            'Avg Speed: ',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            item.averageSpeed!,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Address information
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey, size: 12),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.address,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ] else if (item.eventType == HistoryEventType.event) ...[
                    // EVENT CARD: message
                    if (item.message != null && item.message!.isNotEmpty) ...[
                      Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.black, size: 14),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.message!,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],

                    // Address information
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey, size: 12),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.address,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ] else if (item.eventType == HistoryEventType.start ||
                      item.eventType == HistoryEventType.end) ...[
                    // START/END CARD: datetime icon + address only
                    Row(
                      children: [

                        const Icon(Icons.access_time, color: Colors.black, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${item.date} ${item.time}',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Address only
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey, size: 12),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.address,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // Event time and address
                    Row(
                      children: [
                        const Icon(Icons.access_time, color: Colors.grey, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          '${item.date} ${item.time}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),

                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey, size: 12),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.address,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getContainer(int status) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: status == 1
            ? const Color(0xFF4CAF50) // Green for drive
            : status == 2
                ? const Color(0xFFF44336) // Red for stop
                : status == 5
                    ? const Color(0xFF9C27B0) // Purple for event
                    : const Color(0xFF607D8B), // Blue-grey for default
        borderRadius: BorderRadius.circular(50),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      width: 25,
      height: 25,
      child: status == 1
          ? const Icon(
              Icons.directions_car,
              color: Colors.white,
              size: 16,
            )
          : status == 2
              ? const Icon(
                  Icons.stop,
                  color: Colors.white,
                  size: 16,
                )
              : status == 5
                  ? const Icon(
                      Icons.notifications_active,
                      color: Colors.white,
                      size: 16,
                    )
                  : const Icon(
                      Icons.info_outline,
                      color: Colors.white,
                      size: 16,
                    ),
    );
  }

  String _getImage(int status) {
    switch (status) {
      case 3:
        return "assets/images/green-flag.png";
      default:
        return "assets/images/red-flag.png";
    }
  }

  String _getButtonName(int status) {
    switch (status) {
      case 1:
        return "DRIVE";
      case 2:
        return "STOP";
      case 3:
        return "START";
      case 4:
        return "END";
      case 5:
        return "EVENT";
      default:
        return '';
    }
  }
}
