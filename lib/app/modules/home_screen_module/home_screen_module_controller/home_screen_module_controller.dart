import 'package:get/get.dart';

class HomeScreenModuleController extends GetxController {
  final RxList<String> fleetOptions = <String>['N378R5099', 'N378R5100', 'N378R5101', 'N378R5102'].obs;
  var selectedFleet = 'N378R5099'.obs;
  // Fleet Status Data - Observable Map
  final RxMap<String, FleetStatusData> fleetData = <String, FleetStatusData>{
    'N378R5099': FleetStatusData(
      running: 0,
      idle: 7,
      stopped: 3,
      expired: 2,
      inactive: 5,
      noData: 0,
    ),
    'N378R5100': FleetStatusData(
      running: 5,
      idle: 3,
      stopped: 1,
      expired: 1,
      inactive: 2,
      noData: 0,
    ),
    'N378R5101': FleetStatusData(
      running: 8,
      idle: 2,
      stopped: 2,
      expired: 0,
      inactive: 3,
      noData: 1,
    ),
    'N378R5102': FleetStatusData(
      running: 3,
      idle: 5,
      stopped: 4,
      expired: 3,
      inactive: 1,
      noData: 2,
    ),
  }.obs;

  // Engine Hours Data - Observable Map
  final RxMap<String, List<EngineHourData>> engineHoursData = <String, List<EngineHourData>>{
    'N378R5099': [
      EngineHourData(date: '19/8', hours: 0),
      EngineHourData(date: '20/8', hours: 18),
      EngineHourData(date: '21/8', hours: 0),
      EngineHourData(date: '22/8', hours: 0),
      EngineHourData(date: '23/8', hours: 18),
      EngineHourData(date: '24/8', hours: 0),
      EngineHourData(date: '25/8', hours: 0),
      EngineHourData(date: '26/8', hours: 0),
    ],
    'N378R5100': [
      EngineHourData(date: '19/8', hours: 12),
      EngineHourData(date: '20/8', hours: 24),
      EngineHourData(date: '21/8', hours: 16),
      EngineHourData(date: '22/8', hours: 8),
      EngineHourData(date: '23/8', hours: 20),
      EngineHourData(date: '24/8', hours: 14),
      EngineHourData(date: '25/8', hours: 6),
      EngineHourData(date: '26/8', hours: 10),
    ],
    'N378R5101': [
      EngineHourData(date: '19/8', hours: 15),
      EngineHourData(date: '20/8', hours: 22),
      EngineHourData(date: '21/8', hours: 18),
      EngineHourData(date: '22/8', hours: 12),
      EngineHourData(date: '23/8', hours: 25),
      EngineHourData(date: '24/8', hours: 8),
      EngineHourData(date: '25/8', hours: 14),
      EngineHourData(date: '26/8', hours: 20),
    ],
    'N378R5102': [
      EngineHourData(date: '19/8', hours: 8),
      EngineHourData(date: '20/8', hours: 16),
      EngineHourData(date: '21/8', hours: 12),
      EngineHourData(date: '22/8', hours: 6),
      EngineHourData(date: '23/8', hours: 14),
      EngineHourData(date: '24/8', hours: 10),
      EngineHourData(date: '25/8', hours: 18),
      EngineHourData(date: '26/8', hours: 22),
    ],
  }.obs;

