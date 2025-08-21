import 'package:json_annotation/json_annotation.dart';

part 'login_response_model.g.dart';

@JsonSerializable()
class LoginResponseModel {
  int? status;

  @JsonKey(name: 'user_api_hash')
  String? userApiHash;

  Permissions? permissions;

  LoginResponseModel({
    this.status,
    this.userApiHash,
    this.permissions,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseModelToJson(this);
}

@JsonSerializable()
class Permissions {
  Devices? devices;
  Devices? beacons;
  Devices? alerts;
  Devices? events;
  Devices? geofences;
  Devices? routes;
  Devices? poi;
  Devices? reports;
  Devices? drivers;

  @JsonKey(name: 'custom_events')
  Devices? customEvents;

  @JsonKey(name: 'user_gprs_templates')
  Devices? userGprsTemplates;

  @JsonKey(name: 'user_sms_templates')
  Devices? userSmsTemplates;

  @JsonKey(name: 'sms_gateway')
  Devices? smsGateway;

  @JsonKey(name: 'send_command')
  Devices? sendCommand;

  Devices? history;
  Devices? maintenance;
  Devices? camera;

  @JsonKey(name: 'device_camera')
  Devices? deviceCamera;

  Devices? tasks;

  @JsonKey(name: 'task_sets')
  Devices? taskSets;

  Devices? chat;

  @JsonKey(name: 'media_categories')
  Devices? mediaCategories;

  Devices? forwards;

  @JsonKey(name: 'device.imei')
  Devices? deviceImei;

  @JsonKey(name: 'device.sim_number')
  Devices? deviceSimNumber;

  @JsonKey(name: 'device.forward')
  Devices? deviceForward;

  @JsonKey(name: 'device.protocol')
  Devices? deviceProtocol;

  @JsonKey(name: 'device.expiration_date')
  Devices? deviceExpirationDate;

  @JsonKey(name: 'device.installation_date')
  Devices? deviceInstallationDate;

  @JsonKey(name: 'device.sim_activation_date')
  Devices? deviceSimActivationDate;

  @JsonKey(name: 'device.sim_expiration_date')
  Devices? deviceSimExpirationDate;

  @JsonKey(name: 'device.msisdn')
  Devices? deviceMsisdn;

  @JsonKey(name: 'device.device_model')
  Devices? deviceDeviceModel;

  @JsonKey(name: 'device.plate_number')
  Devices? devicePlateNumber;

  @JsonKey(name: 'device.registration_number')
  Devices? deviceRegistrationNumber;

  @JsonKey(name: 'device.object_owner')
  Devices? deviceObjectOwner;

  @JsonKey(name: 'device.vin')
  Devices? deviceVin;

  @JsonKey(name: 'device.additional_notes')
  Devices? deviceAdditionalNotes;

  @JsonKey(name: 'device.comment')
  Devices? deviceComment;

  @JsonKey(name: 'device.custom_fields')
  Devices? deviceCustomFields;

  @JsonKey(name: 'device.device_type_id')
  Devices? deviceDeviceTypeId;

  @JsonKey(name: 'device.authentication')
  Devices? deviceAuthentication;

  @JsonKey(name: 'device.model_id')
  Devices? deviceModelId;

  @JsonKey(name: 'device.max_speed')
  Devices? deviceMaxSpeed;

  @JsonKey(name: 'device.lbs')
  Devices? deviceLbs;

  @JsonKey(name: 'device.tags')
  Devices? deviceTags;

  Devices? sharing;

  @JsonKey(name: 'checklist_template')
  Devices? checklistTemplate;

  Devices? checklist;

  @JsonKey(name: 'checklist_activity')
  Devices? checklistActivity;

  @JsonKey(name: 'checklist_qr_code')
  Devices? checklistQrCode;

  @JsonKey(name: 'checklist_qr_pre_start_only')
  Devices? checklistQrPreStartOnly;

  @JsonKey(name: 'checklist_optional_image')
  Devices? checklistOptionalImage;

  @JsonKey(name: 'flights_info')
  Devices? flightsInfo;

  @JsonKey(name: 'device_configuration')
  Devices? deviceConfiguration;

  @JsonKey(name: 'device_route_types')
  Devices? deviceRouteTypes;

  @JsonKey(name: 'device_expenses')
  Devices? deviceExpenses;

  @JsonKey(name: 'call_actions')
  Devices? callActions;

  Devices? tags;

  @JsonKey(name: 'widget_template_webhook')
  Devices? widgetTemplateWebhook;

  @JsonKey(name: 'custom_device_add')
  Devices? customDeviceAdd;

  @JsonKey(name: 'external_url')
  Devices? externalUrl;

  Devices? users;

  @JsonKey(name: 'user.login_token')
  Devices? userLoginToken;

  @JsonKey(name: 'user.client_id')
  Devices? userClientId;

  @JsonKey(name: 'user.login_periods')
  Devices? userLoginPeriods;

  @JsonKey(name: 'user.only_one_session')
  Devices? userOnlyOneSession;

  Permissions({
    this.devices,
    this.beacons,
    this.alerts,
    this.events,
    this.geofences,
    this.routes,
    this.poi,
    this.reports,
    this.drivers,
    this.customEvents,
    this.userGprsTemplates,
    this.userSmsTemplates,
    this.smsGateway,
    this.sendCommand,
    this.history,
    this.maintenance,
    this.camera,
    this.deviceCamera,
    this.tasks,
    this.taskSets,
    this.chat,
    this.mediaCategories,
    this.forwards,
    this.deviceImei,
    this.deviceSimNumber,
    this.deviceForward,
    this.deviceProtocol,
    this.deviceExpirationDate,
    this.deviceInstallationDate,
    this.deviceSimActivationDate,
    this.deviceSimExpirationDate,
    this.deviceMsisdn,
    this.deviceDeviceModel,
    this.devicePlateNumber,
    this.deviceRegistrationNumber,
    this.deviceObjectOwner,
    this.deviceVin,
    this.deviceAdditionalNotes,
    this.deviceComment,
    this.deviceCustomFields,
    this.deviceDeviceTypeId,
    this.deviceAuthentication,
    this.deviceModelId,
    this.deviceMaxSpeed,
    this.deviceLbs,
    this.deviceTags,
    this.sharing,
    this.checklistTemplate,
    this.checklist,
    this.checklistActivity,
    this.checklistQrCode,
    this.checklistQrPreStartOnly,
    this.checklistOptionalImage,
    this.flightsInfo,
    this.deviceConfiguration,
    this.deviceRouteTypes,
    this.deviceExpenses,
    this.callActions,
    this.tags,
    this.widgetTemplateWebhook,
    this.customDeviceAdd,
    this.externalUrl,
    this.users,
    this.userLoginToken,
    this.userClientId,
    this.userLoginPeriods,
    this.userOnlyOneSession,
  });

  factory Permissions.fromJson(Map<String, dynamic> json) =>
      _$PermissionsFromJson(json);

  Map<String, dynamic> toJson() => _$PermissionsToJson(this);
}

@JsonSerializable()
class Devices {
  bool? view;
  bool? edit;
  bool? remove;

  Devices({this.view, this.edit, this.remove});

  factory Devices.fromJson(Map<String, dynamic> json) =>
      _$DevicesFromJson(json);

  Map<String, dynamic> toJson() => _$DevicesToJson(this);
}
