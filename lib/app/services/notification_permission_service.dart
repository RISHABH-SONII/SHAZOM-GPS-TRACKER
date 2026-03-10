import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shazomgps/app/services/awesome_notification_service.dart';

import '../networking/api_client.dart';
import '../theme/app_colors.dart';
import '../utils/SharedPrefHelper.dart';
import '../utils/snackBar.dart';

/// Global service to handle notification permission requests and show persistent snackbars
///
/// Features:
/// - Continuously monitors notification permission status (every 3 seconds)
/// - Shows persistent bottom snackbars when permission is not granted
/// - Handles multiple denial attempts (switches to "Go to Settings" after 2 denials)
/// - Automatically hides snackbar when permission is granted
/// - Only active after user login, not on unauthenticated screens
///
/// Usage:
/// ```dart
/// // In dashboard binding (after login)
/// Get.put(NotificationPermissionService(), permanent: true);
///
/// // Start service in dashboard controller
/// final service = NotificationPermissionService.to;
/// await service.startService();
///
/// // Stop service on logout
/// service.stopService();
/// ```
///
/// Snackbar States:
/// 1. First denial: "Please enable notification" with "Enable" button
/// 2. After 2+ denials: "Please enable notification for SHAZCOM GPS..." with "Go to Setting" button
/// 3. Permission granted: No snackbar shown
class NotificationPermissionService extends GetxController {
  static NotificationPermissionService get to =>
      Get.find<NotificationPermissionService>();

  // State variables
  final _isServiceActive = false.obs;
  final _currentPermissionStatus = PermissionStatus.denied.obs;
  final _denialCount = 0.obs;
  final _isSnackbarShowing = false.obs;
  // NOTE: _fcmTokenSubmitted is now backed by SharedPrefs — loaded in startService()
  final _fcmTokenSubmitted = false.obs;

  Timer? _permissionCheckTimer;

  // Firebase and API
  final ApiClient _apiClient = ApiClient();

  // Constants
  static const int _maxDenialBeforeSettings = 2;
  static const Duration _checkInterval = Duration(seconds: 2);
  static const String _firebaseProjectId = 'shazcom-gps';

  @override
  void onInit() {
    super.onInit();
    debugPrint('NotificationPermissionService: Initialized');
  }

  @override
  void onClose() {
    stopService();
    super.onClose();
  }

  /// Safely close all snackbars with error handling
  void _safeCloseAllSnackbars() {
    try {
      // Get.isRegistered<GetMaterialController>() always returns false because
      // GetMaterialController is an internal GetX class, not a DI-registered
      // service. Just call closeAllSnackbars() directly inside try/catch.
      Get.closeAllSnackbars();
    } catch (e) {
      debugPrint('NotificationPermissionService: Error closing snackbars - $e');
    }
  }

  /// Sync _isSnackbarShowing with GetX's actual open-snackbar state.
  /// This prevents the flag getting stuck at true after an auto-dismiss.
  void _syncSnackbarFlag() {
    if (_isSnackbarShowing.value && !Get.isSnackbarOpen) {
      _isSnackbarShowing.value = false;
    }
  }

  /// Start the notification permission service after user login
  /// This will continuously monitor permission status and show snackbars as needed
  Future<void> startService() async {
    if (_isServiceActive.value) {
      debugPrint('NotificationPermissionService: Service already active');
      return;
    }

    debugPrint('NotificationPermissionService: Starting service...');
    _isServiceActive.value = true;

    // Restore FCM submission flag from SharedPrefs so we don't re-submit
    // the token on every cold restart.
    _fcmTokenSubmitted.value = SharedPrefHelper.getFcmTokenSubmitted();
    debugPrint(
        'NotificationPermissionService: FCM token previously submitted = ${_fcmTokenSubmitted.value}');

    // Initial permission check
    await _checkAndUpdatePermissionStatus();

    // Start periodic permission checking
    _startPeriodicPermissionCheck();
  }

