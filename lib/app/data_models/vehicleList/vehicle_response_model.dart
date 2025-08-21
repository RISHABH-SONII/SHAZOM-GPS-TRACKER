import 'package:json_annotation/json_annotation.dart';

part 'vehicle_response_model.g.dart';

@JsonSerializable()
class VehicleListResponse {
  int? id;
  String? title;
  List<Items>? items;

  VehicleListResponse({this.id, this.title, this.items});

  factory VehicleListResponse.fromJson(Map<String, dynamic> json) =>
      _$VehicleListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleListResponseToJson(this);
}

@JsonSerializable()
class Items {
  int? id;
  int? alarm;
  String? name;
  String? online;
  String? time;
  int? timestamp;
  int? acktimestamp;
  double? lat;
  double? lng;
  int? course;
  int? speed;
  int? altitude;

  @JsonKey(name: 'icon_type')
  String? iconType;

  @JsonKey(name: 'icon_color')
  String? iconColor;

  @JsonKey(name: 'icon_colors')
  IconColors? iconColors;

  Icon? icon;

  String? power;
  String? address;
  String? protocol;
  String? driver;

  @JsonKey(name: 'driver_data')
  DriverData? driverData;

  List<Sensors>? sensors;
  List<Services>? services;
  List<Tail>? tail;

  @JsonKey(name: 'distance_unit_hour')
  String? distanceUnitHour;

  @JsonKey(name: 'unit_of_distance')
  String? unitOfDistance;

  @JsonKey(name: 'unit_of_altitude')
  String? unitOfAltitude;

  @JsonKey(name: 'unit_of_capacity')
  String? unitOfCapacity;

  @JsonKey(name: 'stop_duration')
  String? stopDuration;

  @JsonKey(name: 'stop_duration_sec')
  int? stopDurationSec;

  @JsonKey(name: 'moved_timestamp')
  int? movedTimestamp;

  @JsonKey(name: 'engine_status')
  bool? engineStatus;

  @JsonKey(name: 'detect_engine')
  String? detectEngine;

  @JsonKey(name: 'engine_hours')
  String? engineHours;

  @JsonKey(name: 'total_distance')
  double? totalDistance;

  dynamic? inaccuracy;

  @JsonKey(name: 'sim_expiration_date')
  String? simExpirationDate;

  @JsonKey(name: 'device_data')
  DeviceData? deviceData;

  Items(
      {this.id,
        this.alarm,
        this.name,
        this.online,
        this.time,
        this.timestamp,
        this.acktimestamp,
        this.lat,
        this.lng,
        this.course,
        this.speed,
        this.altitude,
        this.iconType,
        this.iconColor,
        this.iconColors,
        this.icon,
        this.power,
        this.address,
        this.protocol,
        this.driver,
        this.driverData,
        this.sensors,
        this.services,
        this.tail,
        this.distanceUnitHour,
        this.unitOfDistance,
        this.unitOfAltitude,
        this.unitOfCapacity,
        this.stopDuration,
        this.stopDurationSec,
        this.movedTimestamp,
        this.engineStatus,
        this.detectEngine,
        this.engineHours,
        this.totalDistance,
        this.inaccuracy,
        this.simExpirationDate,
        this.deviceData});

  factory Items.fromJson(Map<String, dynamic> json) =>
      _$ItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ItemsToJson(this);

}

@JsonSerializable()
class IconColors {
  String? moving;
  String? stopped;
  String? offline;
  String? engine;
  String? blocked;

  IconColors(
      {this.moving, this.stopped, this.offline, this.engine, this.blocked});

  factory IconColors.fromJson(Map<String, dynamic> json) =>
      _$IconColorsFromJson(json);

  Map<String, dynamic> toJson() => _$IconColorsToJson(this);
}

@JsonSerializable()
class Icon {
  int? id;

  @JsonKey(name: 'user_id')
  dynamic? userId;

  String? type;
  int? order;
  int? width;
  int? height;
  String? path;

  @JsonKey(name: 'by_status')
  int? byStatus;

  Icon(
      {this.id,
        this.userId,
        this.type,
        this.order,
        this.width,
        this.height,
        this.path,
        this.byStatus});

  factory Icon.fromJson(Map<String, dynamic> json) =>
      _$IconFromJson(json);