  // Travel Distance Data - Observable Map
  final RxMap<String, List<TravelDistanceData>> travelDistanceData = <String, List<TravelDistanceData>>{
    'N378R5099': [
      TravelDistanceData(day: '19/8', distance: 0),
      TravelDistanceData(day: '20/8', distance: 158),
      TravelDistanceData(day: '21/8', distance: 0),
      TravelDistanceData(day: '22/8', distance: 0),
      TravelDistanceData(day: '23/8', distance: 154),
      TravelDistanceData(day: '24/8', distance: 0),
      TravelDistanceData(day: '25/8', distance: 0),
    ],
    'N378R5100': [
      TravelDistanceData(day: '19/8', distance: 120),
      TravelDistanceData(day: '20/8', distance: 180),
      TravelDistanceData(day: '21/8', distance: 95),
      TravelDistanceData(day: '22/8', distance: 140),
      TravelDistanceData(day: '23/8', distance: 200),
      TravelDistanceData(day: '24/8', distance: 75),
      TravelDistanceData(day: '25/8', distance: 110),
    ],
    'N378R5101': [
      TravelDistanceData(day: '19/8', distance: 89),
      TravelDistanceData(day: '20/8', distance: 145),
      TravelDistanceData(day: '21/8', distance: 167),
      TravelDistanceData(day: '22/8', distance: 123),
      TravelDistanceData(day: '23/8', distance: 178),
      TravelDistanceData(day: '24/8', distance: 134),
      TravelDistanceData(day: '25/8', distance: 156),
    ],
    'N378R5102': [
      TravelDistanceData(day: '19/8', distance: 67),
      TravelDistanceData(day: '20/8', distance: 123),
      TravelDistanceData(day: '21/8', distance: 89),
      TravelDistanceData(day: '22/8', distance: 145),
      TravelDistanceData(day: '23/8', distance: 167),
      TravelDistanceData(day: '24/8', distance: 98),
      TravelDistanceData(day: '25/8', distance: 134),
    ],
  }.obs;

  // Getters for current data based on selected fleet
  FleetStatusData get currentFleetData {
    return fleetData[selectedFleet.value] ?? FleetStatusData(running: 0, idle: 0, stopped: 0, expired: 0, inactive: 0, noData: 0);
  }

  List<EngineHourData> get currentEngineHoursData {
    return engineHoursData[selectedFleet.value] ?? <EngineHourData>[];
  }

  List<TravelDistanceData> get currentTravelDistanceData {
    return travelDistanceData[selectedFleet.value] ?? <TravelDistanceData>[];
  }

  // Method to change fleet selection
  void changeFleet(String fleet) {
    if (fleetOptions.contains(fleet)) {
      selectedFleet.value = fleet;
      update(); // Force update for GetX
    }
  }

  // Computed property for total objects
  int get totalObjects {
    final data = currentFleetData;
    return data.running + data.idle + data.stopped + data.expired + data.inactive + data.noData;
  }

  // Individual getters for fleet status components
  int get runningCount => currentFleetData.running;

  int get idleCount => currentFleetData.idle;

  int get stoppedCount => currentFleetData.stopped;

  int get expiredCount => currentFleetData.expired;

  int get inactiveCount => currentFleetData.inactive;

  int get noDataCount => currentFleetData.noData;

  // Method to get fleet options list
  List<String> get fleetOptionsList => fleetOptions.toList();

  // Method to refresh data
  void refreshData() {
    update();
  }

  // Method to initialize controller
  @override
  void onInit() {
    super.onInit();
    // Initialize with default data if needed
  }
}

// Data Models
class FleetStatusData {
  final int running;
  final int idle;
  final int stopped;
  final int expired;
  final int inactive;
  final int noData;

  FleetStatusData({
    required this.running,
    required this.idle,
    required this.stopped,
    required this.expired,
    required this.inactive,
    required this.noData,
  });
}

class EngineHourData {
  final String date;
  final double hours;

  EngineHourData({required this.date, required this.hours});
}

class TravelDistanceData {
  final String day;
  final double distance;

  TravelDistanceData({required this.day, required this.distance});
}

