import 'package:json_annotation/json_annotation.dart';
 part 'LiveTracking.g.dart';

@JsonSerializable()
class LiveTracking {
  List<ItemsLive>? items;

  LiveTracking({this.items});

  factory LiveTracking.fromJson(Map<String, dynamic> json) =>
      _$LiveTrackingFromJson(json);

  Map<String, dynamic> toJson() => _$LiveTrackingToJson(this);
}

@JsonSerializable()
class ItemsLive {
  int? id;
  double? lat;
  double? lng;

  ItemsLive({this.id, this.lat, this.lng});

  factory ItemsLive.fromJson(Map<String, dynamic> json) =>
      _$ItemsLiveFromJson(json);

  Map<String, dynamic> toJson() => _$ItemsLiveToJson(this);

}