  /// Stop the notification permission service
  /// This will hide any showing snackbars and stop monitoring
  void stopService() {
    debugPrint('NotificationPermissionService: Stopping service...');
    _isServiceActive.value = false;
    _permissionCheckTimer?.cancel();
    _permissionCheckTimer = null;

    // Hide snackbar if showing
    if (_isSnackbarShowing.value) {
      _safeCloseAllSnackbars();
      _isSnackbarShowing.value = false;
    }
  }

  /// Check current notification permission status
  Future<PermissionStatus> checkPermission() async {
    PermissionStatus status;

    // if (Platform.isAndroid) {
    //   final allowed = await AwesomeNotificationService.isNotificationAllowed();
    //   status = allowed ? PermissionStatus.granted : PermissionStatus.denied;
    //   // status = await Permission.notification.status;
    // } else if (Platform.isIOS) {
    //   status = await Permission.notification.status;
    // } else {
    //   // For other platforms, assume granted
    //   status = PermissionStatus.granted;
    // }

    if (Platform.isAndroid || Platform.isIOS) {
      final allowed = await AwesomeNotificationService.isNotificationAllowed();
      status = allowed ? PermissionStatus.granted : PermissionStatus.denied;
    } else {
      status = PermissionStatus.granted;
    }

    debugPrint('NotificationPermissionService: Current permission status: $status');
    return status;
  }

  /// Request notification permission from user
  Future<PermissionStatus> requestPermission() async {
    debugPrint('NotificationPermissionService: Requesting notification permission...');

    PermissionStatus status;

    // if (Platform.isAndroid) {
    //   final granted =
    //   await AwesomeNotificationService.requestNotificationPermissions();
    //   status = granted ? PermissionStatus.granted : PermissionStatus.denied;
    //   // status = await Permission.notification.request();
    // } else if (Platform.isIOS) {
    //   status = await Permission.notification.request();
    // } else {
    //   // For other platforms, assume granted
    //   status = PermissionStatus.granted;
    // }

    if (Platform.isAndroid || Platform.isIOS) {
      final granted = await AwesomeNotificationService.requestNotificationPermissions();
      status = granted ? PermissionStatus.granted : PermissionStatus.denied;
    } else {
      status = PermissionStatus.granted;
    }

    // Update denial count based on result
    if (status.isDenied) {
      _denialCount.value++;
      debugPrint(
          'NotificationPermissionService: Permission denied. Count: ${_denialCount.value}');
    } else if (status.isGranted) {
      _denialCount.value = 0; // Reset count on grant
      debugPrint('NotificationPermissionService: Permission granted!');
    }

    return status;
  }

