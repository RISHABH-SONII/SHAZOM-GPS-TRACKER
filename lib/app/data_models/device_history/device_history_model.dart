class OuterItems {
  final int status;
  final String? time;
  final String show;
  final double distance;
  final dynamic fuelConsumption;
  final List<InnerItems> innerItems;

  OuterItems({
    required this.status,
    this.time,
    required this.show,
    required this.distance,
    required this.fuelConsumption,
    required this.innerItems,
  });

  factory OuterItems.fromJson(Map<String, dynamic> json) {
    return OuterItems(
      status: json["status"] ?? 0,
      time: json["time"],
      show: json["show"] ?? "",
      distance: (json["distance"] ?? 0).toDouble(),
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
    return InnerItems(
      altitude: json["altitude"] ?? 0,
      course: json["course"] ?? 0,
      speed: json["speed"] ?? 0,
      latitude: (json["latitude"] ?? 0).toDouble(),
      longitude: (json["longitude"] ?? 0).toDouble(),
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
