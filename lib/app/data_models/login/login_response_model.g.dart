// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginResponseModel _$LoginResponseModelFromJson(Map<String, dynamic> json) =>
    LoginResponseModel(
      status: (json['status'] as num?)?.toInt(),
      userApiHash: json['user_api_hash'] as String?,
      permissions: json['permissions'] == null
          ? null
          : Permissions.fromJson(json['permissions'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LoginResponseModelToJson(LoginResponseModel instance) =>
    <String, dynamic>{
      'status': instance.status,
      'user_api_hash': instance.userApiHash,
      'permissions': instance.permissions,
    };

Permissions _$PermissionsFromJson(Map<String, dynamic> json) => Permissions(
      devices: json['devices'] == null
          ? null
          : Devices.fromJson(json['devices'] as Map<String, dynamic>),
      beacons: json['beacons'] == null
          ? null
          : Devices.fromJson(json['beacons'] as Map<String, dynamic>),
      alerts: json['alerts'] == null
          ? null
          : Devices.fromJson(json['alerts'] as Map<String, dynamic>),
      events: json['events'] == null
          ? null
          : Devices.fromJson(json['events'] as Map<String, dynamic>),
      geofences: json['geofences'] == null
          ? null
          : Devices.fromJson(json['geofences'] as Map<String, dynamic>),
      routes: json['routes'] == null
          ? null
          : Devices.fromJson(json['routes'] as Map<String, dynamic>),
      poi: json['poi'] == null
          ? null
          : Devices.fromJson(json['poi'] as Map<String, dynamic>),
      reports: json['reports'] == null
          ? null
          : Devices.fromJson(json['reports'] as Map<String, dynamic>),
      drivers: json['drivers'] == null
          ? null
          : Devices.fromJson(json['drivers'] as Map<String, dynamic>),
      customEvents: json['custom_events'] == null
          ? null
          : Devices.fromJson(json['custom_events'] as Map<String, dynamic>),
      userGprsTemplates: json['user_gprs_templates'] == null
          ? null
          : Devices.fromJson(
              json['user_gprs_templates'] as Map<String, dynamic>),
      userSmsTemplates: json['user_sms_templates'] == null
          ? null
          : Devices.fromJson(
              json['user_sms_templates'] as Map<String, dynamic>),
      smsGateway: json['sms_gateway'] == null
          ? null
          : Devices.fromJson(json['sms_gateway'] as Map<String, dynamic>),
      sendCommand: json['send_command'] == null
          ? null
          : Devices.fromJson(json['send_command'] as Map<String, dynamic>),
      history: json['history'] == null
          ? null
          : Devices.fromJson(json['history'] as Map<String, dynamic>),
      maintenance: json['maintenance'] == null
          ? null
          : Devices.fromJson(json['maintenance'] as Map<String, dynamic>),
      camera: json['camera'] == null
          ? null
          : Devices.fromJson(json['camera'] as Map<String, dynamic>),
      deviceCamera: json['device_camera'] == null
          ? null
          : Devices.fromJson(json['device_camera'] as Map<String, dynamic>),
      tasks: json['tasks'] == null
          ? null
          : Devices.fromJson(json['tasks'] as Map<String, dynamic>),
      taskSets: json['task_sets'] == null
          ? null
          : Devices.fromJson(json['task_sets'] as Map<String, dynamic>),
      chat: json['chat'] == null
          ? null
          : Devices.fromJson(json['chat'] as Map<String, dynamic>),
      mediaCategories: json['media_categories'] == null
          ? null
          : Devices.fromJson(json['media_categories'] as Map<String, dynamic>),
      forwards: json['forwards'] == null
          ? null
          : Devices.fromJson(json['forwards'] as Map<String, dynamic>),
      deviceImei: json['device.imei'] == null
          ? null
          : Devices.fromJson(json['device.imei'] as Map<String, dynamic>),
      deviceSimNumber: json['device.sim_number'] == null
          ? null
          : Devices.fromJson(json['device.sim_number'] as Map<String, dynamic>),
      deviceForward: json['device.forward'] == null
          ? null
          : Devices.fromJson(json['device.forward'] as Map<String, dynamic>),
      deviceProtocol: json['device.protocol'] == null
          ? null
          : Devices.fromJson(json['device.protocol'] as Map<String, dynamic>),
      deviceExpirationDate: json['device.expiration_date'] == null
          ? null
          : Devices.fromJson(
              json['device.expiration_date'] as Map<String, dynamic>),
      deviceInstallationDate: json['device.installation_date'] == null
          ? null
          : Devices.fromJson(
              json['device.installation_date'] as Map<String, dynamic>),
      deviceSimActivationDate: json['device.sim_activation_date'] == null
          ? null
          : Devices.fromJson(
              json['device.sim_activation_date'] as Map<String, dynamic>),
      deviceSimExpirationDate: json['device.sim_expiration_date'] == null
          ? null
          : Devices.fromJson(
              json['device.sim_expiration_date'] as Map<String, dynamic>),
      deviceMsisdn: json['device.msisdn'] == null
          ? null
          : Devices.fromJson(json['device.msisdn'] as Map<String, dynamic>),
      deviceDeviceModel: json['device.device_model'] == null
          ? null
          : Devices.fromJson(
              json['device.device_model'] as Map<String, dynamic>),
      devicePlateNumber: json['device.plate_number'] == null
          ? null
          : Devices.fromJson(
              json['device.plate_number'] as Map<String, dynamic>),
      deviceRegistrationNumber: json['device.registration_number'] == null
          ? null
          : Devices.fromJson(
              json['device.registration_number'] as Map<String, dynamic>),
      deviceObjectOwner: json['device.object_owner'] == null
          ? null
          : Devices.fromJson(
              json['device.object_owner'] as Map<String, dynamic>),
      deviceVin: json['device.vin'] == null
          ? null
          : Devices.fromJson(json['device.vin'] as Map<String, dynamic>),
      deviceAdditionalNotes: json['device.additional_notes'] == null
          ? null
          : Devices.fromJson(
              json['device.additional_notes'] as Map<String, dynamic>),
      deviceComment: json['device.comment'] == null
          ? null
          : Devices.fromJson(json['device.comment'] as Map<String, dynamic>),
      deviceCustomFields: json['device.custom_fields'] == null
          ? null
          : Devices.fromJson(
              json['device.custom_fields'] as Map<String, dynamic>),
      deviceDeviceTypeId: json['device.device_type_id'] == null
          ? null
          : Devices.fromJson(
              json['device.device_type_id'] as Map<String, dynamic>),
      deviceAuthentication: json['device.authentication'] == null
          ? null
          : Devices.fromJson(
              json['device.authentication'] as Map<String, dynamic>),
      deviceModelId: json['device.model_id'] == null
          ? null
          : Devices.fromJson(json['device.model_id'] as Map<String, dynamic>),
      deviceMaxSpeed: json['device.max_speed'] == null
          ? null
          : Devices.fromJson(json['device.max_speed'] as Map<String, dynamic>),
      deviceLbs: json['device.lbs'] == null
          ? null
          : Devices.fromJson(json['device.lbs'] as Map<String, dynamic>),
      deviceTags: json['device.tags'] == null
          ? null
          : Devices.fromJson(json['device.tags'] as Map<String, dynamic>),
      sharing: json['sharing'] == null
          ? null
          : Devices.fromJson(json['sharing'] as Map<String, dynamic>),
      checklistTemplate: json['checklist_template'] == null
          ? null
          : Devices.fromJson(
              json['checklist_template'] as Map<String, dynamic>),
      checklist: json['checklist'] == null
          ? null
          : Devices.fromJson(json['checklist'] as Map<String, dynamic>),
      checklistActivity: json['checklist_activity'] == null
          ? null
          : Devices.fromJson(
              json['checklist_activity'] as Map<String, dynamic>),
      checklistQrCode: json['checklist_qr_code'] == null
          ? null
          : Devices.fromJson(json['checklist_qr_code'] as Map<String, dynamic>),
      checklistQrPreStartOnly: json['checklist_qr_pre_start_only'] == null
          ? null
          : Devices.fromJson(
              json['checklist_qr_pre_start_only'] as Map<String, dynamic>),
      checklistOptionalImage: json['checklist_optional_image'] == null
          ? null
          : Devices.fromJson(
              json['checklist_optional_image'] as Map<String, dynamic>),
      flightsInfo: json['flights_info'] == null
          ? null
          : Devices.fromJson(json['flights_info'] as Map<String, dynamic>),
      deviceConfiguration: json['device_configuration'] == null
          ? null
          : Devices.fromJson(
              json['device_configuration'] as Map<String, dynamic>),
      deviceRouteTypes: json['device_route_types'] == null
          ? null
          : Devices.fromJson(
              json['device_route_types'] as Map<String, dynamic>),
      deviceExpenses: json['device_expenses'] == null
          ? null
          : Devices.fromJson(json['device_expenses'] as Map<String, dynamic>),
      callActions: json['call_actions'] == null
          ? null
          : Devices.fromJson(json['call_actions'] as Map<String, dynamic>),
      tags: json['tags'] == null
          ? null
          : Devices.fromJson(json['tags'] as Map<String, dynamic>),
      widgetTemplateWebhook: json['widget_template_webhook'] == null
          ? null
          : Devices.fromJson(
              json['widget_template_webhook'] as Map<String, dynamic>),
      customDeviceAdd: json['custom_device_add'] == null
          ? null
          : Devices.fromJson(json['custom_device_add'] as Map<String, dynamic>),
      externalUrl: json['external_url'] == null
          ? null
          : Devices.fromJson(json['external_url'] as Map<String, dynamic>),
      users: json['users'] == null
          ? null
          : Devices.fromJson(json['users'] as Map<String, dynamic>),
      userLoginToken: json['user.login_token'] == null
          ? null
          : Devices.fromJson(json['user.login_token'] as Map<String, dynamic>),
      userClientId: json['user.client_id'] == null
          ? null
          : Devices.fromJson(json['user.client_id'] as Map<String, dynamic>),
      userLoginPeriods: json['user.login_periods'] == null
          ? null
          : Devices.fromJson(
              json['user.login_periods'] as Map<String, dynamic>),
      userOnlyOneSession: json['user.only_one_session'] == null
          ? null
          : Devices.fromJson(
              json['user.only_one_session'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PermissionsToJson(Permissions instance) =>
    <String, dynamic>{
      'devices': instance.devices,
      'beacons': instance.beacons,
      'alerts': instance.alerts,
      'events': instance.events,
      'geofences': instance.geofences,
      'routes': instance.routes,
      'poi': instance.poi,
      'reports': instance.reports,
      'drivers': instance.drivers,
      'custom_events': instance.customEvents,
      'user_gprs_templates': instance.userGprsTemplates,
      'user_sms_templates': instance.userSmsTemplates,
      'sms_gateway': instance.smsGateway,
      'send_command': instance.sendCommand,
      'history': instance.history,
      'maintenance': instance.maintenance,
      'camera': instance.camera,
      'device_camera': instance.deviceCamera,
      'tasks': instance.tasks,
      'task_sets': instance.taskSets,
      'chat': instance.chat,
      'media_categories': instance.mediaCategories,
      'forwards': instance.forwards,
      'device.imei': instance.deviceImei,
      'device.sim_number': instance.deviceSimNumber,
      'device.forward': instance.deviceForward,
      'device.protocol': instance.deviceProtocol,
      'device.expiration_date': instance.deviceExpirationDate,
      'device.installation_date': instance.deviceInstallationDate,
      'device.sim_activation_date': instance.deviceSimActivationDate,
      'device.sim_expiration_date': instance.deviceSimExpirationDate,
      'device.msisdn': instance.deviceMsisdn,
      'device.device_model': instance.deviceDeviceModel,
      'device.plate_number': instance.devicePlateNumber,
      'device.registration_number': instance.deviceRegistrationNumber,
      'device.object_owner': instance.deviceObjectOwner,
      'device.vin': instance.deviceVin,
      'device.additional_notes': instance.deviceAdditionalNotes,
      'device.comment': instance.deviceComment,
      'device.custom_fields': instance.deviceCustomFields,
      'device.device_type_id': instance.deviceDeviceTypeId,
      'device.authentication': instance.deviceAuthentication,
      'device.model_id': instance.deviceModelId,
      'device.max_speed': instance.deviceMaxSpeed,
      'device.lbs': instance.deviceLbs,
      'device.tags': instance.deviceTags,
      'sharing': instance.sharing,
      'checklist_template': instance.checklistTemplate,
      'checklist': instance.checklist,
      'checklist_activity': instance.checklistActivity,
      'checklist_qr_code': instance.checklistQrCode,
      'checklist_qr_pre_start_only': instance.checklistQrPreStartOnly,
      'checklist_optional_image': instance.checklistOptionalImage,
      'flights_info': instance.flightsInfo,
      'device_configuration': instance.deviceConfiguration,
      'device_route_types': instance.deviceRouteTypes,
      'device_expenses': instance.deviceExpenses,
      'call_actions': instance.callActions,
      'tags': instance.tags,
      'widget_template_webhook': instance.widgetTemplateWebhook,
      'custom_device_add': instance.customDeviceAdd,
      'external_url': instance.externalUrl,
      'users': instance.users,
      'user.login_token': instance.userLoginToken,
      'user.client_id': instance.userClientId,
      'user.login_periods': instance.userLoginPeriods,
      'user.only_one_session': instance.userOnlyOneSession,
    };

Devices _$DevicesFromJson(Map<String, dynamic> json) => Devices(
      view: json['view'] as bool?,
      edit: json['edit'] as bool?,
      remove: json['remove'] as bool?,
    );

Map<String, dynamic> _$DevicesToJson(Devices instance) => <String, dynamic>{
      'view': instance.view,
      'edit': instance.edit,
      'remove': instance.remove,
    };
