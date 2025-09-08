// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_alert_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddAlertResponse _$AddAlertResponseFromJson(Map<String, dynamic> json) =>
    AddAlertResponse(
      status: (json['status'] as num?)?.toInt(),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$AddAlertResponseToJson(AddAlertResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
    };
