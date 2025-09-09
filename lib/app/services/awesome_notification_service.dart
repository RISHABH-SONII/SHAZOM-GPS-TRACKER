import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

/// Awesome Notifications service for handling FCM notifications
///
/// Features:
/// - Shows notifications with title and body ONLY
/// - NO navigation on tap
/// - NO snackbars or popups
/// - Simple notification display
class AwesomeNotificationService {
  static AwesomeNotificationService? _instance;
  static AwesomeNotificationService get instance =>
      _instance ??= AwesomeNotificationService._();
  AwesomeNotificationService._();

  /// Initialize awesome notifications
  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      'resource://drawable/ic_launcher', // App icon
      [
        NotificationChannel(
          channelKey: 'shazcom_gps_channel',
          channelName: 'SHAZCOM GPS Notifications',
          channelDescription: 'Important notifications from SHAZCOM GPS',
          defaultColor: const Color(0xFFE53E3E),
          ledColor: const Color(0xFFE53E3E),
          importance: NotificationImportance.High,
          channelShowBadge: true,
          onlyAlertOnce: false,
          playSound: true,
          criticalAlerts: false,
        ),
      ],
      debug: true,
    );

    // Request notification permissions
    await _requestPermissions();

    // Set up notification listeners (NO NAVIGATION)
    _setupListeners();

    debugPrint('AwesomeNotificationService: Initialized successfully');
  }

  /// Request notification permissions
  static Future<void> _requestPermissions() async {
    await AwesomeNotifications().requestPermissionToSendNotifications();
  }

  /// Setup notification action listeners - NO NAVIGATION
  static void _setupListeners() {
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceived,
      onNotificationCreatedMethod: _onNotificationCreated,
      onNotificationDisplayedMethod: _onNotificationDisplayed,
      onDismissActionReceivedMethod: _onDismissActionReceived,
    );
  }

  /// Called when notification is created
  @pragma("vm:entry-point")
  static Future<void> _onNotificationCreated(
      ReceivedNotification receivedNotification) async {
    debugPrint(
        'AwesomeNotificationService: Notification created - ${receivedNotification.title}');
  }

  /// Called when notification is displayed
  @pragma("vm:entry-point")
  static Future<void> _onNotificationDisplayed(
      ReceivedNotification receivedNotification) async {
    debugPrint(
        'AwesomeNotificationService: Notification displayed - ${receivedNotification.title}');
  }

  /// Called when notification is dismissed
  @pragma("vm:entry-point")
  static Future<void> _onDismissActionReceived(
      ReceivedAction receivedAction) async {
    debugPrint(
        'AwesomeNotificationService: Notification dismissed - ${receivedAction.title}');
  }

  /// Called when notification is tapped - NO NAVIGATION
  @pragma("vm:entry-point")
  static Future<void> _onActionReceived(ReceivedAction receivedAction) async {
    debugPrint(
        'AwesomeNotificationService: Notification tapped - ${receivedAction.title}');
    debugPrint(
        'AwesomeNotificationService: NO NAVIGATION - Just notification display');

    // DO NOTHING - No navigation, no routing, no actions
    // Just let the user see that notification was tapped in logs
  }

  /// Show notification from FCM data - ONLY TITLE AND BODY
  static Future<void> showNotificationFromFCM({
    required String title,
    required String body,
    Map<String, String>? data, // We accept data but don't use it for navigation
  }) async {
    debugPrint('AwesomeNotificationService: Showing notification - $title');

    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
          channelKey: 'shazcom_gps_channel',
          title: title,
          body: body,
          bigPicture: null, // No big picture
          largeIcon: null, // No large icon
          notificationLayout: NotificationLayout.Default,
          payload: null, // NO PAYLOAD - No navigation data
          criticalAlert: false,
          wakeUpScreen: true,
          category: NotificationCategory.Message,
        ),
      );

      debugPrint(
          'AwesomeNotificationService: Notification created successfully - DISPLAY ONLY');
    } catch (e) {
      debugPrint('AwesomeNotificationService: Error creating notification: $e');
    }
  }

  /// Clear all notifications
  static Future<void> clearAllNotifications() async {
    await AwesomeNotifications().cancelAll();
    debugPrint('AwesomeNotificationService: All notifications cleared');
  }

  /// Check if notifications are allowed
  static Future<bool> isNotificationAllowed() async {
    return await AwesomeNotifications().isNotificationAllowed();
  }

  /// Request notification permissions
  static Future<bool> requestNotificationPermissions() async {
    return await AwesomeNotifications().requestPermissionToSendNotifications();
  }

  /// Show a simple test notification
  static Future<void> showTestNotification() async {
    await showNotificationFromFCM(
      title: 'Test Notification',
      body: 'This is a test notification - NO NAVIGATION',
      data: {}, // Empty data - no navigation
    );
  }
}
