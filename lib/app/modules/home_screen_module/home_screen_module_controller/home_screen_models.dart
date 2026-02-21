/// Data models for the Home/Dashboard screen.
/// Kept separate from the controller to follow single-responsibility principle.

class FleetStatusData {
  final int running;
  final int idle;
  final int stopped;
  final int expired;
  final int inactive;
  final int noData;

  const FleetStatusData({
    required this.running,
    required this.idle,
    required this.stopped,
    required this.expired,
    required this.inactive,
    required this.noData,
  });

  int get total => running + idle + stopped + expired + inactive + noData;

  static const empty = FleetStatusData(
    running: 0,
    idle: 0,
    stopped: 0,
    expired: 0,
    inactive: 0,
    noData: 0,
  );
}

class EngineHourData {
  final String date;
  final double hours;

  const EngineHourData({required this.date, required this.hours});
}

class TravelDistanceData {
  final String day;
  final double distance;

  const TravelDistanceData({required this.day, required this.distance});
}
