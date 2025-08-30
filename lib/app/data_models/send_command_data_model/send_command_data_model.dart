import 'package:json_annotation/json_annotation.dart';

part 'send_command_data_model.g.dart';

@JsonSerializable()
class SendCommandDataModel {
  @JsonKey(name: 'devices_sms')
  List<DevicesSms>? devicesSms;

  @JsonKey(name: 'devices_gprs')
  List<DevicesGprs>? devicesGprs;

  @JsonKey(name: 'sms_templates')
  List<SmsTemplates>? smsTemplates;

  @JsonKey(name: 'gprs_templates')
  List<GprsTemplates>? gprsTemplates;

  @JsonKey(name: 'commands')
  List<Commands>? commands;

  @JsonKey(name: 'units')
  List<Units>? units;

  @JsonKey(name: 'number_index')
  List<NumberIndex>? numberIndex;

  @JsonKey(name: 'actions')
  List<Actions>? actions;

  SendCommandDataModel({
    this.devicesSms,
    this.devicesGprs,
    this.smsTemplates,
    this.gprsTemplates,
    this.commands,
    this.units,
    this.numberIndex,
    this.actions,
  });

  factory SendCommandDataModel.fromJson(Map<String, dynamic> json) => _$SendCommandDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$SendCommandDataModelToJson(this);
}

@JsonSerializable()
class DevicesSms {
  @JsonKey(name: 'id')
  int? id;

  @JsonKey(name: 'value')
  String? value;

  DevicesSms({this.id, this.value});

  factory DevicesSms.fromJson(Map<String, dynamic> json) => _$DevicesSmsFromJson(json);

  Map<String, dynamic> toJson() => _$DevicesSmsToJson(this);
}

@JsonSerializable()
class DevicesGprs {
  @JsonKey(name: 'id')
  int? id;

  @JsonKey(name: 'value')
  String? value;

  DevicesGprs({this.id, this.value});

  factory DevicesGprs.fromJson(Map<String, dynamic> json) => _$DevicesGprsFromJson(json);

  Map<String, dynamic> toJson() => _$DevicesGprsToJson(this);
}

@JsonSerializable()
class SmsTemplates {
  @JsonKey(name: 'id')
  int? id;

  @JsonKey(name: 'title')
  String? title;

  @JsonKey(name: 'message')
  dynamic message;

  SmsTemplates({this.id, this.title, this.message});

  factory SmsTemplates.fromJson(Map<String, dynamic> json) => _$SmsTemplatesFromJson(json);

  Map<String, dynamic> toJson() => _$SmsTemplatesToJson(this);
}

@JsonSerializable()
class GprsTemplates {
  @JsonKey(name: 'id')
  int? id;

  @JsonKey(name: 'title')
  String? title;

  @JsonKey(name: 'message')
  dynamic message;

  GprsTemplates({this.id, this.title, this.message});

  factory GprsTemplates.fromJson(Map<String, dynamic> json) => _$GprsTemplatesFromJson(json);

  Map<String, dynamic> toJson() => _$GprsTemplatesToJson(this);
}

@JsonSerializable()
class Commands {
  @JsonKey(name: 'id')
  String? id;

  @JsonKey(name: 'value')
  String? value;

  @JsonKey(name: 'title')
  String? title;

  Commands({this.id, this.value, this.title});

  factory Commands.fromJson(Map<String, dynamic> json) => _$CommandsFromJson(json);

  Map<String, dynamic> toJson() => _$CommandsToJson(this);
}

@JsonSerializable()
class Units {
  @JsonKey(name: 'id')
  String? id;

  @JsonKey(name: 'value')
  String? value;

  @JsonKey(name: 'title')
  String? title;

  Units({this.id, this.value, this.title});

  factory Units.fromJson(Map<String, dynamic> json) => _$UnitsFromJson(json);

  Map<String, dynamic> toJson() => _$UnitsToJson(this);
}

@JsonSerializable()
class NumberIndex {
  @JsonKey(name: 'id')
  int? id;

  @JsonKey(name: 'value')
  String? value;

  @JsonKey(name: 'title')
  String? title;

  NumberIndex({this.id, this.value, this.title});

  factory NumberIndex.fromJson(Map<String, dynamic> json) => _$NumberIndexFromJson(json);

  Map<String, dynamic> toJson() => _$NumberIndexToJson(this);
}

