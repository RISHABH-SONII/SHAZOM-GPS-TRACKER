// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_command_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendCommandDataModel _$SendCommandDataModelFromJson(
        Map<String, dynamic> json) =>
    SendCommandDataModel(
      devicesSms: (json['devices_sms'] as List<dynamic>?)
          ?.map((e) => DevicesSms.fromJson(e as Map<String, dynamic>))
          .toList(),
      devicesGprs: (json['devices_gprs'] as List<dynamic>?)
          ?.map((e) => DevicesGprs.fromJson(e as Map<String, dynamic>))
          .toList(),
      smsTemplates: (json['sms_templates'] as List<dynamic>?)
          ?.map((e) => SmsTemplates.fromJson(e as Map<String, dynamic>))
          .toList(),
      gprsTemplates: (json['gprs_templates'] as List<dynamic>?)
          ?.map((e) => GprsTemplates.fromJson(e as Map<String, dynamic>))
          .toList(),
      commands: (json['commands'] as List<dynamic>?)
          ?.map((e) => Commands.fromJson(e as Map<String, dynamic>))
          .toList(),
      units: (json['units'] as List<dynamic>?)
          ?.map((e) => Units.fromJson(e as Map<String, dynamic>))
          .toList(),
      numberIndex: (json['number_index'] as List<dynamic>?)
          ?.map((e) => NumberIndex.fromJson(e as Map<String, dynamic>))
          .toList(),
      actions: (json['actions'] as List<dynamic>?)
          ?.map((e) => Actions.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SendCommandDataModelToJson(
        SendCommandDataModel instance) =>
    <String, dynamic>{
      'devices_sms': instance.devicesSms,
      'devices_gprs': instance.devicesGprs,
      'sms_templates': instance.smsTemplates,
      'gprs_templates': instance.gprsTemplates,
      'commands': instance.commands,
      'units': instance.units,
      'number_index': instance.numberIndex,
      'actions': instance.actions,
    };

DevicesSms _$DevicesSmsFromJson(Map<String, dynamic> json) => DevicesSms(
      id: (json['id'] as num?)?.toInt(),
      value: json['value'] as String?,
    );

Map<String, dynamic> _$DevicesSmsToJson(DevicesSms instance) =>
    <String, dynamic>{
      'id': instance.id,
      'value': instance.value,
    };

DevicesGprs _$DevicesGprsFromJson(Map<String, dynamic> json) => DevicesGprs(
      id: (json['id'] as num?)?.toInt(),
      value: json['value'] as String?,
    );

Map<String, dynamic> _$DevicesGprsToJson(DevicesGprs instance) =>
    <String, dynamic>{
      'id': instance.id,
      'value': instance.value,
    };

SmsTemplates _$SmsTemplatesFromJson(Map<String, dynamic> json) => SmsTemplates(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] as String?,
      message: json['message'],
    );

Map<String, dynamic> _$SmsTemplatesToJson(SmsTemplates instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'message': instance.message,
    };

GprsTemplates _$GprsTemplatesFromJson(Map<String, dynamic> json) =>
    GprsTemplates(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] as String?,
      message: json['message'],
    );

Map<String, dynamic> _$GprsTemplatesToJson(GprsTemplates instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'message': instance.message,
    };

Commands _$CommandsFromJson(Map<String, dynamic> json) => Commands(
      id: json['id'] as String?,
      value: json['value'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$CommandsToJson(Commands instance) => <String, dynamic>{
      'id': instance.id,
      'value': instance.value,
      'title': instance.title,
    };

Units _$UnitsFromJson(Map<String, dynamic> json) => Units(
      id: json['id'] as String?,
      value: json['value'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$UnitsToJson(Units instance) => <String, dynamic>{
      'id': instance.id,
      'value': instance.value,
      'title': instance.title,
    };

NumberIndex _$NumberIndexFromJson(Map<String, dynamic> json) => NumberIndex(
      id: (json['id'] as num?)?.toInt(),
      value: json['value'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$NumberIndexToJson(NumberIndex instance) =>
    <String, dynamic>{
      'id': instance.id,
      'value': instance.value,
      'title': instance.title,
    };

Actions _$ActionsFromJson(Map<String, dynamic> json) => Actions(
      id: (json['id'] as num?)?.toInt(),
      value: json['value'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$ActionsToJson(Actions instance) => <String, dynamic>{
      'id': instance.id,
      'value': instance.value,
      'title': instance.title,
    };
