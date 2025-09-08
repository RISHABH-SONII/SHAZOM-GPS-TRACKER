import 'package:json_annotation/json_annotation.dart';

part 'add_alert_response.g.dart';

/// Basic response for addAlert
@JsonSerializable()
class AddAlertResponse {
  final int? status;
  final String? message;

  AddAlertResponse({this.status, this.message});

  factory AddAlertResponse.fromJson(Map<String, dynamic> json) =>
      _$AddAlertResponseFromJson(json);
  Map<String, dynamic> toJson() => _$AddAlertResponseToJson(this);
}
