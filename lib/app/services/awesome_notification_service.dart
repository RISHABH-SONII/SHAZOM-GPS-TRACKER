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
  static const int _singleNotificationId = 1;
  static AwesomeNotificationService? _instance;
  static AwesomeNotificationService get instance => _instance ??= AwesomeNotificationService._();
  AwesomeNotificationService._();

  // Track recent notifications to prevent spam
  static final Map<String, DateTime> _recentNotifications = {};
  static const Duration _duplicateThreshold = Duration(minutes: 1);

  /// Initialize awesome notifications
  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      'resource://drawable/ic_stat_name', // App icon
      [
        NotificationChannel(
          channelKey: 'shazcom_gps_channel',
          channelName: 'SHAZCOM GPS Notifications',
          channelDescription: 'Important notifications from SHAZCOM GPS',
          defaultColor: const Color(0xFF191F46),
          ledColor: const Color(0xFF191F46),
          // ledColor: const Color(0xFF0A3B8C),
          importance: NotificationImportance.High,
          channelShowBadge: true,
          onlyAlertOnce: false,
          playSound: true,
          criticalAlerts: false,
        ),
      ],
      debug: true,
    );

    final allowed = await AwesomeNotifications().isNotificationAllowed();
    debugPrint('AwesomeNotificationService: isNotificationAllowed = $allowed');
    // Request notification permissions
    // await _requestPermissions();
    //
    // Set up notification listeners (NO NAVIGATION)
    _setupListeners();

    debugPrint('AwesomeNotificationService: Initialized successfully');
  }

  /// Request notification permissions
  // static Future<void> _requestPermissions() async {
  //   await AwesomeNotifications().requestPermissionToSendNotifications();
  // }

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

  /// Check if this notification is a duplicate within the threshold time
  static bool _isDuplicateNotification(String title, String body) {
    final content = '$title|$body';
    final now = DateTime.now();

    // Clean up old entries
    _recentNotifications.removeWhere(
        (key, timestamp) => now.difference(timestamp) > _duplicateThreshold);

    // Check if we've seen this notification recently
    if (_recentNotifications.containsKey(content)) {
      final lastSeen = _recentNotifications[content]!;
      if (now.difference(lastSeen) < _duplicateThreshold) {
        debugPrint(
            'AwesomeNotificationService: Duplicate notification detected - $title');
        return true;
      }
    }

    // Record this notification
    _recentNotifications[content] = now;
    return false;
  }

  /// Generate a consistent notification ID based on content to prevent duplicates
  static int _generateNotificationId(String title, String body) {
    // Create a simple hash from title and body to ensure same content gets same ID
    final content = '$title|$body';
    int hash = 0;

    // Simple hash function
    for (int i = 0; i < content.length; i++) {
      hash = ((hash << 5) - hash + content.codeUnitAt(i)) & 0x7FFFFFFF;
    }

    // Ensure ID is within valid range (1-2147483647 for Android)
    return (hash % 2147483647) + 1;
  }

  /// Show notification from FCM data - ONLY TITLE AND BODY
  static Future<void> showNotificationFromFCM({
    required String title,
    required String body,
    Map<String, String>? data, // We accept data but don't use it for navigation
  }) async {
    debugPrint('AwesomeNotificationService: Showing notification - $title');

    // Check for duplicates first
    if (_isDuplicateNotification(title, body)) {
      debugPrint(
          'AwesomeNotificationService: Override on previous notification - $title');
      // debugPrint(
      //     'AwesomeNotificationService: Skipping duplicate notification - $title');
      return;
    }

    try {
      // Generate consistent ID based on content to prevent duplicates
      // final notificationId = _generateNotificationId(title, body);

      // Cancel any existing notification with the same ID first
      await AwesomeNotifications().cancel(_singleNotificationId);

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _singleNotificationId,
          channelKey: 'shazcom_gps_channel',
          title: title,
          body: body,
          icon: 'resource://drawable/ic_stat_name',
          notificationLayout: NotificationLayout.Default,
          wakeUpScreen: true,
          category: NotificationCategory.Message,
          groupKey: 'shazcom_gps_group', // Group similar notifications
        ),
      );

      debugPrint(
          'AwesomeNotificationService: Notification created successfully with ID: $_singleNotificationId - DISPLAY ONLY');
    } catch (e) {
      debugPrint('AwesomeNotificationService: Error creating notification: $e');
    }
  }

  /// Clear all notifications
  static Future<void> clearAllNotifications() async {
    await AwesomeNotifications().cancelAll();
    _recentNotifications.clear(); // Also clear the duplicate tracking cache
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
