import 'package:get/get.dart';
import 'home_screen_models.dart';

class HomeScreenModuleController extends GetxController {

  // ── Dropdowns ─────────────────────────────────────────────────────────────

  /// Plain list — never mutated, no need for .obs
  final List<String> fleetOptions = const [
    'N378R5099', 'N378R5100', 'N378R5101', 'N378R5102',
  ];

  /// Plain list — never mutated, no need for .obs
  final List<String> statesIndian = const [
    'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar',
    'Chhattisgarh', 'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh',
    'Jharkhand', 'Karnataka', 'Kerala', 'Madhya Pradesh', 'Maharashtra',
    'Manipur', 'Meghalaya', 'Mizoram', 'Nagaland', 'Odisha', 'Punjab',
    'Rajasthan', 'Sikkim', 'Tamil Nadu', 'Telangana', 'Tripura',
    'Uttar Pradesh', 'Uttarakhand', 'West Bengal',
  ];

  final selectedFleet = 'N378R5099'.obs;
  final selectedState = 'Andhra Pradesh'.obs;

  // ── Mock fleet data (replace with API calls when ready) ───────────────────

  static const _fleetData = <String, FleetStatusData>{
    'N378R5099': FleetStatusData(running: 0, idle: 7, stopped: 3, expired: 2, inactive: 5, noData: 0),
    'N378R5100': FleetStatusData(running: 5, idle: 3, stopped: 1, expired: 1, inactive: 2, noData: 0),
    'N378R5101': FleetStatusData(running: 8, idle: 2, stopped: 2, expired: 0, inactive: 3, noData: 1),
    'N378R5102': FleetStatusData(running: 3, idle: 5, stopped: 4, expired: 3, inactive: 1, noData: 2),
  };

  static const _engineHoursData = <String, List<EngineHourData>>{
    'N378R5099': [
      EngineHourData(date: '19/8', hours: 0),  EngineHourData(date: '20/8', hours: 18),
      EngineHourData(date: '21/8', hours: 0),  EngineHourData(date: '22/8', hours: 0),
      EngineHourData(date: '23/8', hours: 18), EngineHourData(date: '24/8', hours: 0),
      EngineHourData(date: '25/8', hours: 0),  EngineHourData(date: '26/8', hours: 0),
    ],
    'N378R5100': [
      EngineHourData(date: '19/8', hours: 12), EngineHourData(date: '20/8', hours: 24),
      EngineHourData(date: '21/8', hours: 16), EngineHourData(date: '22/8', hours: 8),
      EngineHourData(date: '23/8', hours: 20), EngineHourData(date: '24/8', hours: 14),
      EngineHourData(date: '25/8', hours: 6),  EngineHourData(date: '26/8', hours: 10),
    ],
    'N378R5101': [
      EngineHourData(date: '19/8', hours: 15), EngineHourData(date: '20/8', hours: 22),
      EngineHourData(date: '21/8', hours: 18), EngineHourData(date: '22/8', hours: 12),
      EngineHourData(date: '23/8', hours: 25), EngineHourData(date: '24/8', hours: 8),
      EngineHourData(date: '25/8', hours: 14), EngineHourData(date: '26/8', hours: 20),
    ],
    'N378R5102': [
      EngineHourData(date: '19/8', hours: 8),  EngineHourData(date: '20/8', hours: 16),
      EngineHourData(date: '21/8', hours: 12), EngineHourData(date: '22/8', hours: 6),
      EngineHourData(date: '23/8', hours: 14), EngineHourData(date: '24/8', hours: 10),
      EngineHourData(date: '25/8', hours: 18), EngineHourData(date: '26/8', hours: 22),
    ],
  };

  static const _travelDistanceData = <String, List<TravelDistanceData>>{
    'N378R5099': [
      TravelDistanceData(day: '19/8', distance: 0),   TravelDistanceData(day: '20/8', distance: 158),
      TravelDistanceData(day: '21/8', distance: 0),   TravelDistanceData(day: '22/8', distance: 0),
      TravelDistanceData(day: '23/8', distance: 154), TravelDistanceData(day: '24/8', distance: 0),
      TravelDistanceData(day: '25/8', distance: 0),
    ],
    'N378R5100': [
      TravelDistanceData(day: '19/8', distance: 120), TravelDistanceData(day: '20/8', distance: 180),
      TravelDistanceData(day: '21/8', distance: 95),  TravelDistanceData(day: '22/8', distance: 140),
      TravelDistanceData(day: '23/8', distance: 200), TravelDistanceData(day: '24/8', distance: 75),
      TravelDistanceData(day: '25/8', distance: 110),
    ],
    'N378R5101': [
      TravelDistanceData(day: '19/8', distance: 89),  TravelDistanceData(day: '20/8', distance: 145),
      TravelDistanceData(day: '21/8', distance: 167), TravelDistanceData(day: '22/8', distance: 123),
      TravelDistanceData(day: '23/8', distance: 178), TravelDistanceData(day: '24/8', distance: 134),
      TravelDistanceData(day: '25/8', distance: 156),
    ],
    'N378R5102': [
      TravelDistanceData(day: '19/8', distance: 67),  TravelDistanceData(day: '20/8', distance: 123),
      TravelDistanceData(day: '21/8', distance: 89),  TravelDistanceData(day: '22/8', distance: 145),
      TravelDistanceData(day: '23/8', distance: 167), TravelDistanceData(day: '24/8', distance: 98),
      TravelDistanceData(day: '25/8', distance: 134),
    ],
  };

  // ── Reactive computed getters ──────────────────────────────────────────────
  // Wrapping in Rx so the UI rebuilds when selectedFleet changes inside Obx.

  FleetStatusData get currentFleetData =>
      _fleetData[selectedFleet.value] ?? FleetStatusData.empty;

  List<EngineHourData> get currentEngineHoursData =>
      _engineHoursData[selectedFleet.value] ?? const [];

  List<TravelDistanceData> get currentTravelDistanceData =>
      _travelDistanceData[selectedFleet.value] ?? const [];

  // ── Convenience getters ───────────────────────────────────────────────────

  int get totalObjects    => currentFleetData.total;
  int get runningCount    => currentFleetData.running;
  int get idleCount       => currentFleetData.idle;
  int get stoppedCount    => currentFleetData.stopped;
  int get expiredCount    => currentFleetData.expired;
  int get inactiveCount   => currentFleetData.inactive;
  int get noDataCount     => currentFleetData.noData;

  // ── Actions ───────────────────────────────────────────────────────────────

  void changeFleet(String fleet) {
    if (fleetOptions.contains(fleet)) selectedFleet.value = fleet;
  }

  void changeState(String state) {
    if (statesIndian.contains(state)) selectedState.value = state;
  }
}
