// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_geofence_list_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetGeofenceListModel _$GetGeofenceListModelFromJson(
        Map<String, dynamic> json) =>
    GetGeofenceListModel(
      items: json['items'] == null
          ? null
          : Items.fromJson(json['items'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GetGeofenceListModelToJson(
        GetGeofenceListModel instance) =>
    <String, dynamic>{
      'items': instance.items,
    };

Items _$ItemsFromJson(Map<String, dynamic> json) => Items(
      geofences: (json['geofences'] as List<dynamic>?)
          ?.map((e) => Geofence.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ItemsToJson(Items instance) => <String, dynamic>{
      'geofences': instance.geofences,
    };

Geofence _$GeofenceFromJson(Map<String, dynamic> json) => Geofence(
      id: (json['id'] as num?)?.toInt(),
      userId: (json['user_id'] as num?)?.toInt(),
      groupId: (json['group_id'] as num?)?.toInt(),
      active: (json['active'] as num?)?.toInt(),
      name: json['name'] as String?,
      coordinates: json['coordinates'] as String?,
      polygonColor: json['polygon_color'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      type: json['type'] as String?,
      radius: (json['radius'] as num?)?.toInt(),
      center: json['center'] == null
          ? null
          : GeoCenter.fromJson(json['center'] as Map<String, dynamic>),
      deviceId: (json['device_id'] as num?)?.toInt(),
      speedLimit: (json['speed_limit'] as num?)?.toInt(),
      diemRateId: json['diem_rate_id'],
      additional: json['additional'],
    );

Map<String, dynamic> _$GeofenceToJson(Geofence instance) => <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'group_id': instance.groupId,
      'active': instance.active,
      'name': instance.name,
      'coordinates': instance.coordinates,
      'polygon_color': instance.polygonColor,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'type': instance.type,
      'radius': instance.radius,
      'center': instance.center,
      'device_id': instance.deviceId,
      'speed_limit': instance.speedLimit,
      'diem_rate_id': instance.diemRateId,
      'additional': instance.additional,
    };

GeoCenter _$GeoCenterFromJson(Map<String, dynamic> json) => GeoCenter(
      lat: (json['lat'] as num?)?.toInt(),
      lng: (json['lng'] as num?)?.toInt(),
    );

Map<String, dynamic> _$GeoCenterToJson(GeoCenter instance) => <String, dynamic>{
      'lat': instance.lat,
      'lng': instance.lng,
    };
