// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
//
// class ForgetModuleController extends GetxController {
//   // Step 1: Enter Email
//   final emailController = TextEditingController();
//
//   // Step 2: Enter OTP + new password
//   final otpController = TextEditingController();
//   final newPasswordController = TextEditingController();
//   final confirmPasswordController = TextEditingController();
//
//   final RxBool isLoading = false.obs;
//   final RxBool isPasswordVisible = false.obs;
//   final RxBool isConfirmPasswordVisible = false.obs;
//
//   final String _baseUrl = 'https://go.shazcomgps.net/api/password_reminder';
//
//   @override
//   void onClose() {
//     emailController.dispose();
//     otpController.dispose();
//     newPasswordController.dispose();
//     confirmPasswordController.dispose();
//     super.onClose();
//   }
//
//   void togglePasswordVisibility() => isPasswordVisible.toggle();
//   void toggleConfirmPasswordVisibility() => isConfirmPasswordVisible.toggle();
//
//   /// Step 1 — Send OTP to email
//   Future<void> sendOtp() async {
//     final email = emailController.text.trim();
//
//     if (email.isEmpty) {
//       _showSnackbar('Error', 'Please enter your email address.', isError: true);
//       return;
//     }
//
//     if (!GetUtils.isEmail(email)) {
//       _showSnackbar('Error', 'Please enter a valid email address.', isError: true);
//       return;
//     }
//
//     try {
//       isLoading.value = true;
//
//       final response = await http.get(
//         Uri.parse(_baseUrl),
//         headers: {'Content-Type': 'application/json'},
//         // GET with body via http package
//       ).timeout(const Duration(seconds: 30));
//
//       // Re-send as a custom request since http.get doesn't support body
//       final request = http.Request('GET', Uri.parse(_baseUrl))
//         ..headers['Content-Type'] = 'application/json'
//         ..body = jsonEncode({'email': email});
//
//       final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
//       final res = await http.Response.fromStream(streamedResponse);
//
//       debugPrint('Send OTP Response: ${res.statusCode} ${res.body}');
//
//       if (res.statusCode == 200) {
//         final data = jsonDecode(res.body);
//         if (data['status'] == true || data['success'] == true || res.statusCode == 200) {
//           _showSnackbar('OTP Sent', 'A verification code has been sent to $email.');
//           Get.toNamed('/reset-password', arguments: {'email': email});
//         } else {
//           _showSnackbar('Error', data['message'] ?? 'Failed to send OTP.', isError: true);
//         }
//       } else {
//         _showSnackbar('Error', 'Server error. Please try again.', isError: true);
//       }
//     } catch (e) {
//       debugPrint('sendOtp error: $e');
//       _showSnackbar('Error', 'Network error. Please check your connection.',
//           isError: true);
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   /// Step 2 — Verify OTP + Reset Password
//   Future<void> resetPassword() async {
//     final email = Get.arguments?['email'] ?? '';
//     final code = otpController.text.trim();
//     final password = newPasswordController.text.trim();
//     final confirmPassword = confirmPasswordController.text.trim();
//
//     if (code.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
//       _showSnackbar('Error', 'Please fill in all fields.', isError: true);
//       return;
//     }
//
//     if (password != confirmPassword) {
//       _showSnackbar('Error', 'Passwords do not match.', isError: true);
//       return;
//     }
//
//     if (password.length < 6) {
//       _showSnackbar('Error', 'Password must be at least 6 characters.', isError: true);
//       return;
//     }
//
//     try {
//       isLoading.value = true;
//
//       final request = http.Request('GET', Uri.parse(_baseUrl))
//         ..headers['Content-Type'] = 'application/json'
//         ..body = jsonEncode({
//           'email': email,
//           'code': int.tryParse(code) ?? code,
//           'password': password,
//         });
//
//       final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
//       final res = await http.Response.fromStream(streamedResponse);
//
//       debugPrint('Reset Password Response: ${res.statusCode} ${res.body}');
//
//       if (res.statusCode == 200) {
//         final data = jsonDecode(res.body);
//         if (data['status'] == true || data['success'] == true || res.statusCode == 200) {
//           _showSnackbar('Success', 'Password reset successfully!');
//           // Clear all and go back to login
//           await Future.delayed(const Duration(seconds: 1));
//           Get.offAllNamed('/login');
//         } else {
//           _showSnackbar('Error', data['message'] ?? 'Invalid code or request.',
//               isError: true);
//         }
//       } else {
//         _showSnackbar('Error', 'Server error. Please try again.', isError: true);
//       }
//     } catch (e) {
//       debugPrint('resetPassword error: $e');
//       _showSnackbar('Error', 'Network error. Please check your connection.',
//           isError: true);
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   void _showSnackbar(String title, String message, {bool isError = false}) {
//     Get.snackbar(
//       title,
//       message,
//       snackPosition: SnackPosition.TOP,
//       backgroundColor: isError ? const Color(0xFFFF5252) : const Color(0xFF4CAF50),
//       colorText: Colors.white,
//       borderRadius: 12,
//       margin: const EdgeInsets.all(16),
//       duration: const Duration(seconds: 3),
//       icon: Icon(
//         isError ? Icons.error_outline : Icons.check_circle_outline,
//         color: Colors.white,
//       ),
//     );
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ForgetModuleController extends GetxController {
  // Step 1: Enter Email
  final emailController = TextEditingController();

  // Step 2: Enter OTP + new password
  final otpController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxString emailSentTo = ''.obs; // fallback if Get.arguments is null

  final String _baseUrl = 'https://go.shazcomgps.net/api/password_reminder';

  @override
  void onClose() {
    emailController.dispose();
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() => isPasswordVisible.toggle();
  void toggleConfirmPasswordVisibility() => isConfirmPasswordVisible.toggle();

  /// Step 1 — Send OTP to email
  Future<void> sendOtp() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      _showSnackbar('Error', 'Please enter your email address.', isError: true);
      return;
    }

    if (!GetUtils.isEmail(email)) {
      _showSnackbar('Error', 'Please enter a valid email address.', isError: true);
      return;
    }

    try {
      isLoading.value = true;

      // GET — email sent as query parameter to trigger OTP
      final uri = Uri.parse(_baseUrl).replace(queryParameters: {'email': email});
      final res = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 30));

      debugPrint('Send OTP Response: ${res.statusCode} ${res.body}');

      final data = jsonDecode(res.body);
      // API returns "status": 1 (int) for success
      final isSuccess = data['status'] == 1 || data['success'] == 1 || data['success'] == true;

      if (res.statusCode == 200 && isSuccess) {
        _showSnackbar('OTP Sent', 'A verification code has been sent to $email.');
        // Store email so ResetPasswordPage can access it safely
        emailSentTo.value = email;
        Get.toNamed('/reset_password_screen', arguments: {'email': email});
      } else {
        _showSnackbar(
          'Error',
          data['message']?.toString() ?? 'Failed to send OTP.',
          isError: true,
        );
      }
    } catch (e) {
      debugPrint('sendOtp error: $e');
      _showSnackbar('Error', 'Network error. Please check your connection.',
          isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  /// Step 2 — Verify OTP + Reset Password
  Future<void> resetPassword() async {
    final email = (Get.arguments as Map?)?['email']?.toString().isNotEmpty == true
        ? (Get.arguments as Map)['email'].toString()
        : emailSentTo.value;
    final code = otpController.text.trim();
    final password = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (email.isEmpty) {
      _showSnackbar('Error', 'Email not found. Please go back and try again.',
          isError: true);
      return;
    }

    if (code.isEmpty) {
      _showSnackbar('Error', 'Please enter the verification code.', isError: true);
      return;
    }

    if (password.isEmpty || confirmPassword.isEmpty) {
      _showSnackbar('Error', 'Please fill in all fields.', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showSnackbar('Error', 'Passwords do not match.', isError: true);
      return;
    }

    if (password.length < 6) {
      _showSnackbar('Error', 'Password must be at least 6 characters.', isError: true);
      return;
    }

    try {
      isLoading.value = true;

      // POST — API requires POST with JSON body (code must be sent as integer)
      final res = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'code': int.tryParse(code) ?? code, // send as int, matching API expectation
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Reset Password Response: ${res.statusCode} ${res.body}');

      final data = jsonDecode(res.body);
      // API returns "status": 1 (int) for success, 0 for failure
      final isSuccess = data['status'] == 1 || data['success'] == 1 || data['success'] == true;

      if (res.statusCode == 200 && isSuccess) {
        _showSnackbar('Success', 'Password reset successfully!');
        await Future.delayed(const Duration(milliseconds: 1500));
        Get.offAllNamed('/login_screen');
      } else {
        // Covers 422 (invalid code), 400, and any other non-200 with an error message
        final errorMsg = data['message']?.toString() ?? 'Invalid code or request.';
        _showSnackbar('Error', errorMsg, isError: true);
      }
    } catch (e) {
      debugPrint('resetPassword error: $e');
      _showSnackbar('Error', 'Network error. Please check your connection.',
          isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: isError ? const Color(0xFFFF5252) : const Color(0xFF4CAF50),
      colorText: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
      icon: Icon(
        isError ? Icons.error_outline : Icons.check_circle_outline,
        color: Colors.white,
      ),
    );
  }
}
