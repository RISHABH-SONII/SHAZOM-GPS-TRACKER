// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VehicleListResponse _$VehicleListResponseFromJson(Map<String, dynamic> json) =>
    VehicleListResponse(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] as String?,
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => Items.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$VehicleListResponseToJson(
        VehicleListResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'items': instance.items,
    };

Items _$ItemsFromJson(Map<String, dynamic> json) => Items(
      id: (json['id'] as num?)?.toInt(),
      alarm: (json['alarm'] as num?)?.toInt(),
      name: json['name'] as String?,
      online: json['online'] as String?,
      time: json['time'] as String?,
      timestamp: (json['timestamp'] as num?)?.toInt(),
      acktimestamp: (json['acktimestamp'] as num?)?.toInt(),
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      course: (json['course'] as num?)?.toInt(),
      speed: (json['speed'] as num?)?.toInt(),
      altitude: (json['altitude'] as num?)?.toInt(),
      iconType: json['icon_type'] as String?,
      iconColor: json['icon_color'] as String?,
      iconColors: json['icon_colors'] == null
          ? null
          : IconColors.fromJson(json['icon_colors'] as Map<String, dynamic>),
      icon: json['icon'] == null
          ? null
          : Icon.fromJson(json['icon'] as Map<String, dynamic>),
      power: json['power'] as String?,
      address: json['address'] as String?,
      protocol: json['protocol'] as String?,
      driver: json['driver'] as String?,
      driverData: json['driver_data'] == null
          ? null
          : DriverData.fromJson(json['driver_data'] as Map<String, dynamic>),
      sensors: (json['sensors'] as List<dynamic>?)
          ?.map((e) => Sensors.fromJson(e as Map<String, dynamic>))
          .toList(),
      services: (json['services'] as List<dynamic>?)
          ?.map((e) => Services.fromJson(e as Map<String, dynamic>))
          .toList(),
      tail: (json['tail'] as List<dynamic>?)
          ?.map((e) => Tail.fromJson(e as Map<String, dynamic>))
          .toList(),
      distanceUnitHour: json['distance_unit_hour'] as String?,
      unitOfDistance: json['unit_of_distance'] as String?,
      unitOfAltitude: json['unit_of_altitude'] as String?,
      unitOfCapacity: json['unit_of_capacity'] as String?,
      stopDuration: json['stop_duration'] as String?,
      stopDurationSec: (json['stop_duration_sec'] as num?)?.toInt(),
      movedTimestamp: (json['moved_timestamp'] as num?)?.toInt(),
      engineStatus: json['engine_status'] as bool?,
      detectEngine: json['detect_engine'] as String?,
      engineHours: json['engine_hours'] as String?,
      totalDistance: (json['total_distance'] as num?)?.toDouble(),
      inaccuracy: json['inaccuracy'],
      simExpirationDate: json['sim_expiration_date'] as String?,
      deviceData: json['device_data'] == null
          ? null
          : DeviceData.fromJson(json['device_data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ItemsToJson(Items instance) => <String, dynamic>{
      'id': instance.id,
      'alarm': instance.alarm,
      'name': instance.name,
      'online': instance.online,
      'time': instance.time,
      'timestamp': instance.timestamp,
      'acktimestamp': instance.acktimestamp,
      'lat': instance.lat,
      'lng': instance.lng,
      'course': instance.course,
      'speed': instance.speed,
      'altitude': instance.altitude,
      'icon_type': instance.iconType,
      'icon_color': instance.iconColor,
      'icon_colors': instance.iconColors,
      'icon': instance.icon,
      'power': instance.power,
      'address': instance.address,
      'protocol': instance.protocol,
      'driver': instance.driver,
      'driver_data': instance.driverData,
      'sensors': instance.sensors,
      'services': instance.services,
      'tail': instance.tail,
      'distance_unit_hour': instance.distanceUnitHour,
      'unit_of_distance': instance.unitOfDistance,
      'unit_of_altitude': instance.unitOfAltitude,
      'unit_of_capacity': instance.unitOfCapacity,
      'stop_duration': instance.stopDuration,
      'stop_duration_sec': instance.stopDurationSec,
      'moved_timestamp': instance.movedTimestamp,
      'engine_status': instance.engineStatus,
      'detect_engine': instance.detectEngine,
      'engine_hours': instance.engineHours,
      'total_distance': instance.totalDistance,
      'inaccuracy': instance.inaccuracy,
      'sim_expiration_date': instance.simExpirationDate,
      'device_data': instance.deviceData,
    };

IconColors _$IconColorsFromJson(Map<String, dynamic> json) => IconColors(
      moving: json['moving'] as String?,
      stopped: json['stopped'] as String?,
      offline: json['offline'] as String?,
      engine: json['engine'] as String?,
      blocked: json['blocked'] as String?,
    );

Map<String, dynamic> _$IconColorsToJson(IconColors instance) =>
    <String, dynamic>{
      'moving': instance.moving,
      'stopped': instance.stopped,
      'offline': instance.offline,
      'engine': instance.engine,
      'blocked': instance.blocked,
    };

Icon _$IconFromJson(Map<String, dynamic> json) => Icon(
      id: (json['id'] as num?)?.toInt(),
      userId: json['user_id'],
      type: json['type'] as String?,
      order: (json['order'] as num?)?.toInt(),
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      path: json['path'] as String?,
      byStatus: (json['by_status'] as num?)?.toInt(),
    );

Map<String, dynamic> _$IconToJson(Icon instance) => <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'type': instance.type,
      'order': instance.order,
      'width': instance.width,
      'height': instance.height,
      'path': instance.path,
      'by_status': instance.byStatus,
    };

DriverData _$DriverDataFromJson(Map<String, dynamic> json) => DriverData(
      id: json['id'],
      userId: json['user_id'],
      deviceId: json['device_id'],
      name: json['name'],
      rfid: json['rfid'],
      phone: json['phone'],
      email: json['email'],
      description: json['description'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );

Map<String, dynamic> _$DriverDataToJson(DriverData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'device_id': instance.deviceId,
      'name': instance.name,
      'rfid': instance.rfid,
      'phone': instance.phone,
      'email': instance.email,
      'description': instance.description,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

Sensors _$SensorsFromJson(Map<String, dynamic> json) => Sensors(
      id: (json['id'] as num?)?.toInt(),
      type: json['type'] as String?,
      name: json['name'] as String?,
      showInPopup: (json['show_in_popup'] as num?)?.toInt(),
      value: json['value'] as String?,
      val: json['val'],
      scaleValue: (json['scale_value'] as num?)?.toInt(),
      tagName: json['tag_name'] as String?,
    );

Map<String, dynamic> _$SensorsToJson(Sensors instance) => <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'name': instance.name,
      'show_in_popup': instance.showInPopup,
      'value': instance.value,
      'val': instance.val,
      'scale_value': instance.scaleValue,
      'tag_name': instance.tagName,
    };

Services _$ServicesFromJson(Map<String, dynamic> json) => Services(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      value: json['value'],
      expiring: json['expiring'] as bool?,
      expirationBy: json['expiration_by'] as String?,
    );

Map<String, dynamic> _$ServicesToJson(Services instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'value': instance.value,
      'expiring': instance.expiring,
      'expiration_by': instance.expirationBy,
    };

Tail _$TailFromJson(Map<String, dynamic> json) => Tail(
      lat: json['lat'] as String?,
      lng: json['lng'] as String?,
    );

Map<String, dynamic> _$TailToJson(Tail instance) => <String, dynamic>{
      'lat': instance.lat,
      'lng': instance.lng,
    };

DeviceData _$DeviceDataFromJson(Map<String, dynamic> json) => DeviceData(
      id: (json['id'] as num?)?.toInt(),
      userId: (json['user_id'] as num?)?.toInt(),
      currentDriverId: json['current_driver_id'],
      currentDriverRfid: json['current_driver_rfid'],
      timezoneId: json['timezone_id'],
      traccarDeviceId: (json['traccar_device_id'] as num?)?.toInt(),
      iconId: (json['icon_id'] as num?)?.toInt(),
      modelId: json['model_id'],
      iconColors: json['icon_colors'] == null
          ? null
          : IconColors.fromJson(json['icon_colors'] as Map<String, dynamic>),
      active: (json['active'] as num?)?.toInt(),
      kind: (json['kind'] as num?)?.toInt(),
      deleted: (json['deleted'] as num?)?.toInt(),
      name: json['name'] as String?,
      imei: json['imei'] as String?,
      fuelMeasurementId: (json['fuel_measurement_id'] as num?)?.toInt(),
      fuelQuantity: json['fuel_quantity'] as String?,
      fuelPrice: json['fuel_price'] as String?,
      fuelPerKm: json['fuel_per_km'] as String?,
      fuelPerH: json['fuel_per_h'] as String?,
      simNumber: json['sim_number'] as String?,
      msisdn: json['msisdn'],
      deviceModel: json['device_model'] as String?,
      plateNumber: json['plate_number'] as String?,
      vin: json['vin'] as String?,
      registrationNumber: json['registration_number'] as String?,
      objectOwner: json['object_owner'] as String?,
      additionalNotes: json['additional_notes'] as String?,
      authentication: json['authentication'],
      comment: json['comment'] as String?,
      expirationDate: json['expiration_date'],
      simExpirationDate: json['sim_expiration_date'] as String?,
      simActivationDate: json['sim_activation_date'] as String?,
      installationDate: json['installation_date'] as String?,
      tailColor: json['tail_color'] as String?,
      tailLength: (json['tail_length'] as num?)?.toInt(),
      engineHours: json['engine_hours'] as String?,
      detectEngine: json['detect_engine'] as String?,
      detectSpeed: json['detect_speed'] as String?,
      detectDistance: json['detect_distance'],
      minMovingSpeed: (json['min_moving_speed'] as num?)?.toInt(),
      minFuelFillings: (json['min_fuel_fillings'] as num?)?.toInt(),
      minFuelThefts: (json['min_fuel_thefts'] as num?)?.toInt(),
      snapToRoad: (json['snap_to_road'] as num?)?.toInt(),
      gprsTemplatesOnly: (json['gprs_templates_only'] as num?)?.toInt(),
      validByAvgSpeed: (json['valid_by_avg_speed'] as num?)?.toInt(),
      maxSpeed: json['max_speed'],
      parameters: json['parameters'] as String?,
      currents: json['currents'],
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      forward: json['forward'],
      deviceTypeId: json['device_type_id'],
      appTrackerLogin: (json['app_tracker_login'] as num?)?.toInt(),
      fuelDetectSecAfterStop:
          (json['fuel_detect_sec_after_stop'] as num?)?.toInt(),
      lbs: json['lbs'],
      fuelType: json['fuel_type'] as String?,
      fuelEmissions: (json['fuel_emissions'] as num?)?.toInt(),
      users: (json['users'] as List<dynamic>?)
          ?.map((e) => Users.fromJson(e as Map<String, dynamic>))
          .toList(),
      pivot: json['pivot'] == null
          ? null
          : Pivot.fromJson(json['pivot'] as Map<String, dynamic>),
      icon: json['icon'] == null
          ? null
          : Icon.fromJson(json['icon'] as Map<String, dynamic>),
      traccar: json['traccar'] == null
          ? null
          : Traccar.fromJson(json['traccar'] as Map<String, dynamic>),
      lastValidLatitude: (json['lastValidLatitude'] as num?)?.toDouble(),
      lastValidLongitude: (json['lastValidLongitude'] as num?)?.toDouble(),
      latestPositions: json['latest_positions'] as String?,
      iconType: json['icon_type'] as String?,
      enable: (json['enable'] as num?)?.toInt(),
      groupId: (json['group_id'] as num?)?.toInt(),
      userTimezoneId: json['user_timezone_id'],
      time: json['time'] as String?,
      course: (json['course'] as num?)?.toInt(),
      speed: (json['speed'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DeviceDataToJson(DeviceData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'current_driver_id': instance.currentDriverId,
      'current_driver_rfid': instance.currentDriverRfid,
      'timezone_id': instance.timezoneId,
      'traccar_device_id': instance.traccarDeviceId,
      'icon_id': instance.iconId,
      'model_id': instance.modelId,
      'icon_colors': instance.iconColors,
      'active': instance.active,
      'kind': instance.kind,
      'deleted': instance.deleted,
      'name': instance.name,
      'imei': instance.imei,
      'fuel_measurement_id': instance.fuelMeasurementId,
      'fuel_quantity': instance.fuelQuantity,
      'fuel_price': instance.fuelPrice,
      'fuel_per_km': instance.fuelPerKm,
      'fuel_per_h': instance.fuelPerH,
      'sim_number': instance.simNumber,
      'msisdn': instance.msisdn,
      'device_model': instance.deviceModel,
      'plate_number': instance.plateNumber,
      'vin': instance.vin,
      'registration_number': instance.registrationNumber,
      'object_owner': instance.objectOwner,
      'additional_notes': instance.additionalNotes,
      'authentication': instance.authentication,
      'comment': instance.comment,
      'expiration_date': instance.expirationDate,
      'sim_expiration_date': instance.simExpirationDate,
      'sim_activation_date': instance.simActivationDate,
      'installation_date': instance.installationDate,
      'tail_color': instance.tailColor,
      'tail_length': instance.tailLength,
      'engine_hours': instance.engineHours,
      'detect_engine': instance.detectEngine,
      'detect_speed': instance.detectSpeed,
      'detect_distance': instance.detectDistance,
      'min_moving_speed': instance.minMovingSpeed,
      'min_fuel_fillings': instance.minFuelFillings,
      'min_fuel_thefts': instance.minFuelThefts,
      'snap_to_road': instance.snapToRoad,
      'gprs_templates_only': instance.gprsTemplatesOnly,
      'valid_by_avg_speed': instance.validByAvgSpeed,
      'max_speed': instance.maxSpeed,
      'parameters': instance.parameters,
      'currents': instance.currents,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'forward': instance.forward,
      'device_type_id': instance.deviceTypeId,
      'app_tracker_login': instance.appTrackerLogin,
      'fuel_detect_sec_after_stop': instance.fuelDetectSecAfterStop,
      'lbs': instance.lbs,
      'fuel_type': instance.fuelType,
      'fuel_emissions': instance.fuelEmissions,
      'users': instance.users,
      'pivot': instance.pivot,
      'icon': instance.icon,
      'traccar': instance.traccar,
      'lastValidLatitude': instance.lastValidLatitude,
      'lastValidLongitude': instance.lastValidLongitude,
      'latest_positions': instance.latestPositions,
      'icon_type': instance.iconType,
      'enable': instance.enable,
      'group_id': instance.groupId,
      'user_timezone_id': instance.userTimezoneId,
      'time': instance.time,
      'course': instance.course,
      'speed': instance.speed,
    };

Users _$UsersFromJson(Map<String, dynamic> json) => Users(
      id: (json['id'] as num?)?.toInt(),
      email: json['email'] as String?,
    );

Map<String, dynamic> _$UsersToJson(Users instance) => <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
    };

Pivot _$PivotFromJson(Map<String, dynamic> json) => Pivot(
      userId: (json['user_id'] as num?)?.toInt(),
      deviceId: (json['device_id'] as num?)?.toInt(),
      groupId: (json['group_id'] as num?)?.toInt(),
      active: (json['active'] as num?)?.toInt(),
      currentDriverId: json['current_driver_id'],
      timezoneId: json['timezone_id'],
    );

Map<String, dynamic> _$PivotToJson(Pivot instance) => <String, dynamic>{
      'user_id': instance.userId,
      'device_id': instance.deviceId,
      'group_id': instance.groupId,
      'active': instance.active,
      'current_driver_id': instance.currentDriverId,
      'timezone_id': instance.timezoneId,
    };

Traccar _$TraccarFromJson(Map<String, dynamic> json) => Traccar(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      uniqueId: json['uniqueId'] as String?,
      latestPositionId: (json['latestPosition_id'] as num?)?.toInt(),
      lastValidLatitude: (json['lastValidLatitude'] as num?)?.toDouble(),
      lastValidLongitude: (json['lastValidLongitude'] as num?)?.toDouble(),
      other: json['other'] as String?,
      speed: json['speed'] as String?,
      time: json['time'] as String?,
      deviceTime: json['device_time'] as String?,
      serverTime: json['server_time'] as String?,
      ackTime: json['ack_time'] as String?,
      altitude: (json['altitude'] as num?)?.toInt(),
      course: (json['course'] as num?)?.toInt(),
      power: json['power'],
      address: json['address'],
      protocol: json['protocol'] as String?,
      latestPositions: json['latest_positions'] as String?,
      movedAt: json['moved_at'] as String?,
      stopedAt: json['stoped_at'] as String?,
      moveBeginAt: json['move_begin_at'] as String?,
      stopBeginAt: json['stop_begin_at'] as String?,
      parkedEndAt: json['parked_end_at'] as String?,
      engineOnAt: json['engine_on_at'] as String?,
      engineOffAt: json['engine_off_at'] as String?,
      engineChangedAt: json['engine_changed_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      databaseId: json['database_id'],
    );

Map<String, dynamic> _$TraccarToJson(Traccar instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'uniqueId': instance.uniqueId,
      'latestPosition_id': instance.latestPositionId,
      'lastValidLatitude': instance.lastValidLatitude,
      'lastValidLongitude': instance.lastValidLongitude,
      'other': instance.other,
      'speed': instance.speed,
      'time': instance.time,
      'device_time': instance.deviceTime,
      'server_time': instance.serverTime,
      'ack_time': instance.ackTime,
      'altitude': instance.altitude,
      'course': instance.course,
      'power': instance.power,
      'address': instance.address,
      'protocol': instance.protocol,
      'latest_positions': instance.latestPositions,
      'moved_at': instance.movedAt,
      'stoped_at': instance.stopedAt,
      'move_begin_at': instance.moveBeginAt,
      'stop_begin_at': instance.stopBeginAt,
      'parked_end_at': instance.parkedEndAt,
      'engine_on_at': instance.engineOnAt,
      'engine_off_at': instance.engineOffAt,
      'engine_changed_at': instance.engineChangedAt,
      'updated_at': instance.updatedAt,
      'database_id': instance.databaseId,
    };
