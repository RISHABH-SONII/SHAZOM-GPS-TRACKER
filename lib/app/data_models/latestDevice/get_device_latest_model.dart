import 'package:json_annotation/json_annotation.dart';
part 'get_device_latest_model.g.dart';

@JsonSerializable()
class GetDeviceLatest {
  List<Items>? items;
  List<dynamic>? events;
  int? time;
  String? version;

  GetDeviceLatest({this.items, this.events, this.time, this.version});

  factory GetDeviceLatest.fromJson(Map<String, dynamic> json) =>
      _$GetDeviceLatestFromJson(json);

  Map<String, dynamic> toJson() => _$GetDeviceLatestToJson(this);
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

  String? sensors;
  String? services;
  String? tail;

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

  factory Items.fromJson(Map<String, dynamic> json) => _$ItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ItemsToJson(this);
}

@JsonSerializable()
class IconColors {
  String? moving;
  String? stopped;
  String? offline;
  String? engine;
  String? blocked;

  IconColors({this.moving, this.stopped, this.offline, this.engine, this.blocked});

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

  Icon({this.id, this.userId, this.type, this.order, this.width, this.height, this.path, this.byStatus});

  factory Icon.fromJson(Map<String, dynamic> json) => _$IconFromJson(json);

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

  factory DriverData.fromJson(Map<String, dynamic> json) => _$DriverDataFromJson(json);

  Map<String, dynamic> toJson() => _$DriverDataToJson(this);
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

  Pivot? pivot;
  Icon? icon;
  Traccar? traccar;

  @JsonKey(name: 'lastValidLatitude')
  double? lastValidLatitude;

  @JsonKey(name: 'lastValidLongitude')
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

  DeviceData({
    this.id,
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
    this.speed,
  });

  factory DeviceData.fromJson(Map<String, dynamic> json) =>
      _$DeviceDataFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceDataToJson(this);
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

  Pivot({this.userId, this.deviceId, this.groupId, this.active, this.currentDriverId, this.timezoneId});

  factory Pivot.fromJson(Map<String, dynamic> json) => _$PivotFromJson(json);

  Map<String, dynamic> toJson() => _$PivotToJson(this);
}

@JsonSerializable()
class Traccar {
  int? id;
  String? name;

  @JsonKey(name: 'uniqueId')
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

  Traccar({
    this.id,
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
    this.databaseId,
  });

  factory Traccar.fromJson(Map<String, dynamic> json) => _$TraccarFromJson(json);

  Map<String, dynamic> toJson() => _$TraccarToJson(this);
}