  Map<String, dynamic> toJson() => _$IconToJson(this);

}

@JsonSerializable()
class DriverData {
  dynamic? id;

  @JsonKey(name: 'user_id')
  dynamic? userId;

  @JsonKey(name: 'device_id')
  dynamic? deviceId;
  dynamic? name;
  dynamic? rfid;
  dynamic? phone;
  dynamic? email;
  dynamic? description;

  @JsonKey(name: 'created_at')
  dynamic? createdAt;

  @JsonKey(name: 'updated_at')
  dynamic? updatedAt;

  DriverData(
      {this.id,
        this.userId,
        this.deviceId,
        this.name,
        this.rfid,
        this.phone,
        this.email,
        this.description,
        this.createdAt,
        this.updatedAt});

  factory DriverData.fromJson(Map<String, dynamic> json) =>
      _$DriverDataFromJson(json);

  Map<String, dynamic> toJson() => _$DriverDataToJson(this);

}

@JsonSerializable()
class Sensors {
  int? id;
  String? type;
  String? name;

  @JsonKey(name: 'show_in_popup')
  int? showInPopup;

  String? value;
  dynamic? val;

  @JsonKey(name: 'scale_value')
  int? scaleValue;

  @JsonKey(name: 'tag_name')
  String? tagName;

  Sensors(
      {this.id,
        this.type,
        this.name,
        this.showInPopup,
        this.value,
        this.val,
        this.scaleValue,
        this.tagName});

  factory Sensors.fromJson(Map<String, dynamic> json) =>
      _$SensorsFromJson(json);

  Map<String, dynamic> toJson() => _$SensorsToJson(this);

}

@JsonSerializable()
class Services {
  int? id;
  String? name;
  dynamic? value;
  bool? expiring;

  @JsonKey(name: 'expiration_by')
  String? expirationBy;

  Services({this.id, this.name, this.value, this.expiring, this.expirationBy});

  factory Services.fromJson(Map<String, dynamic> json) =>
      _$ServicesFromJson(json);

  Map<String, dynamic> toJson() => _$ServicesToJson(this);

}

@JsonSerializable()
class Tail {
  String? lat;
  String? lng;

  Tail({this.lat, this.lng});

  factory Tail.fromJson(Map<String, dynamic> json) =>
      _$TailFromJson(json);

  Map<String, dynamic> toJson() => _$TailToJson(this);

}

@JsonSerializable()
class DeviceData {
  int? id;

  @JsonKey(name: 'user_id')
  int? userId;

  @JsonKey(name: 'current_driver_id')
  dynamic? currentDriverId;

  @JsonKey(name: 'current_driver_rfid')
  dynamic? currentDriverRfid;

  @JsonKey(name: 'timezone_id')
  dynamic? timezoneId;

  @JsonKey(name: 'traccar_device_id')
  int? traccarDeviceId;

  @JsonKey(name: 'icon_id')
  int? iconId;

  @JsonKey(name: 'model_id')
  dynamic? modelId;

  @JsonKey(name: 'icon_colors')
  IconColors? iconColors;

  int? active;
  int? kind;
  int? deleted;
  String? name;
  String? imei;

  @JsonKey(name: 'fuel_measurement_id')
  int? fuelMeasurementId;

  @JsonKey(name: 'fuel_quantity')
  String? fuelQuantity;

  @JsonKey(name: 'fuel_price')
  String? fuelPrice;

  @JsonKey(name: 'fuel_per_km')
  String? fuelPerKm;

  @JsonKey(name: 'fuel_per_h')
  String? fuelPerH;

  @JsonKey(name: 'sim_number')
  String? simNumber;

  dynamic? msisdn;

  @JsonKey(name: 'device_model')
  String? deviceModel;

  @JsonKey(name: 'plate_number')
  String? plateNumber;

  String? vin;

  @JsonKey(name: 'registration_number')
  String? registrationNumber;

  @JsonKey(name: 'object_owner')
  String? objectOwner;

  @JsonKey(name: 'additional_notes')
  String? additionalNotes;

  dynamic? authentication;
  String? comment;

  @JsonKey(name: 'expiration_date')
  dynamic? expirationDate;

