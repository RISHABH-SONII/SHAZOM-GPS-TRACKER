import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SnackBarHelper {
  static void _show({
    required String title,
    required String message,
    required Color backgroundColor,
    SnackPosition position = SnackPosition.TOP,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    // Never call closeAllSnackbars — it throws LateInitializationError on
    // _controller when no snackbar has ever been shown (GetX internal bug).
    // Just schedule a new one; GetX queues them automatically.
    Future.delayed(const Duration(milliseconds: 50), () {
      try {
        Get.snackbar(
          title,
          message,
          snackPosition: position,
          backgroundColor: backgroundColor,
          colorText: Colors.white,
          borderRadius: 10,
          margin: const EdgeInsets.all(10),
          duration: duration,
          animationDuration: const Duration(milliseconds: 200),
          icon: icon != null ? Icon(icon, color: Colors.white) : null,
        );
      } catch (e) {
        debugPrint('SnackBarHelper error: $e');
      }
    });
  }

  static void showErrorSnackbar(String message) {
    _show(
      title: 'Error',
      message: message,
      backgroundColor: Colors.redAccent,
      icon: Icons.error,
    );
  }

  static void showSuccessSnackbar(String message) {
    _show(
      title: 'Success',
      message: message,
      backgroundColor: Colors.green,
      position: SnackPosition.BOTTOM,
      icon: Icons.check_circle,
    );
  }

  static void showSnackbar({
    required String title,
    required String message,
    SnackPosition position = SnackPosition.TOP,
    Color backgroundColor = Colors.black87,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    _show(
      title: title,
      message: message,
      backgroundColor: backgroundColor,
      position: position,
      icon: icon,
      duration: duration,
    );
  }
}
