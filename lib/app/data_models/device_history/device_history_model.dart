class HistoryModel {
  final List<OuterItems> items;
  final Device deviceData;

  HistoryModel({
    required this.items,
    required this.deviceData,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      items: (json["items"] as List? ?? [])
          .map((e) => OuterItems.fromJson(e))
          .toList(),
      deviceData: Device.fromJson(json),
    );
  }
}

class Device {
  final String? distanceSum;
  final String? topSpeed;
  final String? moveDuration;
  final String? stopDuration;
  final String? engineHours;
  final String? engineIdle;
  final String? engineWork;
  final dynamic? fuelConsumption;

  Device({
    required this.distanceSum,
    required this.topSpeed,
    required this.moveDuration,
    required this.stopDuration,
    required this.engineHours,
    required this.engineIdle,
    required this.engineWork,
    required this.fuelConsumption,
  });

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      distanceSum: json["distance_sum"]?.toString() ?? '',
      topSpeed: json["top_speed"]?.toString() ?? '',
      moveDuration: json["move_duration"]?.toString() ?? "",
      stopDuration: json["stop_duration"]?.toString() ?? "",
      engineHours: json["engine_hours"]?.toString() ?? '',
      engineIdle: json["engine_idle"]?.toString() ?? '',
      engineWork: json["engine_work"]?.toString() ?? '',
      fuelConsumption: json["fuel_consumption"] ?? '',
    );
  }
}

class OuterItems {
  final int status;
  final String? time;
  final String show;
  final String? left;
  final double distance;
  final int? topSpeed;
  final int? averageSpeed;
  final String? message;
  final dynamic driver;
  final dynamic fuelConsumption;
  final List<InnerItems> innerItems;

  OuterItems({
    required this.status,
    required this.time,
    required this.show,
    required this.left,
    required this.distance,
    required this.topSpeed,
    this.averageSpeed,
    this.message,
    required this.driver,
    required this.fuelConsumption,
    required this.innerItems,
  });

  factory OuterItems.fromJson(Map<String, dynamic> json) {
    return OuterItems(
      status: json["status"] ?? 0,
      time: json["time"],
      show: json["show"] ?? "",
      left: json["left"] ?? "",
      distance: (json["distance"] ?? 0).toDouble(),
      topSpeed: (json["top_speed"] ?? 0),
      averageSpeed: json["average_speed"],
      message: json["message"],
      driver: json["driver"],
      fuelConsumption: json["fuel_consumption"],
      innerItems: (json["items"] as List? ?? [])
          .map((e) => InnerItems.fromJson(e))
          .toList(),
    );
  }
}

class InnerItems {
  final int altitude;
  final int course;
  final int speed;
  final double latitude;
  final double longitude;
  final List<Sensors> sensors;

  InnerItems({
    required this.altitude,
    required this.course,
    required this.speed,
    required this.latitude,
    required this.longitude,
    required this.sensors,
  });

  factory InnerItems.fromJson(Map<String, dynamic> json) {
    // Helper function to safely convert to double
    double safeToDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return InnerItems(
      altitude: json["altitude"] ?? 0,
      course: json["course"] ?? 0,
      speed: json["speed"] ?? 0,
      latitude: safeToDouble(json["latitude"] ?? json["lat"]),
      longitude: safeToDouble(json["longitude"] ?? json["lng"]),
      sensors: (json["sensors_data"] as List? ?? [])
          .map((e) => Sensors.fromJson(e))
          .toList(),
    );
  }
}

class Sensors {
  final String id;
  final double value;

  Sensors({
    required this.id,
    required this.value,
  });

  factory Sensors.fromJson(Map<String, dynamic> json) {
    return Sensors(
      id: json["id"] ?? "",
      value: (json["value"] ?? 0).toDouble(),
    );
  }
}
