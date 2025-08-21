import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shazomgps/app/data_models/login/login_response_model.dart';
import 'package:shazomgps/app/routes/app_pages.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

class LoginScreenController extends GetxController {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  var isPasswordVisible = false.obs;
  var isLoading = false.obs;
  var loginResponse = Rxn<LoginResponseModel>();
  DateTime lastLoginAttempt = DateTime.now().subtract(const Duration(seconds: 5));

  @override
  void onInit() {
    super.onInit();
    usernameController.text = 'kamlesh@inurum.com';
    passwordController.text = 'Kam@2050!';
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() => isPasswordVisible.toggle();

  // Handle forgot password
  void onForgotPassword() {
    // Add your forgot password logic here
    SnackBarHelper.showSnackbar(
        title: "Forgot Password", message: "Please contact your administrator");
  }

  Future<void> onLogin() async {
    if (!validateForm()) return;
    try {
      isLoading.value = true;
      Get.offAllNamed(Routes.dashBoardScreen);
      SnackBarHelper.showSnackbar(
          title: 'Success', message: 'Login successful');
    }catch (e) {
      SnackBarHelper.showSnackbar(
          title: 'Error',
          message: e.toString()
      );
    } finally {
      isLoading.value = false;
    }
  }

  bool validateForm() {
    if (usernameController.text.isEmpty) {
      SnackBarHelper.showSnackbar(title: 'Error', message: 'Username required');
      return false;
    }

    if (passwordController.text.length < 6) {
      SnackBarHelper.showSnackbar(
          title: 'Error',
          message: 'Password must be 6+ characters'
      );
      return false;
    }
    return true;
  }
}
