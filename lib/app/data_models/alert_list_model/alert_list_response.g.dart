// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlertListResponse _$AlertListResponseFromJson(Map<String, dynamic> json) =>
    AlertListResponse(
      status: (json['status'] as num?)?.toInt() ?? 0,
      items: json['items'] == null
          ? null
          : Items.fromJson(json['items'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AlertListResponseToJson(AlertListResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'items': instance.items,
    };

Items _$ItemsFromJson(Map<String, dynamic> json) => Items(
      alerts: (json['alerts'] as List<dynamic>?)
              ?.map((e) => Alerts.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$ItemsToJson(Items instance) => <String, dynamic>{
      'alerts': instance.alerts,
    };

Alerts _$AlertsFromJson(Map<String, dynamic> json) => Alerts(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      active: (json['active'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      forAllUserDevices: (json['for_all_user_devices'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
      zone: (json['zone'] as num?)?.toInt() ?? 0,
      schedule: (json['schedule'] as num?)?.toInt() ?? 0,
      ignitionDuration: (json['ignition_duration'] as num?)?.toInt() ?? 0,
      devices: (json['devices'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          [],
      drivers: json['drivers'] as List<dynamic>? ?? [],
      geofences: json['geofences'] as List<dynamic>? ?? [],
      eventsCustom: json['events_custom'] as List<dynamic>? ?? [],
    );

Map<String, dynamic> _$AlertsToJson(Alerts instance) => <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'active': instance.active,
      'name': instance.name,
      'type': instance.type,
      'for_all_user_devices': instance.forAllUserDevices,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'zone': instance.zone,
      'schedule': instance.schedule,
      'ignition_duration': instance.ignitionDuration,
      'devices': instance.devices,
      'drivers': instance.drivers,
      'geofences': instance.geofences,
      'events_custom': instance.eventsCustom,
    };