  @JsonKey(name: 'sim_expiration_date')
  String? simExpirationDate;

  @JsonKey(name: 'sim_activation_date')
  String? simActivationDate;

  @JsonKey(name: 'installation_date')
  String? installationDate;

  @JsonKey(name: 'tail_color')
  String? tailColor;

  @JsonKey(name: 'tail_length')
  int? tailLength;

  @JsonKey(name: 'engine_hours')
  String? engineHours;

  @JsonKey(name: 'detect_engine')
  String? detectEngine;

  @JsonKey(name: 'detect_speed')
  String? detectSpeed;

  @JsonKey(name: 'detect_distance')
  dynamic? detectDistance;

  @JsonKey(name: 'min_moving_speed')
  int? minMovingSpeed;

  @JsonKey(name: 'min_fuel_fillings')
  int? minFuelFillings;

  @JsonKey(name: 'min_fuel_thefts')
  int? minFuelThefts;

  @JsonKey(name: 'snap_to_road')
  int? snapToRoad;

  @JsonKey(name: 'gprs_templates_only')
  int? gprsTemplatesOnly;

  @JsonKey(name: 'valid_by_avg_speed')
  int? validByAvgSpeed;

  @JsonKey(name: 'max_speed')
  dynamic? maxSpeed;

  String? parameters;
  dynamic? currents;

  @JsonKey(name: 'created_at')
  String? createdAt;

  @JsonKey(name: 'updated_at')
  String? updatedAt;

  dynamic? forward;

  @JsonKey(name: 'device_type_id')
  dynamic? deviceTypeId;

  @JsonKey(name: 'app_tracker_login')
  int? appTrackerLogin;

  @JsonKey(name: 'fuel_detect_sec_after_stop')
  int? fuelDetectSecAfterStop;

  dynamic? lbs;

  @JsonKey(name: 'fuel_type')
  String? fuelType;

  @JsonKey(name: 'fuel_emissions')
  int? fuelEmissions;

  List<Users>? users;
  Pivot? pivot;
  Icon? icon;
  Traccar? traccar;
  double? lastValidLatitude;
  double? lastValidLongitude;

  @JsonKey(name: 'latest_positions')
  String? latestPositions;

  @JsonKey(name: 'icon_type')
  String? iconType;

  int? enable;

  @JsonKey(name: 'group_id')
  int? groupId;

  @JsonKey(name: 'user_timezone_id')
  dynamic? userTimezoneId;

  String? time;
  int? course;
  int? speed;

  DeviceData(
      {this.id,
        this.userId,
        this.currentDriverId,
        this.currentDriverRfid,
        this.timezoneId,
        this.traccarDeviceId,
        this.iconId,
        this.modelId,
        this.iconColors,
        this.active,
        this.kind,
        this.deleted,
        this.name,
        this.imei,
        this.fuelMeasurementId,
        this.fuelQuantity,
        this.fuelPrice,
        this.fuelPerKm,
        this.fuelPerH,
        this.simNumber,
        this.msisdn,
        this.deviceModel,
        this.plateNumber,
        this.vin,
        this.registrationNumber,
        this.objectOwner,
        this.additionalNotes,
        this.authentication,
        this.comment,
        this.expirationDate,
        this.simExpirationDate,
        this.simActivationDate,
        this.installationDate,
        this.tailColor,
        this.tailLength,
        this.engineHours,
        this.detectEngine,
        this.detectSpeed,
        this.detectDistance,
        this.minMovingSpeed,
        this.minFuelFillings,
        this.minFuelThefts,
        this.snapToRoad,
        this.gprsTemplatesOnly,
        this.validByAvgSpeed,
        this.maxSpeed,
        this.parameters,
        this.currents,
        this.createdAt,
        this.updatedAt,
        this.forward,
        this.deviceTypeId,
        this.appTrackerLogin,
        this.fuelDetectSecAfterStop,
        this.lbs,
        this.fuelType,
        this.fuelEmissions,
        this.users,
        this.pivot,
        this.icon,
        this.traccar,
        this.lastValidLatitude,
        this.lastValidLongitude,
        this.latestPositions,
        this.iconType,
        this.enable,
        this.groupId,
        this.userTimezoneId,
        this.time,
        this.course,
        this.speed});

