class GetDeviceLatest {
  List<Items>? items;
  List<dynamic>? events; // changed from List<Null> to List<dynamic>
  int? time;
  String? version;

  GetDeviceLatest({this.items, this.events, this.time, this.version});

  GetDeviceLatest.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
    if (json['events'] != null) {
      events = <dynamic>[]; // dynamic allows any type, including null
      json['events'].forEach((v) {
        events!.add(v); // no need for Null.fromJson
      });
    }
    time = json['time'];
    version = json['version'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    if (events != null) {
      data['events'] = events;
    }
    data['time'] = time;
    data['version'] = version;
    return data;
  }
}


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
  String? iconType;
  String? iconColor;
  IconColors? iconColors;
  Icon? icon;
  String? power;
  String? address;
  String? protocol;
  String? driver;
  DriverData? driverData;
  String? sensors;
  String? services;
  String? tail;
  String? distanceUnitHour;
  String? unitOfDistance;
  String? unitOfAltitude;
  String? unitOfCapacity;
  String? stopDuration;
  int? stopDurationSec;
  int? movedTimestamp;
  bool? engineStatus;
  String? detectEngine;
  String? engineHours;
  double? totalDistance;
  Null? inaccuracy;
  String? simExpirationDate;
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

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    alarm = json['alarm'];
    name = json['name'];
    online = json['online'];
    time = json['time'];
    timestamp = json['timestamp'];
    acktimestamp = json['acktimestamp'];
    lat = json['lat'];
    lng = json['lng'];
    course = json['course'];
    speed = json['speed'];
    altitude = json['altitude'];
    iconType = json['icon_type'];
    iconColor = json['icon_color'];
    iconColors = json['icon_colors'] != null
        ? new IconColors.fromJson(json['icon_colors'])
        : null;
    icon = json['icon'] != null ? new Icon.fromJson(json['icon']) : null;
    power = json['power'];
    address = json['address'];
    protocol = json['protocol'];
    driver = json['driver'];
    driverData = json['driver_data'] != null
        ? new DriverData.fromJson(json['driver_data'])
        : null;
    sensors = json['sensors'];
    services = json['services'];
    tail = json['tail'];
    distanceUnitHour = json['distance_unit_hour'];
    unitOfDistance = json['unit_of_distance'];
    unitOfAltitude = json['unit_of_altitude'];
    unitOfCapacity = json['unit_of_capacity'];
    stopDuration = json['stop_duration'];
    stopDurationSec = json['stop_duration_sec'];
    movedTimestamp = json['moved_timestamp'];
    engineStatus = json['engine_status'];
    detectEngine = json['detect_engine'];
    engineHours = json['engine_hours'];
    totalDistance = json['total_distance'];
    inaccuracy = json['inaccuracy'];
    simExpirationDate = json['sim_expiration_date'];
    deviceData = json['device_data'] != null
        ? new DeviceData.fromJson(json['device_data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['alarm'] = this.alarm;
    data['name'] = this.name;
    data['online'] = this.online;
    data['time'] = this.time;
    data['timestamp'] = this.timestamp;
    data['acktimestamp'] = this.acktimestamp;
    data['lat'] = this.lat;
    data['lng'] = this.lng;
    data['course'] = this.course;
    data['speed'] = this.speed;
    data['altitude'] = this.altitude;
    data['icon_type'] = this.iconType;
    data['icon_color'] = this.iconColor;
    if (this.iconColors != null) {
      data['icon_colors'] = this.iconColors!.toJson();
    }
    if (this.icon != null) {
      data['icon'] = this.icon!.toJson();
    }
    data['power'] = this.power;
    data['address'] = this.address;
    data['protocol'] = this.protocol;
    data['driver'] = this.driver;
    if (this.driverData != null) {
      data['driver_data'] = this.driverData!.toJson();
    }
    data['sensors'] = this.sensors;
    data['services'] = this.services;
    data['tail'] = this.tail;
    data['distance_unit_hour'] = this.distanceUnitHour;
    data['unit_of_distance'] = this.unitOfDistance;
    data['unit_of_altitude'] = this.unitOfAltitude;
    data['unit_of_capacity'] = this.unitOfCapacity;
    data['stop_duration'] = this.stopDuration;
    data['stop_duration_sec'] = this.stopDurationSec;
    data['moved_timestamp'] = this.movedTimestamp;
    data['engine_status'] = this.engineStatus;
    data['detect_engine'] = this.detectEngine;
    data['engine_hours'] = this.engineHours;
    data['total_distance'] = this.totalDistance;
    data['inaccuracy'] = this.inaccuracy;
    data['sim_expiration_date'] = this.simExpirationDate;
    if (this.deviceData != null) {
      data['device_data'] = this.deviceData!.toJson();
    }
    return data;
  }
}