  /// Open app settings page for the user to manually enable notifications
  Future<void> openSettings() async {
    debugPrint('NotificationPermissionService: Opening app settings...');

    try {
      final bool opened = await openAppSettings();
      if (!opened) {
        debugPrint('NotificationPermissionService: Failed to open settings');
        // Show fallback message
        Get.snackbar(
          'Settings',
          'Unable to open settings. Please manually enable notifications for SHAZCOM GPS.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      debugPrint('NotificationPermissionService: Error opening settings: $e');
    }
  }

  /// Start periodic permission status checking
  void _startPeriodicPermissionCheck() {
    _permissionCheckTimer?.cancel();
    _permissionCheckTimer = Timer.periodic(_checkInterval, (timer) async {
      if (!_isServiceActive.value) {
        timer.cancel();
        return;
      }

      await _checkAndUpdatePermissionStatus();
    });
  }

  /// Check permission status and update UI accordingly
  Future<void> _checkAndUpdatePermissionStatus() async {
    if (!_isServiceActive.value) return;

    // Sync the flag with GetX's real state — prevents it getting stuck at true
    // when a snackbar auto-dismisses after its timeout without a callback.
    _syncSnackbarFlag();

    final status = await checkPermission();
    final previousStatus = _currentPermissionStatus.value;
    _currentPermissionStatus.value = status;

    final bool isPermanentlyDenied = Platform.isAndroid
        ? _denialCount.value >= _maxDenialBeforeSettings
        : status.isPermanentlyDenied;

    if (status.isGranted) {
      // Permission granted - hide snackbar if showing
      if (_isSnackbarShowing.value) {
        _safeCloseAllSnackbars();
        _isSnackbarShowing.value = false;
        debugPrint('NotificationPermissionService: Permission granted, hiding snackbar');
      }

      // Submit FCM token if permission was just granted and token not yet submitted
      if (previousStatus != PermissionStatus.granted && !_fcmTokenSubmitted.value) {
        await _submitFcmToken();
      }
    } else {
      // Only show snackbar if user hasn't permanently denied permission
      // and hasn't denied more than 3 times
      if (!status.isPermanentlyDenied && _denialCount.value <= 3) {
        _showPermissionSnackbar();
      } else {
        // User has made their choice clear - stop showing snackbars
        debugPrint(
            'NotificationPermissionService: User has permanently denied permission, stopping service');
        stopService();
      }
    }
  }

  /// Show appropriate snackbar based on permission status and denial count
  void _showPermissionSnackbar() {
    if (_isSnackbarShowing.value) {
      // Snackbar already showing, don't show another
      return;
    }

    final status = _currentPermissionStatus.value;
    final bool isPermanentlyDenied = Platform.isAndroid
        ? _denialCount.value >= _maxDenialBeforeSettings
        : status.isPermanentlyDenied;

    final bool shouldShowSettings =
        isPermanentlyDenied || _denialCount.value >= _maxDenialBeforeSettings;

    // final bool shouldShowSettings = _denialCount.value >= _maxDenialBeforeSettings ||
    //     _currentPermissionStatus.value.isPermanentlyDenied;

    if (shouldShowSettings) {
      _showSettingsSnackbar();
    } else {
      _showRequestSnackbar();
    }
  }

  /// Show snackbar with "Enable" button to request permission
  void _showRequestSnackbar() {
    debugPrint('NotificationPermissionService: Showing request permission snackbar');
    _isSnackbarShowing.value = true;

    Get.snackbar(
      '', // Empty title
      '', // Empty message - we'll use messageText
      titleText: const SizedBox.shrink(), // Hide title completely
      messageText: Row(
        children: [
          const Expanded(
            child: Text(
              'Please enable notification',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _onEnablePressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: ApplicationColors.lightRed,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Enable',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: _onDontAskAgainPressed,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white70,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
            child: const Text(
              'Don\'t ask',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.black87,
      colorText: Colors.white,
      duration: const Duration(seconds: 10), // Auto-dismiss after 10 seconds
      isDismissible: true, // Allow dismissing by swiping
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  /// Show snackbar with "Go to Setting" button for permanently denied permission
  void _showSettingsSnackbar() {
    debugPrint('NotificationPermissionService: Showing settings snackbar');
    _isSnackbarShowing.value = true;

    Get.snackbar(
      '', // Empty title
      '', // Empty message - we'll use messageText
      titleText: const SizedBox.shrink(), // Hide title completely
      messageText: Row(
        children: [
          const Expanded(
            child: Text(
              'Please enable notification for SHAZCOM GPS in your settings to receive updates',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _onGoToSettingsPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: ApplicationColors.lightRed,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Go to Setting',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.black87,
      colorText: Colors.white,
      duration: const Duration(days: 1), // Persistent until manually closed
      isDismissible: false,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      onTap: (_) {}, // Prevent dismissing on tap
    );
  }

  /// Handle "Enable" button press in permission request snackbar
  Future<void> _onEnablePressed() async {
    debugPrint('NotificationPermissionService: Enable button pressed');

    // Close current snackbar
    _safeCloseAllSnackbars();
    _isSnackbarShowing.value = false;

    final statusBefore = await checkPermission();

    if (Platform.isIOS && statusBefore.isDenied && _denialCount.value >= 1) {
      await openSettings();
      return;
    }

    // Request permission
    await requestPermission();

    // Wait a moment then check status again
    await Future.delayed(const Duration(milliseconds: 500));
    await _checkAndUpdatePermissionStatus();
  }

  /// Handle "Go to Setting" button press in settings snackbar
  Future<void> _onGoToSettingsPressed() async {
    debugPrint('NotificationPermissionService: Go to Setting button pressed');

    // Close current snackbar
    _safeCloseAllSnackbars();
    _isSnackbarShowing.value = false;

    // Open app settings
    await openSettings();

    // Continue checking permission status
    // User might return from settings with permission enabled
  }

  /// Handle "Don't ask again" button press
  Future<void> _onDontAskAgainPressed() async {
    debugPrint('NotificationPermissionService: Don\'t ask again pressed');

    // Close current snackbar
    _safeCloseAllSnackbars();
    _isSnackbarShowing.value = false;

    // Stop the service to prevent further permission requests
    stopService();
  }

  /// Submit FCM token to the API when notification permission is granted
  Future<void> _submitFcmToken() async {
    try {
      debugPrint('NotificationPermissionService: Submitting FCM token...');

      // Get FCM token
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null || fcmToken.isEmpty) {
        debugPrint('NotificationPermissionService: FCM token is null or empty');
        return;
      }

      debugPrint(
          'NotificationPermissionService: FCM token obtained: ${fcmToken.substring(0, 20)}...');
      debugPrint('NotificationPermissionService: FCM token obtained: ${fcmToken}');

      // Get user auth token
      final userToken = SharedPrefHelper.getToken();
      if (userToken == null || userToken.isEmpty) {
        debugPrint('NotificationPermissionService: User token not available');
        return;
      }

      // Prepare request body
      final requestBody = {
        'token': fcmToken,
        'project_id': _firebaseProjectId,
      };

      debugPrint('NotificationPermissionService: Calling FCM token API...');

      // Submit to API
      final response = await _apiClient.submitFcmToken('en', userToken, requestBody);

      // Check response
      final httpStatusCode = response.response.statusCode ?? 0;
      final responseData = response.data;

      if (httpStatusCode >= 200 && httpStatusCode < 300) {
        if (responseData is Map<String, dynamic>) {
          final apiStatus = responseData['status'];
          if (apiStatus == 1) {
            // Success — persist so we don't re-submit on next cold start
            _fcmTokenSubmitted.value = true;
            await SharedPrefHelper.setFcmTokenSubmitted(true);
            debugPrint('NotificationPermissionService: FCM token submitted successfully');
            //
            // // Show success message
            // SnackBarHelper.showSuccessSnackbar(
            //     'Notifications enabled successfully!');
          } else {
            // API error
            final errorMessage = responseData['message'] ?? 'Failed to submit FCM token';
            debugPrint('NotificationPermissionService: API error: $errorMessage');
            SnackBarHelper.showErrorSnackbar(
                'Failed to enable notifications: $errorMessage');
          }
        } else {
          // Unexpected response but HTTP OK — treat as success
          _fcmTokenSubmitted.value = true;
          await SharedPrefHelper.setFcmTokenSubmitted(true);
          debugPrint(
              'NotificationPermissionService: FCM token submitted (unexpected response format)');
          SnackBarHelper.showSuccessSnackbar('Notifications enabled successfully!');
        }
      } else {
        // HTTP error
        debugPrint('NotificationPermissionService: HTTP error: $httpStatusCode');
        SnackBarHelper.showErrorSnackbar(
            'Failed to enable notifications (HTTP: $httpStatusCode)');
      }
    } catch (e) {
      debugPrint('NotificationPermissionService: Error submitting FCM token: $e');
      SnackBarHelper.showErrorSnackbar('Failed to enable notifications');
    }
  }

  /// Get current service status for debugging
  bool get isActive => _isServiceActive.value;

  /// Get current permission status for debugging
  PermissionStatus get currentStatus => _currentPermissionStatus.value;

  /// Get denial count for debugging
  int get denialCount => _denialCount.value;

  /// Check if snackbar is currently showing
  bool get isSnackbarShowing => _isSnackbarShowing.value;

  /// Reset FCM token submission flag (for token refresh)
  void resetFcmTokenSubmission() {
    _fcmTokenSubmitted.value = false;
  }

  /// Submit FCM token (public method for external calls)
  Future<void> submitFcmToken() async {
    await _submitFcmToken();
  }
}