// import 'package:json_annotation/json_annotation.dart';
// part 'get_device_latest_model.g.dart';
//
// @JsonSerializable()
// class GetDeviceLatest {
//   List<Items>? items;
//   List<dynamic>? events;
//   int? time;
//   String? version;
//
//   GetDeviceLatest({this.items, this.events, this.time, this.version});
//
//   factory GetDeviceLatest.fromJson(Map<String, dynamic> json) =>
//       _$GetDeviceLatestFromJson(json);
//
//   Map<String, dynamic> toJson() => _$GetDeviceLatestToJson(this);
//
// }
//
// @JsonSerializable()
// class Items {
//   int? id;
//   int? alarm;
//   String? name;
//   String? online;
//   String? time;
//   int? timestamp;
//   int? acktimestamp;
//   double? lat;
//   double? lng;
//   int? course;
//   int? speed;
//   int? altitude;
//   String? iconType;
//   String? iconColor;
//   IconColors? iconColors;
//   Icon? icon;
//   String? power;
//   String? address;
//   String? protocol;
//   String? driver;
//   DriverData? driverData;
//   String? sensors;
//   String? services;
//   String? tail;
//   String? distanceUnitHour;
//   String? unitOfDistance;
//   String? unitOfAltitude;
//   String? unitOfCapacity;
//   String? stopDuration;
//   int? stopDurationSec;
//   int? movedTimestamp;
//   bool? engineStatus;
//   String? detectEngine;
//   String? engineHours;
//   double? totalDistance;
//   dynamic? inaccuracy;
//   String? simExpirationDate;
//   DeviceData? deviceData;
//
//   Items(
//       {this.id,
//         this.alarm,
//         this.name,
//         this.online,
//         this.time,
//         this.timestamp,
//         this.acktimestamp,
//         this.lat,
//         this.lng,
//         this.course,
//         this.speed,
//         this.altitude,
//         this.iconType,
//         this.iconColor,
//         this.iconColors,
//         this.icon,
//         this.power,
//         this.address,
//         this.protocol,
//         this.driver,
//         this.driverData,
//         this.sensors,
//         this.services,
//         this.tail,
//         this.distanceUnitHour,
//         this.unitOfDistance,
//         this.unitOfAltitude,
//         this.unitOfCapacity,
//         this.stopDuration,
//         this.stopDurationSec,
//         this.movedTimestamp,
//         this.engineStatus,
//         this.detectEngine,
//         this.engineHours,
//         this.totalDistance,
//         this.inaccuracy,
//         this.simExpirationDate,
//         this.deviceData});
//
//   factory Items.fromJson(Map<String, dynamic> json) =>
//       _$ItemsFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ItemsToJson(this);
// }
//
// @JsonSerializable()
// class IconColors {
//   String? moving;
//   String? stopped;
//   String? offline;
//   String? engine;
//   String? blocked;
//
//   IconColors(
//       {this.moving, this.stopped, this.offline, this.engine, this.blocked});
//
//   factory IconColors.fromJson(Map<String, dynamic> json) =>
//       _$IconColorsFromJson(json);
//
//   Map<String, dynamic> toJson() => _$IconColorsToJson(this);
//
// }
//
// @JsonSerializable()
// class Icon {
//   int? id;
//   dynamic? userId;
//   String? type;
//   int? order;
//   int? width;
//   int? height;
//   String? path;
//   int? byStatus;
//
//   Icon(
//       {this.id,
//         this.userId,
//         this.type,
//         this.order,
//         this.width,
//         this.height,
//         this.path,
//         this.byStatus});
//
//   factory Icon.fromJson(Map<String, dynamic> json) =>
//       _$IconFromJson(json);
//
//   Map<String, dynamic> toJson() => _$IconToJson(this);
// }
//
// @JsonSerializable()
// class DriverData {
//   dynamic? id;
//   dynamic? userId;
//   dynamic? deviceId;
//   dynamic? name;
//   dynamic? rfid;
//   dynamic? phone;
//   dynamic? email;
//   dynamic? description;
//   dynamic? createdAt;
//   dynamic? updatedAt;
//
//   DriverData(
//       {this.id,
//         this.userId,
//         this.deviceId,
//         this.name,
//         this.rfid,
//         this.phone,
//         this.email,
//         this.description,
//         this.createdAt,
//         this.updatedAt});
//
//   factory DriverData.fromJson(Map<String, dynamic> json) =>
//       _$DriverDataFromJson(json);
//
//   Map<String, dynamic> toJson() => _$DriverDataToJson(this);
// }
//
// @JsonSerializable()
// class DeviceData {
//   int? id;
//   int? userId;
//   dynamic? currentDriverId;
//   dynamic? currentDriverRfid;
//   dynamic? timezoneId;
//   int? traccarDeviceId;
//   int? iconId;
//   dynamic? modelId;
//   IconColors? iconColors;
//   int? active;
//   int? kind;
//   int? deleted;
//   String? name;
//   String? imei;
//   int? fuelMeasurementId;
//   String? fuelQuantity;
//   String? fuelPrice;
//   String? fuelPerKm;
//   String? fuelPerH;
//   String? simNumber;
//   dynamic? msisdn;
//   String? deviceModel;
//   String? plateNumber;
//   String? vin;
//   String? registrationNumber;
//   String? objectOwner;
//   String? additionalNotes;
//   dynamic? authentication;
//   String? comment;
//   dynamic? expirationDate;
//   String? simExpirationDate;
//   String? simActivationDate;
//   String? installationDate;
//   String? tailColor;
//   int? tailLength;
//   String? engineHours;
//   String? detectEngine;
//   String? detectSpeed;
//   dynamic? detectDistance;
//   int? minMovingSpeed;
//   int? minFuelFillings;
//   int? minFuelThefts;
//   int? snapToRoad;
//   int? gprsTemplatesOnly;
//   int? validByAvgSpeed;
//   dynamic? maxSpeed;
//   String? parameters;
//   dynamic? currents;
//   String? createdAt;
//   String? updatedAt;
//   dynamic? forward;
//   dynamic? deviceTypeId;
//   int? appTrackerLogin;
//   int? fuelDetectSecAfterStop;
//   dynamic? lbs;
//   String? fuelType;
//   int? fuelEmissions;
//   Pivot? pivot;
//   Icon? icon;
//   Traccar? traccar;
//   double? lastValidLatitude;
//   double? lastValidLongitude;
//   String? latestPositions;
//   String? iconType;
//   int? enable;
//   int? groupId;
//   dynamic? userTimezoneId;
//   String? time;
//   int? course;
//   int? speed;
//
//   DeviceData(
//       {this.id,
//         this.userId,
//         this.currentDriverId,
//         this.currentDriverRfid,
//         this.timezoneId,
//         this.traccarDeviceId,
//         this.iconId,
//         this.modelId,
//         this.iconColors,
//         this.active,
//         this.kind,
//         this.deleted,
//         this.name,
//         this.imei,
//         this.fuelMeasurementId,
//         this.fuelQuantity,
//         this.fuelPrice,
//         this.fuelPerKm,
//         this.fuelPerH,
//         this.simNumber,
//         this.msisdn,
//         this.deviceModel,
//         this.plateNumber,
//         this.vin,
//         this.registrationNumber,
//         this.objectOwner,
//         this.additionalNotes,
//         this.authentication,
//         this.comment,
//         this.expirationDate,
//         this.simExpirationDate,
//         this.simActivationDate,
//         this.installationDate,
//         this.tailColor,
//         this.tailLength,
//         this.engineHours,
//         this.detectEngine,
//         this.detectSpeed,
//         this.detectDistance,
//         this.minMovingSpeed,
//         this.minFuelFillings,
//         this.minFuelThefts,
//         this.snapToRoad,
//         this.gprsTemplatesOnly,
//         this.validByAvgSpeed,
//         this.maxSpeed,
//         this.parameters,
//         this.currents,
//         this.createdAt,
//         this.updatedAt,
//         this.forward,
//         this.deviceTypeId,
//         this.appTrackerLogin,
//         this.fuelDetectSecAfterStop,
//         this.lbs,
//         this.fuelType,
//         this.fuelEmissions,
//         this.pivot,
//         this.icon,
//         this.traccar,
//         this.lastValidLatitude,
//         this.lastValidLongitude,
//         this.latestPositions,
//         this.iconType,
//         this.enable,
//         this.groupId,
//         this.userTimezoneId,
//         this.time,
//         this.course,
//         this.speed});
//
//   factory DeviceData.fromJson(Map<String, dynamic> json) =>
//       _$DeviceDataFromJson(json);
//
//   Map<String, dynamic> toJson() => _$DeviceDataToJson(this);
// }
//
// @JsonSerializable()
// class Pivot {
//   int? userId;
//   int? deviceId;
//   int? groupId;
//   int? active;
//   dynamic? currentDriverId;
//   dynamic? timezoneId;
//
//   Pivot(
//       {this.userId,
//         this.deviceId,
//         this.groupId,
//         this.active,
//         this.currentDriverId,
//         this.timezoneId});
//
//   factory Pivot.fromJson(Map<String, dynamic> json) =>
//       _$PivotFromJson(json);
//
//   Map<String, dynamic> toJson() => _$PivotToJson(this);
// }
//
// @JsonSerializable()
// class Traccar {
//   int? id;
//   String? name;
//   String? uniqueId;
//   int? latestPositionId;
//   double? lastValidLatitude;
//   double? lastValidLongitude;
//   String? other;
//   String? speed;
//   String? time;
//   String? deviceTime;
//   String? serverTime;
//   String? ackTime;
//   int? altitude;
//   int? course;
//   dynamic? power;
//   dynamic? address;
//   String? protocol;
//   String? latestPositions;
//   String? movedAt;
//   String? stopedAt;
//   String? moveBeginAt;
//   String? stopBeginAt;
//   String? parkedEndAt;
//   String? engineOnAt;
//   String? engineOffAt;
//   String? engineChangedAt;
//   String? updatedAt;
//   dynamic? databaseId;
//
//   Traccar(
//       {this.id,
//         this.name,
//         this.uniqueId,
//         this.latestPositionId,
//         this.lastValidLatitude,
//         this.lastValidLongitude,
//         this.other,
//         this.speed,
//         this.time,
//         this.deviceTime,
//         this.serverTime,
//         this.ackTime,
//         this.altitude,
//         this.course,
//         this.power,
//         this.address,
//         this.protocol,
//         this.latestPositions,
//         this.movedAt,
//         this.stopedAt,
//         this.moveBeginAt,
//         this.stopBeginAt,
//         this.parkedEndAt,
//         this.engineOnAt,
//         this.engineOffAt,
//         this.engineChangedAt,
//         this.updatedAt,
//         this.databaseId});
//
//   factory Traccar.fromJson(Map<String, dynamic> json) =>
//       _$TraccarFromJson(json);
//
//   Map<String, dynamic> toJson() => _$TraccarToJson(this);
// }