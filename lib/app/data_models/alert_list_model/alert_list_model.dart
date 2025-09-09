// import 'package:json_annotation/json_annotation.dart';
// part 'alert_list_model.g.dart';
//
// @JsonSerializable()
// class AlertResponse {
//   final int status;
//   final AlertItems items;
//
//   AlertResponse({
//     required this.status,
//     required this.items,
//   });
//
//   factory AlertResponse.fromJson(Map<String, dynamic> json) =>
//       _$AlertResponseFromJson(json);
//
//   Map<String, dynamic> toJson() => _$AlertResponseToJson(this);
// }
//
// @JsonSerializable()
// class AlertItems {
//   final List<Alert> alerts;
//
//   AlertItems({
//     required this.alerts,
//   });
//
//   factory AlertItems.fromJson(Map<String, dynamic> json) =>
//       _$AlertItemsFromJson(json);
//
//   Map<String, dynamic> toJson() => _$AlertItemsToJson(this);
// }
//
// @JsonSerializable()
// class Alert {
//   final int id;
//
//   @JsonKey(name: 'user_id')
//   final int userId;
//   final int active;
//   final String name;
//   final String type;
//
//   @JsonKey(name: 'for_all_user_devices')
//   final int forAllUserDevices;
//
//   final dynamic schedules;
//   final dynamic notifications;
//
//   @JsonKey(name: 'created_at')
//   final String createdAt;
//
//   @JsonKey(name: 'updated_at')
//   final String updatedAt;
//
//   final int zone;
//   final int schedule;
//   final dynamic command;
//
//   @JsonKey(name: 'ignition_duration')
//   final int ignitionDuration;
//
//   final List<int> devices;
//   final List<dynamic> drivers;
//   final List<dynamic> geofences;
//
//   @JsonKey(name: 'events_custom')
//   final List<dynamic> eventsCustom;
//
//   Alert({
//     required this.id,
//     required this.userId,
//     required this.active,
//     required this.name,
//     required this.type,
//     required this.forAllUserDevices,
//     required this.schedules,
//     required this.notifications,
//     required this.createdAt,
//     required this.updatedAt,
//     required this.zone,
//     required this.schedule,
//     required this.command,
//     required this.ignitionDuration,
//     required this.devices,
//     required this.drivers,
//     required this.geofences,
//     required this.eventsCustom,
//   });
//
//   factory Alert.fromJson(Map<String, dynamic> json) =>
//       _$AlertFromJson(json);
//
//   Map<String, dynamic> toJson() => _$AlertToJson(this);
// }
//
// // If you want more specific models for schedules and notifications, you can add these:
// @JsonSerializable()
// class AlertSchedule {
//   final Map<String, List<List<String>>> days;
//
//   AlertSchedule({
//     required this.days,
//   });
//
//   factory AlertSchedule.fromJson(Map<String, dynamic> json) =>
//       _$AlertScheduleFromJson(json);
//
//   Map<String, dynamic> toJson() => _$AlertScheduleToJson(this);
// }
//
// @JsonSerializable()
// class AlertNotifications {
//   final NotificationSetting color;
//   final NotificationSetting silent;
//   final NotificationSetting sound;
//   final NotificationSetting popup;
//   final PushNotification push;
//   final EmailNotification email;
//   final WebhookNotification webhook;
//
//   AlertNotifications({
//     required this.color,
//     required this.silent,
//     required this.sound,
//     required this.popup,
//     required this.push,
//     required this.email,
//     required this.webhook,
//   });
//
//   factory AlertNotifications.fromJson(Map<String, dynamic> json) =>
//       _$AlertNotificationsFromJson(json);
//
//   Map<String, dynamic> toJson() => _$AlertNotificationsToJson(this);
// }
//
// @JsonSerializable()
// class NotificationSetting {
//   final int active;
//   final dynamic input;
//
//   NotificationSetting({
//     required this.active,
//     required this.input,
//   });
//
//   factory NotificationSetting.fromJson(Map<String, dynamic> json) =>
//       _$NotificationSettingFromJson(json);
//
//   Map<String, dynamic> toJson() => _$NotificationSettingToJson(this);
// }
//
// @JsonSerializable()
// class PushNotification {
//   final int active;
//
//   PushNotification({
//     required this.active,
//   });
//
//   factory PushNotification.fromJson(Map<String, dynamic> json) =>
//       _$PushNotificationFromJson(json);
//
//   Map<String, dynamic> toJson() => _$PushNotificationToJson(this);
// }
//
// @JsonSerializable()
// class EmailNotification {
//   final int active;
//   final String input;
//
//   EmailNotification({
//     required this.active,
//     required this.input,
//   });
//
//   factory EmailNotification.fromJson(Map<String, dynamic> json) =>
//       _$EmailNotificationFromJson(json);
//
//   Map<String, dynamic> toJson() => _$EmailNotificationToJson(this);
// }
//
// @JsonSerializable()
// class WebhookNotification {
//   final int active;
//   final String input;
//
//   WebhookNotification({
//     required this.active,
//     required this.input,
//   });
//
//   factory WebhookNotification.fromJson(Map<String, dynamic> json) =>
//       _$WebhookNotificationFromJson(json);
//
//   Map<String, dynamic> toJson() => _$WebhookNotificationToJson(this);
// }
//
// @JsonSerializable()
// class AlertCommand {
//   final int active;
//   final String type;
//
//   AlertCommand({
//     required this.active,
//     required this.type,
//   });
//
//   factory AlertCommand.fromJson(Map<String, dynamic> json) =>
//       _$AlertCommandFromJson(json);
//
//   Map<String, dynamic> toJson() => _$AlertCommandToJson(this);
// }