class IconColors {
  String? moving;
  String? stopped;
  String? offline;
  String? engine;
  String? blocked;

  IconColors(
      {this.moving, this.stopped, this.offline, this.engine, this.blocked});

  IconColors.fromJson(Map<String, dynamic> json) {
    moving = json['moving'];
    stopped = json['stopped'];
    offline = json['offline'];
    engine = json['engine'];
    blocked = json['blocked'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['moving'] = this.moving;
    data['stopped'] = this.stopped;
    data['offline'] = this.offline;
    data['engine'] = this.engine;
    data['blocked'] = this.blocked;
    return data;
  }
}

class Icon {
  int? id;
  Null? userId;
  String? type;
  int? order;
  int? width;
  int? height;
  String? path;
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

  Icon.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    type = json['type'];
    order = json['order'];
    width = json['width'];
    height = json['height'];
    path = json['path'];
    byStatus = json['by_status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['type'] = this.type;
    data['order'] = this.order;
    data['width'] = this.width;
    data['height'] = this.height;
    data['path'] = this.path;
    data['by_status'] = this.byStatus;
    return data;
  }
}

class DriverData {
  dynamic id;
  dynamic userId;
  dynamic deviceId;
  dynamic name;
  dynamic rfid;
  dynamic phone;
  dynamic email;
  dynamic description;
  dynamic createdAt;
  dynamic updatedAt;

