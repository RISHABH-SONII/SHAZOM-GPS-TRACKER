// import 'dart:async';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'package:shazomgps/app/Api/ApiEndPoints.dart';
// import 'package:shazomgps/app/data_models/login/login_response_model.dart';
// import 'package:shazomgps/app/routes/app_pages.dart';
// import 'package:shazomgps/app/utils/snackBar.dart';
//
// class LoginScreenController extends GetxController {
//   final TextEditingController usernameController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//
//   var isPasswordVisible = false.obs;
//   var isLoading = false.obs;
//   var loginResponse = Rxn<LoginResponseModel>();
//
//   @override
//   void onInit() {
//     super.onInit();
//     usernameController.text = 'kamlesh@inurum.com';
//     passwordController.text = 'Kam@2050!';
//   }
//
//   @override
//   void onClose() {
//     usernameController.dispose();
//     passwordController.dispose();
//     super.onClose();
//   }
//
//   void togglePasswordVisibility() => isPasswordVisible.toggle();
//
//   // Handle forgot password
//   void onForgotPassword() {
//     // Add your forgot password logic here
//     SnackBarHelper.showSnackbar(
//         title: "Forgot Password", message: "Please contact your administrator");
//   }
//
//   Future<void> onLogin() async {
//     if (!validateForm()) return;
//     try {
//       isLoading.value = true;
//       await _verifyConnectivity();
//
//       final url = Uri.parse(ApiUrls.login);
//
//       final response = await http.post(url);
//
//       isLoading.value = false;
//
//       if(response.statusCode == 200){
//         SnackBarHelper.showSnackbar(title: "Success", message: "Login Successful");
//         loginResponse = LoginResponseModel.fromJson(json.decode(response.body));
//       }
//     }catch (e) {
//       SnackBarHelper.showSnackbar(
//           title: 'Error',
//           message: e.toString()
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   bool validateForm() {
//     if (usernameController.text.isEmpty) {
//       SnackBarHelper.showSnackbar(title: 'Error', message: 'Username required');
//       return false;
//     }
//
//     if (passwordController.text.length < 6) {
//       SnackBarHelper.showSnackbar(
//           title: 'Error',
//           message: 'Password must be 6+ characters'
//       );
//       return false;
//     }
//     return true;
//   }
//
//   Future<void> _verifyConnectivity() async {
//     final connectivity = await Connectivity().checkConnectivity();
//     if (connectivity == ConnectivityResult.none) {
//       throw 'No internet connection';
//     }
//   }
//
// }

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/data_models/login/login_response_model.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/networking/dio_interceptor.dart';
import 'package:shazomgps/app/routes/app_pages.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

class LoginScreenController extends GetxController {
  late var usernameController = TextEditingController();
  late var passwordController = TextEditingController();

  final isPasswordVisible = false.obs;
  final isLoading = false.obs;
  final loginResponse = Rxn<LoginResponseModel>();

  final ApiClient _apiClient = ApiClient();

  @override
  void onInit() {
    super.onInit();
    usernameController = TextEditingController(
      text: SharedPrefHelper.getUsername() ?? '',
    );
    passwordController = TextEditingController(
      text: SharedPrefHelper.getPassword() ?? '',
    );

    // // Optional: Remove in production
    // usernameController.text = 'kamlesh@inurum.com';
    // passwordController.text = 'Kam@2050!';
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() => isPasswordVisible.toggle();

  /// Forgot password handler
  void onForgotPassword() {
    Get.toNamed(Routes.enterEmailScreen);
  }

  // SnackBarHelper.showSnackbar(
  //   title: "Forgot Password",
  //   message: "Please contact your administrator",
  // );

  /// Login API Call
  Future<void> onLogin() async {
    if (!validateForm()) return;

    try {
      isLoading.value = true;
      await _verifyConnectivity();

      final requestBody = {
        'email': usernameController.text.trim(),
        'password': passwordController.text.trim(),
      };

      final response = await _apiClient.userLogin(requestBody);

      // Process login response
      await _processLoginResponse(response);
      usernameController.clear();
      passwordController.clear();
      Get.offAllNamed(Routes.dashBoardScreen);
      SnackBarHelper.showSnackbar(title: 'Success', message: 'Login successful');
    } on DioException catch (e) {
      DioInterceptor.handleApiError(e);
    } on TimeoutException {
      SnackBarHelper.showSnackbar(
          title: 'Timeout', message: 'Request timed out. Please try again');
    } catch (e) {
      SnackBarHelper.showSnackbar(title: 'Error', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Form Validation
  bool validateForm() {
    if (usernameController.text.trim().isEmpty) {
      SnackBarHelper.showSnackbar(title: 'Error', message: 'Username required');
      return false;
    }

    if (passwordController.text.trim().length < 6) {
      SnackBarHelper.showSnackbar(
          title: 'Error', message: 'Password must be 6+ characters');
      return false;
    }
    return true;
  }

  /// Connectivity check
  Future<void> _verifyConnectivity() async {
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) {
      throw 'No internet connection';
    }
  }

  /// Process login response
  Future<void> _processLoginResponse(LoginResponseModel response) async {
    if (response.status != 1) {
      throw 'Login failed';
    }

    loginResponse.value = response;

    if (response.userApiHash == null) throw 'No token received';

    debugPrint("Login Token ::: ${response.userApiHash}");
    await SharedPrefHelper.saveToken(response.userApiHash!);
    await SharedPrefHelper.saveLoginStatus(true);
    await SharedPrefHelper.saveUsername(usernameController.text.trim());
    await SharedPrefHelper.savePassword(passwordController.text.trim());
  }

  // Future<void> _processLoginResponse(Map<String, dynamic> response) async {
  //   if (response['status'] != 1) {
  //     throw response['message'] ?? 'Login failed';
  //   }
  //
  //   final model = LoginResponseModel.fromJson(response);
  //   loginResponse.value = model;
  //   debugPrint("Login Token ::: ${model.userApiHash!}");
  //
  //   if (model.userApiHash == null) throw 'No token received';
  //
  //   await SharedPrefHelper.saveToken(model.userApiHash!);
  //   await SharedPrefHelper.saveLoginStatus(true);
  // }
}