import 'package:json_annotation/json_annotation.dart';
part 'alert_list_model.g.dart';

@JsonSerializable()
class AlertResponse {
  final int status;
  final AlertItems items;

  AlertResponse({
    required this.status,
    required this.items,
  });

  factory AlertResponse.fromJson(Map<String, dynamic> json) =>
      _$AlertResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AlertResponseToJson(this);
}

@JsonSerializable()
class AlertItems {
  final List<Alert> alerts;

  AlertItems({
    required this.alerts,
  });

  factory AlertItems.fromJson(Map<String, dynamic> json) =>
      _$AlertItemsFromJson(json);

  Map<String, dynamic> toJson() => _$AlertItemsToJson(this);
}

@JsonSerializable()
class Alert {
  final int id;

  @JsonKey(name: 'user_id')
  final int userId;
  final int active;
  final String name;
  final String type;

  @JsonKey(name: 'for_all_user_devices')
  final int forAllUserDevices;

  final AlertSchedule? schedules; // Use specific type, nullable
  final AlertNotifications? notifications; // Use specific type, nullable
  final Map<String, List<List<String>>>? days; // Make nullable
  @JsonKey(name: 'created_at')
  final String createdAt;

  @JsonKey(name: 'updated_at')
  final String updatedAt;

  final int zone;
  final int schedule;
  final AlertCommand? command; // Use specific type, nullable

  @JsonKey(name: 'ignition_duration')
  final int? ignitionDuration; // Nullable to handle stop_duration alerts

  @JsonKey(name: 'stop_duration')
  final int? stopDuration; // Added to handle stop_duration alerts

  final List<int> devices;
  final List<dynamic> drivers;
  final List<dynamic> geofences;

  @JsonKey(name: 'events_custom')
  final List<dynamic> eventsCustom;

  Alert({
    required this.id,
    required this.userId,
    required this.active,
    required this.name,
    required this.type,
    required this.forAllUserDevices,
    this.schedules,
    this.notifications,
    required this.createdAt,
    required this.updatedAt,
    required this.zone,
    required this.schedule,
    this.command,
    this.ignitionDuration,
    this.stopDuration,
    this.days,
    required this.devices,
    required this.drivers,
    required this.geofences,
    required this.eventsCustom,
  });

  factory Alert.fromJson(Map<String, dynamic> json) => _$AlertFromJson(json);

  Map<String, dynamic> toJson() => _$AlertToJson(this);
}

@JsonSerializable()
class AlertSchedule {
  final Map<String, List<List<String>>> days;

  AlertSchedule({
    required this.days,
  });

  factory AlertSchedule.fromJson(Map<String, dynamic> json) =>
      _$AlertScheduleFromJson(json);

  Map<String, dynamic> toJson() => _$AlertScheduleToJson(this);
}

@JsonSerializable()
class AlertNotifications {
  final NotificationSetting? color; // Nullable
  final NotificationSetting? silent; // Nullable
  final NotificationSetting? sound; // Nullable
  final NotificationSetting? popup; // Nullable
  final PushNotification? push; // Nullable
  final EmailNotification? email; // Nullable
  final WebhookNotification? webhook; // Nullable

  AlertNotifications({
    this.color,
    this.silent,
    this.sound,
    this.popup,
    this.push,
    this.email,
    this.webhook,
  });

  factory AlertNotifications.fromJson(Map<String, dynamic> json) =>
      _$AlertNotificationsFromJson(json);

  Map<String, dynamic> toJson() => _$AlertNotificationsToJson(this);
}

@JsonSerializable()
class NotificationSetting {
  final int active;
  final dynamic input; // Keep as dynamic if input can be String or int

  NotificationSetting({
    required this.active,
    required this.input,
  });

  factory NotificationSetting.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSettingToJson(this);
}

@JsonSerializable()
class PushNotification {
  final int active;

  PushNotification({
    required this.active,
  });

  factory PushNotification.fromJson(Map<String, dynamic> json) =>
      _$PushNotificationFromJson(json);

  Map<String, dynamic> toJson() => _$PushNotificationToJson(this);
}

@JsonSerializable()
class EmailNotification {
  final int active;
  final String input;

  EmailNotification({
    required this.active,
    required this.input,
  });

  factory EmailNotification.fromJson(Map<String, dynamic> json) =>
      _$EmailNotificationFromJson(json);

  Map<String, dynamic> toJson() => _$EmailNotificationToJson(this);
}

@JsonSerializable()
class WebhookNotification {
  final int active;
  final String input;

  WebhookNotification({
    required this.active,
    required this.input,
  });

  factory WebhookNotification.fromJson(Map<String, dynamic> json) =>
      _$WebhookNotificationFromJson(json);

  Map<String, dynamic> toJson() => _$WebhookNotificationToJson(this);
}

@JsonSerializable()
class AlertCommand {
  final int active;
  final String? type; // Nullable to handle empty or null type

  AlertCommand({
    required this.active,
    this.type,
  });

  factory AlertCommand.fromJson(Map<String, dynamic> json) =>
      _$AlertCommandFromJson(json);

  Map<String, dynamic> toJson() => _$AlertCommandToJson(this);
}