  DriverData({
    this.id,
    this.userId,
    this.deviceId,
    this.name,
    this.rfid,
    this.phone,
    this.email,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  DriverData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    deviceId = json['device_id'];
    name = json['name'];
    rfid = json['rfid'];
    phone = json['phone'];
    email = json['email'];
    description = json['description'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'device_id': deviceId,
      'name': name,
      'rfid': rfid,
      'phone': phone,
      'email': email,
      'description': description,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}


class DeviceData {
  int? id;
  int? userId;
  dynamic currentDriverId;
  dynamic currentDriverRfid;
  dynamic timezoneId;
  int? traccarDeviceId;
  int? iconId;
  dynamic modelId;
  IconColors? iconColors;
  int? active;
  int? kind;
  int? deleted;
  String? name;
  String? imei;
  int? fuelMeasurementId;
  String? fuelQuantity;
  String? fuelPrice;
  String? fuelPerKm;
  String? fuelPerH;
  String? simNumber;
  dynamic msisdn;
  String? deviceModel;
  String? plateNumber;
  String? vin;
  String? registrationNumber;
  String? objectOwner;
  String? additionalNotes;
  dynamic authentication;
  String? comment;
  dynamic expirationDate;
  String? simExpirationDate;
  String? simActivationDate;
  String? installationDate;
  String? tailColor;
  int? tailLength;
  String? engineHours;
  String? detectEngine;
  String? detectSpeed;
  dynamic detectDistance;
  int? minMovingSpeed;
  int? minFuelFillings;
  int? minFuelThefts;
  int? snapToRoad;
  int? gprsTemplatesOnly;
  int? validByAvgSpeed;
  dynamic maxSpeed;
  String? parameters;
  dynamic currents;
  String? createdAt;
  String? updatedAt;
  dynamic forward;
  dynamic deviceTypeId;
  int? appTrackerLogin;
  int? fuelDetectSecAfterStop;
  dynamic lbs;
  String? fuelType;
  int? fuelEmissions;
  Pivot? pivot;
  Icon? icon;
  Traccar? traccar;
  double? lastValidLatitude;
  double? lastValidLongitude;
  String? latestPositions;
  String? iconType;
  int? enable;
  int? groupId;
  dynamic userTimezoneId;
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

  DeviceData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    currentDriverId = json['current_driver_id'];
    currentDriverRfid = json['current_driver_rfid'];
    timezoneId = json['timezone_id'];
    traccarDeviceId = json['traccar_device_id'];
    iconId = json['icon_id'];
    modelId = json['model_id'];
    iconColors =
    json['icon_colors'] != null ? IconColors.fromJson(json['icon_colors']) : null;
    active = json['active'];
    kind = json['kind'];
    deleted = json['deleted'];
    name = json['name'];
    imei = json['imei'];
    fuelMeasurementId = json['fuel_measurement_id'];
    fuelQuantity = json['fuel_quantity'];
    fuelPrice = json['fuel_price'];
    fuelPerKm = json['fuel_per_km'];
    fuelPerH = json['fuel_per_h'];
    simNumber = json['sim_number'];
    msisdn = json['msisdn'];
    deviceModel = json['device_model'];
    plateNumber = json['plate_number'];
    vin = json['vin'];
    registrationNumber = json['registration_number'];
    objectOwner = json['object_owner'];
    additionalNotes = json['additional_notes'];
    authentication = json['authentication'];
    comment = json['comment'];
    expirationDate = json['expiration_date'];
    simExpirationDate = json['sim_expiration_date'];
    simActivationDate = json['sim_activation_date'];
    installationDate = json['installation_date'];
    tailColor = json['tail_color'];
    tailLength = json['tail_length'];
    engineHours = json['engine_hours'];
    detectEngine = json['detect_engine'];
    detectSpeed = json['detect_speed'];
    detectDistance = json['detect_distance'];
    minMovingSpeed = json['min_moving_speed'];
    minFuelFillings = json['min_fuel_fillings'];
    minFuelThefts = json['min_fuel_thefts'];
    snapToRoad = json['snap_to_road'];
    gprsTemplatesOnly = json['gprs_templates_only'];
    validByAvgSpeed = json['valid_by_avg_speed'];
    maxSpeed = json['max_speed'];
    parameters = json['parameters'];
    currents = json['currents'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    forward = json['forward'];
    deviceTypeId = json['device_type_id'];
    appTrackerLogin = json['app_tracker_login'];
    fuelDetectSecAfterStop = json['fuel_detect_sec_after_stop'];
    lbs = json['lbs'];
    fuelType = json['fuel_type'];
    fuelEmissions = json['fuel_emissions'];
    pivot = json['pivot'] != null ? Pivot.fromJson(json['pivot']) : null;
    icon = json['icon'] != null ? Icon.fromJson(json['icon']) : null;
    traccar = json['traccar'] != null ? Traccar.fromJson(json['traccar']) : null;
    lastValidLatitude = (json['lastValidLatitude'] as num?)?.toDouble();
    lastValidLongitude = (json['lastValidLongitude'] as num?)?.toDouble();
    latestPositions = json['latest_positions'];
    iconType = json['icon_type'];
    enable = json['enable'];
    groupId = json['group_id'];
    userTimezoneId = json['user_timezone_id'];
    time = json['time'];
    course = json['course'];
    speed = json['speed'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['current_driver_id'] = currentDriverId;
    data['current_driver_rfid'] = currentDriverRfid;
    data['timezone_id'] = timezoneId;
    data['traccar_device_id'] = traccarDeviceId;
    data['icon_id'] = iconId;
    data['model_id'] = modelId;
    if (iconColors != null) {
      data['icon_colors'] = iconColors!.toJson();
    }
    data['active'] = active;
    data['kind'] = kind;
    data['deleted'] = deleted;
    data['name'] = name;
    data['imei'] = imei;
    data['fuel_measurement_id'] = fuelMeasurementId;
    data['fuel_quantity'] = fuelQuantity;
    data['fuel_price'] = fuelPrice;
    data['fuel_per_km'] = fuelPerKm;
    data['fuel_per_h'] = fuelPerH;
    data['sim_number'] = simNumber;
    data['msisdn'] = msisdn;
    data['device_model'] = deviceModel;
    data['plate_number'] = plateNumber;
    data['vin'] = vin;
    data['registration_number'] = registrationNumber;
    data['object_owner'] = objectOwner;
    data['additional_notes'] = additionalNotes;
    data['authentication'] = authentication;
    data['comment'] = comment;
    data['expiration_date'] = expirationDate;
    data['sim_expiration_date'] = simExpirationDate;
    data['sim_activation_date'] = simActivationDate;
    data['installation_date'] = installationDate;
    data['tail_color'] = tailColor;
    data['tail_length'] = tailLength;
    data['engine_hours'] = engineHours;
    data['detect_engine'] = detectEngine;
    data['detect_speed'] = detectSpeed;
    data['detect_distance'] = detectDistance;
    data['min_moving_speed'] = minMovingSpeed;
    data['min_fuel_fillings'] = minFuelFillings;
    data['min_fuel_thefts'] = minFuelThefts;
    data['snap_to_road'] = snapToRoad;
    data['gprs_templates_only'] = gprsTemplatesOnly;
    data['valid_by_avg_speed'] = validByAvgSpeed;
    data['max_speed'] = maxSpeed;
    data['parameters'] = parameters;
    data['currents'] = currents;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['forward'] = forward;
    data['device_type_id'] = deviceTypeId;
    data['app_tracker_login'] = appTrackerLogin;
    data['fuel_detect_sec_after_stop'] = fuelDetectSecAfterStop;
    data['lbs'] = lbs;
    data['fuel_type'] = fuelType;
    data['fuel_emissions'] = fuelEmissions;
    if (pivot != null) {
      data['pivot'] = pivot!.toJson();
    }
    if (icon != null) {
      data['icon'] = icon!.toJson();
    }
    if (traccar != null) {
      data['traccar'] = traccar!.toJson();
    }
    data['lastValidLatitude'] = lastValidLatitude;
    data['lastValidLongitude'] = lastValidLongitude;
    data['latest_positions'] = latestPositions;
    data['icon_type'] = iconType;
    data['enable'] = enable;
    data['group_id'] = groupId;
    data['user_timezone_id'] = userTimezoneId;
    data['time'] = time;
    data['course'] = course;
    data['speed'] = speed;
    return data;
  }
}

class Pivot {
  int? userId;
  int? deviceId;
  int? groupId;
  int? active;
  Null? currentDriverId;
  Null? timezoneId;

  Pivot(
      {this.userId,
        this.deviceId,
        this.groupId,
        this.active,
        this.currentDriverId,
        this.timezoneId});

  Pivot.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    deviceId = json['device_id'];
    groupId = json['group_id'];
    active = json['active'];
    currentDriverId = json['current_driver_id'];
    timezoneId = json['timezone_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['user_id'] = this.userId;
    data['device_id'] = this.deviceId;
    data['group_id'] = this.groupId;
    data['active'] = this.active;
    data['current_driver_id'] = this.currentDriverId;
    data['timezone_id'] = this.timezoneId;
    return data;
  }
}

class Traccar {
  int? id;
  String? name;
  String? uniqueId;
  int? latestPositionId;
  double? lastValidLatitude;
  double? lastValidLongitude;
  String? other;
  String? speed;
  String? time;
  String? deviceTime;
  String? serverTime;
  String? ackTime;
  int? altitude;
  int? course;
  Null? power;
  Null? address;
  String? protocol;
  String? latestPositions;
  String? movedAt;
  String? stopedAt;
  String? moveBeginAt;
  String? stopBeginAt;
  String? parkedEndAt;
  String? engineOnAt;
  String? engineOffAt;
  String? engineChangedAt;
  String? updatedAt;
  Null? databaseId;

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

  Traccar.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    uniqueId = json['uniqueId'];
    latestPositionId = json['latestPosition_id'];
    lastValidLatitude = json['lastValidLatitude'];
    lastValidLongitude = json['lastValidLongitude'];
    other = json['other'];
    speed = json['speed'];
    time = json['time'];
    deviceTime = json['device_time'];
    serverTime = json['server_time'];
    ackTime = json['ack_time'];
    altitude = json['altitude'];
    course = json['course'];
    power = json['power'];
    address = json['address'];
    protocol = json['protocol'];
    latestPositions = json['latest_positions'];
    movedAt = json['moved_at'];
    stopedAt = json['stoped_at'];
    moveBeginAt = json['move_begin_at'];
    stopBeginAt = json['stop_begin_at'];
    parkedEndAt = json['parked_end_at'];
    engineOnAt = json['engine_on_at'];
    engineOffAt = json['engine_off_at'];
    engineChangedAt = json['engine_changed_at'];
    updatedAt = json['updated_at'];
    databaseId = json['database_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['uniqueId'] = this.uniqueId;
    data['latestPosition_id'] = this.latestPositionId;
    data['lastValidLatitude'] = this.lastValidLatitude;
    data['lastValidLongitude'] = this.lastValidLongitude;
    data['other'] = this.other;
    data['speed'] = this.speed;
    data['time'] = this.time;
    data['device_time'] = this.deviceTime;
    data['server_time'] = this.serverTime;
    data['ack_time'] = this.ackTime;
    data['altitude'] = this.altitude;
    data['course'] = this.course;
    data['power'] = this.power;
    data['address'] = this.address;
    data['protocol'] = this.protocol;
    data['latest_positions'] = this.latestPositions;
    data['moved_at'] = this.movedAt;
    data['stoped_at'] = this.stopedAt;
    data['move_begin_at'] = this.moveBeginAt;
    data['stop_begin_at'] = this.stopBeginAt;
    data['parked_end_at'] = this.parkedEndAt;
    data['engine_on_at'] = this.engineOnAt;
    data['engine_off_at'] = this.engineOffAt;
    data['engine_changed_at'] = this.engineChangedAt;
    data['updated_at'] = this.updatedAt;
    data['database_id'] = this.databaseId;
    return data;
  }
}