@JsonSerializable()
class Actions {
  @JsonKey(name: 'id')
  int? id; // Changed to int to match API response

  @JsonKey(name: 'value')
  String? value;

  @JsonKey(name: 'title')
  String? title;

  Actions({this.id, this.value, this.title});

  factory Actions.fromJson(Map<String, dynamic> json) => _$ActionsFromJson(json);

  Map<String, dynamic> toJson() => _$ActionsToJson(this);
}

// import 'package:json_annotation/json_annotation.dart';
//
// part 'send_command_data_model.g.dart';
//
// @JsonSerializable()
// class SendCommandDataModel {
//   @JsonKey(name: 'devices_sms')
//   List<DevicesSms>? devicesSms;
//   List<DevicesGprs>? devicesGprs;
//   List<SmsTemplates>? smsTemplates;
//   List<GprsTemplates>? gprsTemplates;
//   List<Commands>? commands;
//   List<Units>? units;
//   List<NumberIndex>? numberIndex;
//   List<Actions>? actions;
//
//   SendCommandDataModel({this.devicesSms, this.devicesGprs, this.smsTemplates, this.gprsTemplates, this.commands, this.units, this.numberIndex, this.actions});
//
//   // SendCommandDataModel
//
//   factory SendCommandDataModel.fromJson(Map<String, dynamic> json) => _$SendCommandDataModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$SendCommandDataModelToJson(this);
// }
//
// @JsonSerializable()
// class DevicesSms {
//   int? id;
//   String? value;
//
//   DevicesSms({this.id, this.value});
//
//   // DevicesSms
//
//   factory DevicesSms.fromJson(Map<String, dynamic> json) => _$DevicesSmsFromJson(json);
//
//   Map<String, dynamic> toJson() => _$DevicesSmsToJson(this);
// }
//
// @JsonSerializable()
// class DevicesGprs {
//   int? id;
//   String? value;
//
//   DevicesGprs({this.id, this.value});
//
//   // DevicesSms
//
//   factory DevicesGprs.fromJson(Map<String, dynamic> json) => _$DevicesGprsFromJson(json);
//
//   Map<String, dynamic> toJson() => _$DevicesGprsToJson(this);
// }
//
// @JsonSerializable()
// class SmsTemplates {
//   int? id;
//   String? title;
//   dynamic? message;
//
//   SmsTemplates({this.id, this.title, this.message});
//
//   factory SmsTemplates.fromJson(Map<String, dynamic> json) => _$SmsTemplatesFromJson(json);
//
//   Map<String, dynamic> toJson() => _$SmsTemplatesToJson(this);
// }
//
// @JsonSerializable()
// class GprsTemplates {
//   int? id;
//   String? title;
//   dynamic? message;
//
//   GprsTemplates({this.id, this.title, this.message});
//
//   factory GprsTemplates.fromJson(Map<String, dynamic> json) => _$GprsTemplatesFromJson(json);
//
//   Map<String, dynamic> toJson() => _$GprsTemplatesToJson(this);
// }
//
// @JsonSerializable()
// class Commands {
//   String? id;
//   String? value;
//   String? title;
//
//   Commands({this.id, this.value, this.title});
//
//   factory Commands.fromJson(Map<String, dynamic> json) => _$CommandsFromJson(json);
//
//   Map<String, dynamic> toJson() => _$CommandsToJson(this);
// }
//
// @JsonSerializable()
// class Units {
//   String? id;
//   String? value;
//   String? title;
//
//   Units({this.id, this.value, this.title});
//
//   factory Units.fromJson(Map<String, dynamic> json) => _$UnitsFromJson(json);
//
//   Map<String, dynamic> toJson() => _$UnitsToJson(this);
// }
//
// @JsonSerializable()
// class NumberIndex {
//   int? id;
//   String? value;
//   String? title;
//
//   NumberIndex({this.id, this.value, this.title});
//
//   factory NumberIndex.fromJson(Map<String, dynamic> json) => _$NumberIndexFromJson(json);
//
//   Map<String, dynamic> toJson() => _$NumberIndexToJson(this);
// }
//
// @JsonSerializable()
// class Actions {
//   String? id;
//   String? value;
//   String? title;
//
//   Actions({this.id, this.value, this.title});
//
//   factory Actions.fromJson(Map<String, dynamic> json) => _$ActionsFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ActionsToJson(this);
// }
