// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_type.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportType _$ReportTypeFromJson(Map<String, dynamic> json) => ReportType(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
    );

Map<String, dynamic> _$ReportTypeToJson(ReportType instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
    };