// import 'package:get/get.dart';
//
// class HomeScreenModuleController extends GetxController {
//   var selectedFleet = 'N378R5099'.obs;
//   var fleetOptions = ['N378R5099', 'N378R5100', 'N378R5101', 'N378R5102'].obs;
//
//   // Fleet Status Data
//   var fleetData = <String, FleetStatusData>{
//     'N378R5099': FleetStatusData(
//       running: 0,
//       idle: 7,
//       stopped: 3,
//       expired: 2,
//       inactive: 5,
//       noData: 0,
//     ),
//     'N378R5100': FleetStatusData(
//       running: 5,
//       idle: 3,
//       stopped: 1,
//       expired: 1,
//       inactive: 2,
//       noData: 0,
//     ),
//     'N378R5101': FleetStatusData(
//       running: 8,
//       idle: 2,
//       stopped: 2,
//       expired: 0,
//       inactive: 3,
//       noData: 1,
//     ),
//     'N378R5102': FleetStatusData(
//       running: 3,
//       idle: 5,
//       stopped: 4,
//       expired: 3,
//       inactive: 1,
//       noData: 2,
//     ),
//   }.obs;
//
//   // Engine Hours Data
//   var engineHoursData = <String, List<EngineHourData>>{
//     'N378R5099': [
//       EngineHourData(date: '19/8', hours: 0),
//       EngineHourData(date: '20/8', hours: 18),
//       EngineHourData(date: '21/8', hours: 0),
//       EngineHourData(date: '22/8', hours: 0),
//       EngineHourData(date: '23/8', hours: 18),
//       EngineHourData(date: '24/8', hours: 0),
//       EngineHourData(date: '25/8', hours: 0),
//       EngineHourData(date: '26/8', hours: 0),
//     ],
//     'N378R5100': [
//       EngineHourData(date: '19/8', hours: 12),
//       EngineHourData(date: '20/8', hours: 24),
//       EngineHourData(date: '21/8', hours: 16),
//       EngineHourData(date: '22/8', hours: 8),
//       EngineHourData(date: '23/8', hours: 20),
//       EngineHourData(date: '24/8', hours: 14),
//       EngineHourData(date: '25/8', hours: 6),
//       EngineHourData(date: '26/8', hours: 10),
//     ],
//   }.obs;
//
//   // Travel Distance Data
//   var travelDistanceData = <String, List<TravelDistanceData>>{
//     'N378R5099': [
//       TravelDistanceData(day: 'Mon', distance: 0),
//       TravelDistanceData(day: 'Tue', distance: 158),
//       TravelDistanceData(day: 'Wed', distance: 0),
//       TravelDistanceData(day: 'Thu', distance: 0),
//       TravelDistanceData(day: 'Fri', distance: 154),
//       TravelDistanceData(day: 'Sat', distance: 0),
//       TravelDistanceData(day: 'Sun', distance: 0),
//     ],
//     'N378R5100': [
//       TravelDistanceData(day: 'Mon', distance: 120),
//       TravelDistanceData(day: 'Tue', distance: 180),
//       TravelDistanceData(day: 'Wed', distance: 95),
//       TravelDistanceData(day: 'Thu', distance: 140),
//       TravelDistanceData(day: 'Fri', distance: 200),
//       TravelDistanceData(day: 'Sat', distance: 75),
//       TravelDistanceData(day: 'Sun', distance: 110),
//     ],
//   }.obs;
//
//   FleetStatusData get currentFleetData => fleetData[selectedFleet.value] ?? fleetData.values.first;
//
//   List<EngineHourData> get currentEngineHoursData => engineHoursData[selectedFleet.value] ?? [];
//
//   List<TravelDistanceData> get currentTravelDistanceData => travelDistanceData[selectedFleet.value] ?? [];
//
//   void changeFleet(String fleet) {
//     selectedFleet.value = fleet;
//   }
//
//   int get totalObjects => currentFleetData.running + currentFleetData.idle + currentFleetData.stopped + currentFleetData.expired + currentFleetData.inactive + currentFleetData.noData;
// }
//
// // Data Models
// class FleetStatusData {
//   final int running;
//   final int idle;
//   final int stopped;
//   final int expired;
//   final int inactive;
//   final int noData;
//
//   FleetStatusData({
//     required this.running,
//     required this.idle,
//     required this.stopped,
//     required this.expired,
//     required this.inactive,
//     required this.noData,
//   });
// }
//
// class EngineHourData {
//   final String date;
//   final double hours;
//
//   EngineHourData({required this.date, required this.hours});
// }
//
// class TravelDistanceData {
//   final String day;
//   final double distance;
//
//   TravelDistanceData({required this.day, required this.distance});
// }
