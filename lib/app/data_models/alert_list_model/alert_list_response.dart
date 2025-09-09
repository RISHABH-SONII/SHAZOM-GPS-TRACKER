import 'package:json_annotation/json_annotation.dart';

part 'alert_list_response.g.dart';

@JsonSerializable()
class AlertListResponse {
  @JsonKey(defaultValue: 0)
  final int status;
  final Items? items;

  const AlertListResponse({
    required this.status,
    this.items,
  });

  factory AlertListResponse.fromJson(Map<String, dynamic> json) =>
      _$AlertListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AlertListResponseToJson(this);

  AlertListResponse copyWith({
    int? status,
    Items? items,
  }) {
    return AlertListResponse(
      status: status ?? this.status,
      items: items ?? this.items,
    );
  }
}

@JsonSerializable()
class Items {
  @JsonKey(defaultValue: [])
  final List<Alerts> alerts;

  const Items({
    required this.alerts,
  });

  factory Items.fromJson(Map<String, dynamic> json) =>
      _$ItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ItemsToJson(this);

  Items copyWith({
    List<Alerts>? alerts,
  }) {
    return Items(
      alerts: alerts ?? this.alerts,
    );
  }
}

@JsonSerializable()
class Alerts {
  @JsonKey(defaultValue: 0)
  final int id;
  @JsonKey(name: 'user_id', defaultValue: 0)
  final int userId;
  @JsonKey(defaultValue: 0)
  final int active;
  @JsonKey(defaultValue: '')
  final String name;
  @JsonKey(defaultValue: '')
  final String type;
  @JsonKey(name: 'for_all_user_devices', defaultValue: 0)
  final int forAllUserDevices;
  @JsonKey(name: 'created_at', defaultValue: '')
  final String createdAt;
  @JsonKey(name: 'updated_at', defaultValue: '')
  final String updatedAt;
  @JsonKey(defaultValue: 0)
  final int zone;
  @JsonKey(defaultValue: 0)
  final int schedule;
  @JsonKey(name: 'ignition_duration', defaultValue: 0)
  final int ignitionDuration;
  @JsonKey(defaultValue: [])
  final List<int> devices;
  @JsonKey(defaultValue: [])
  final List<dynamic> drivers;
  @JsonKey(defaultValue: [])
  final List<dynamic> geofences;
  @JsonKey(name: 'events_custom', defaultValue: [])
  final List<dynamic> eventsCustom;

  const Alerts({
    required this.id,
    required this.userId,
    required this.active,
    required this.name,
    required this.type,
    required this.forAllUserDevices,
    required this.createdAt,
    required this.updatedAt,
    required this.zone,
    required this.schedule,
    required this.ignitionDuration,
    required this.devices,
    required this.drivers,
    required this.geofences,
    required this.eventsCustom,
  });

  factory Alerts.fromJson(Map<String, dynamic> json) =>
      _$AlertsFromJson(json);

  Map<String, dynamic> toJson() => _$AlertsToJson(this);

  Alerts copyWith({
    int? id,
    int? userId,
    int? active,
    String? name,
    String? type,
    int? forAllUserDevices,
    String? createdAt,
    String? updatedAt,
    int? zone,
    int? schedule,
    int? ignitionDuration,
    List<int>? devices,
    List<dynamic>? drivers,
    List<dynamic>? geofences,
    List<dynamic>? eventsCustom,
  }) {
    return Alerts(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      active: active ?? this.active,
      name: name ?? this.name,
      type: type ?? this.type,
      forAllUserDevices: forAllUserDevices ?? this.forAllUserDevices,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      zone: zone ?? this.zone,
      schedule: schedule ?? this.schedule,
      ignitionDuration: ignitionDuration ?? this.ignitionDuration,
      devices: devices ?? this.devices,
      drivers: drivers ?? this.drivers,
      geofences: geofences ?? this.geofences,
      eventsCustom: eventsCustom ?? this.eventsCustom,
    );
  }
}
