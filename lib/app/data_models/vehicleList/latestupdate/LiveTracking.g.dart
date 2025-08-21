// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'LiveTracking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LiveTracking _$LiveTrackingFromJson(Map<String, dynamic> json) => LiveTracking(
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => ItemsLive.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$LiveTrackingToJson(LiveTracking instance) =>
    <String, dynamic>{
      'items': instance.items,
    };

ItemsLive _$ItemsLiveFromJson(Map<String, dynamic> json) => ItemsLive(
      id: (json['id'] as num?)?.toInt(),
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ItemsLiveToJson(ItemsLive instance) => <String, dynamic>{
      'id': instance.id,
      'lat': instance.lat,
      'lng': instance.lng,
    };
