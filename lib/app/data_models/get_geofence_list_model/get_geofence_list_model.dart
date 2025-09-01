import 'package:json_annotation/json_annotation.dart';

part 'get_geofence_list_model.g.dart';

@JsonSerializable()
class GetGeofenceListModel {
  @JsonKey(name: 'items')
  Items? items;

  GetGeofenceListModel({this.items});

  factory GetGeofenceListModel.fromJson(Map<String, dynamic> json) => _$GetGeofenceListModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetGeofenceListModelToJson(this);
}

@JsonSerializable()
class Items {
  @JsonKey(name: 'geofences')
  List<Geofence>? geofences;

  Items({this.geofences});

  factory Items.fromJson(Map<String, dynamic> json) => _$ItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ItemsToJson(this);
}

@JsonSerializable()
class Geofence {
  @JsonKey(name: 'id')
  int? id;

  @JsonKey(name: 'user_id')
  int? userId;

  @JsonKey(name: 'group_id')
  int? groupId;

  @JsonKey(name: 'active')
  int? active;

  @JsonKey(name: 'name')
  String? name;

  @JsonKey(name: 'coordinates')
  String? coordinates;

  @JsonKey(name: 'polygon_color')
  String? polygonColor;

  @JsonKey(name: 'created_at')
  DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  DateTime? updatedAt;

  @JsonKey(name: 'type')
  String? type;

  @JsonKey(name: 'radius')
  int? radius;

  @JsonKey(name: 'center')
  GeoCenter? center;

  @JsonKey(name: 'device_id')
  int? deviceId;

  @JsonKey(name: 'speed_limit')
  int? speedLimit;

  @JsonKey(name: 'diem_rate_id')
  dynamic diemRateId;

  @JsonKey(name: 'additional')
  dynamic additional;

  Geofence({
    this.id,
    this.userId,
    this.groupId,
    this.active,
    this.name,
    this.coordinates,
    this.polygonColor,
    this.createdAt,
    this.updatedAt,
    this.type,
    this.radius,
    this.center,
    this.deviceId,
    this.speedLimit,
    this.diemRateId,
    this.additional,
  });

  factory Geofence.fromJson(Map<String, dynamic> json) => _$GeofenceFromJson(json);

  Map<String, dynamic> toJson() => _$GeofenceToJson(this);
}

@JsonSerializable()
class GeoCenter {
  @JsonKey(name: 'lat')
  int? lat;

  @JsonKey(name: 'lng')
  int? lng;

  GeoCenter({this.lat, this.lng});

  factory GeoCenter.fromJson(Map<String, dynamic> json) => _$GeoCenterFromJson(json);

  Map<String, dynamic> toJson() => _$GeoCenterToJson(this);
}