  factory DeviceData.fromJson(Map<String, dynamic> json) =>
      _$DeviceDataFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceDataToJson(this);

}

@JsonSerializable()
class Users {
  int? id;
  String? email;

  Users({this.id, this.email});

  factory Users.fromJson(Map<String, dynamic> json) =>
      _$UsersFromJson(json);

  Map<String, dynamic> toJson() => _$UsersToJson(this);

}

@JsonSerializable()
class Pivot {
  @JsonKey(name: 'user_id')
  int? userId;

  @JsonKey(name: 'device_id')
  int? deviceId;

  @JsonKey(name: 'group_id')
  int? groupId;

  int? active;

  @JsonKey(name: 'current_driver_id')
  dynamic? currentDriverId;

  @JsonKey(name: 'timezone_id')
  dynamic? timezoneId;

  Pivot(
      {this.userId,
        this.deviceId,
        this.groupId,
        this.active,
        this.currentDriverId,
        this.timezoneId});

  factory Pivot.fromJson(Map<String, dynamic> json) =>
      _$PivotFromJson(json);

  Map<String, dynamic> toJson() => _$PivotToJson(this);

}

@JsonSerializable()
class Traccar {
  int? id;
  String? name;
  String? uniqueId;

  @JsonKey(name: 'latestPosition_id')
  int? latestPositionId;

  double? lastValidLatitude;
  double? lastValidLongitude;
  String? other;
  String? speed;
  String? time;

  @JsonKey(name: 'device_time')
  String? deviceTime;

  @JsonKey(name: 'server_time')
  String? serverTime;

  @JsonKey(name: 'ack_time')
  String? ackTime;

  int? altitude;
  int? course;
  dynamic? power;
  dynamic? address;
  String? protocol;

  @JsonKey(name: 'latest_positions')
  String? latestPositions;

  @JsonKey(name: 'moved_at')
  String? movedAt;

  @JsonKey(name: 'stoped_at')
  String? stopedAt;

  @JsonKey(name: 'move_begin_at')
  String? moveBeginAt;

  @JsonKey(name: 'stop_begin_at')
  String? stopBeginAt;

  @JsonKey(name: 'parked_end_at')
  String? parkedEndAt;

  @JsonKey(name: 'engine_on_at')
  String? engineOnAt;

  @JsonKey(name: 'engine_off_at')
  String? engineOffAt;

  @JsonKey(name: 'engine_changed_at')
  String? engineChangedAt;

  @JsonKey(name: 'updated_at')
  String? updatedAt;

  @JsonKey(name: 'database_id')
  dynamic? databaseId;

  Traccar(
      {this.id,
        this.name,
        this.uniqueId,
        this.latestPositionId,
        this.lastValidLatitude,
        this.lastValidLongitude,
        this.other,
        this.speed,
        this.time,
        this.deviceTime,
        this.serverTime,
        this.ackTime,
        this.altitude,
        this.course,
        this.power,
        this.address,
        this.protocol,
        this.latestPositions,
        this.movedAt,
        this.stopedAt,
        this.moveBeginAt,
        this.stopBeginAt,
        this.parkedEndAt,
        this.engineOnAt,
        this.engineOffAt,
        this.engineChangedAt,
        this.updatedAt,
        this.databaseId});

  factory Traccar.fromJson(Map<String, dynamic> json) =>
      _$TraccarFromJson(json);

  Map<String, dynamic> toJson() => _$TraccarToJson(this);

}

// import 'package:json_annotation/json_annotation.dart';
//
// part 'vehicle_response_model.g.dart';
//
// @JsonSerializable()
// class Items {
//   final int id;
//   final String name;
//   final String online;
//   final String iconColor; // "red", "blue", "green", "grey", "yellow"
//   final double speed;
//   final String address;
//   final String time;
//   final DateTime lastUpdate;
//   final int validityDays;
//
//   Items({
//     required this.id,
//     required this.name,
//     required this.iconColor,
//     required this.speed,
//     required this.address,
//     required this.time,
//     required this.lastUpdate,
//     required this.validityDays,
//   });
//
//   factory Items.fromJson(Map<String, dynamic> json) =>
//       _$ItemsFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ItemsToJson(this);
// }
