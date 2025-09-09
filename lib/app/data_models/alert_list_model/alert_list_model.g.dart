// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_list_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlertResponse _$AlertResponseFromJson(Map<String, dynamic> json) =>
    AlertResponse(
      status: (json['status'] as num).toInt(),
      items: AlertItems.fromJson(json['items'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AlertResponseToJson(AlertResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'items': instance.items,
    };

AlertItems _$AlertItemsFromJson(Map<String, dynamic> json) => AlertItems(
      alerts: (json['alerts'] as List<dynamic>)
          .map((e) => Alert.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AlertItemsToJson(AlertItems instance) =>
    <String, dynamic>{
      'alerts': instance.alerts,
    };

Alert _$AlertFromJson(Map<String, dynamic> json) => Alert(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      active: (json['active'] as num).toInt(),
      name: json['name'] as String,
      type: json['type'] as String,
      forAllUserDevices: (json['for_all_user_devices'] as num).toInt(),
      schedules: json['schedules'] == null
          ? null
          : AlertSchedule.fromJson(json['schedules'] as Map<String, dynamic>),
      notifications: json['notifications'] == null
          ? null
          : AlertNotifications.fromJson(
              json['notifications'] as Map<String, dynamic>),
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      zone: (json['zone'] as num).toInt(),
      schedule: (json['schedule'] as num).toInt(),
      command: json['command'] == null
          ? null
          : AlertCommand.fromJson(json['command'] as Map<String, dynamic>),
      ignitionDuration: (json['ignition_duration'] as num?)?.toInt(),
      stopDuration: (json['stop_duration'] as num?)?.toInt(),
      days: (json['days'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
            k,
            (e as List<dynamic>)
                .map((e) =>
                    (e as List<dynamic>).map((e) => e as String).toList())
                .toList()),
      ),
      devices: (json['devices'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      drivers: json['drivers'] as List<dynamic>,
      geofences: json['geofences'] as List<dynamic>,
      eventsCustom: json['events_custom'] as List<dynamic>,
    );

Map<String, dynamic> _$AlertToJson(Alert instance) => <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'active': instance.active,
      'name': instance.name,
      'type': instance.type,
      'for_all_user_devices': instance.forAllUserDevices,
      'schedules': instance.schedules,
      'notifications': instance.notifications,
      'days': instance.days,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'zone': instance.zone,
      'schedule': instance.schedule,
      'command': instance.command,
      'ignition_duration': instance.ignitionDuration,
      'stop_duration': instance.stopDuration,
      'devices': instance.devices,
      'drivers': instance.drivers,
      'geofences': instance.geofences,
      'events_custom': instance.eventsCustom,
    };

AlertSchedule _$AlertScheduleFromJson(Map<String, dynamic> json) =>
    AlertSchedule(
      days: (json['days'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(
            k,
            (e as List<dynamic>)
                .map((e) =>
                    (e as List<dynamic>).map((e) => e as String).toList())
                .toList()),
      ),
    );

Map<String, dynamic> _$AlertScheduleToJson(AlertSchedule instance) =>
    <String, dynamic>{
      'days': instance.days,
    };

AlertNotifications _$AlertNotificationsFromJson(Map<String, dynamic> json) =>
    AlertNotifications(
      color: json['color'] == null
          ? null
          : NotificationSetting.fromJson(json['color'] as Map<String, dynamic>),
      silent: json['silent'] == null
          ? null
          : NotificationSetting.fromJson(
              json['silent'] as Map<String, dynamic>),
      sound: json['sound'] == null
          ? null
          : NotificationSetting.fromJson(json['sound'] as Map<String, dynamic>),
      popup: json['popup'] == null
          ? null
          : NotificationSetting.fromJson(json['popup'] as Map<String, dynamic>),
      push: json['push'] == null
          ? null
          : PushNotification.fromJson(json['push'] as Map<String, dynamic>),
      email: json['email'] == null
          ? null
          : EmailNotification.fromJson(json['email'] as Map<String, dynamic>),
      webhook: json['webhook'] == null
          ? null
          : WebhookNotification.fromJson(
              json['webhook'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AlertNotificationsToJson(AlertNotifications instance) =>
    <String, dynamic>{
      'color': instance.color,
      'silent': instance.silent,
      'sound': instance.sound,
      'popup': instance.popup,
      'push': instance.push,
      'email': instance.email,
      'webhook': instance.webhook,
    };

NotificationSetting _$NotificationSettingFromJson(Map<String, dynamic> json) =>
    NotificationSetting(
      active: (json['active'] as num).toInt(),
      input: json['input'],
    );

Map<String, dynamic> _$NotificationSettingToJson(
        NotificationSetting instance) =>
    <String, dynamic>{
      'active': instance.active,
      'input': instance.input,
    };

PushNotification _$PushNotificationFromJson(Map<String, dynamic> json) =>
    PushNotification(
      active: (json['active'] as num).toInt(),
    );

Map<String, dynamic> _$PushNotificationToJson(PushNotification instance) =>
    <String, dynamic>{
      'active': instance.active,
    };

EmailNotification _$EmailNotificationFromJson(Map<String, dynamic> json) =>
    EmailNotification(
      active: (json['active'] as num).toInt(),
      input: json['input'] as String,
    );

Map<String, dynamic> _$EmailNotificationToJson(EmailNotification instance) =>
    <String, dynamic>{
      'active': instance.active,
      'input': instance.input,
    };

WebhookNotification _$WebhookNotificationFromJson(Map<String, dynamic> json) =>
    WebhookNotification(
      active: (json['active'] as num).toInt(),
      input: json['input'] as String,
    );

Map<String, dynamic> _$WebhookNotificationToJson(
        WebhookNotification instance) =>
    <String, dynamic>{
      'active': instance.active,
      'input': instance.input,
    };

AlertCommand _$AlertCommandFromJson(Map<String, dynamic> json) => AlertCommand(
      active: (json['active'] as num).toInt(),
      type: json['type'] as String?,
    );

Map<String, dynamic> _$AlertCommandToJson(AlertCommand instance) =>
    <String, dynamic>{
      'active': instance.active,
      'type': instance.type,
    };
