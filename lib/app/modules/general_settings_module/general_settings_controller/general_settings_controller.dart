import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';

class GeneralSettingsController extends GetxController {
  // Theme
  var isDarkMode = false.obs;
  var zoomLevel = 12.0.obs;
  // Dropdown values
  var vehicleIconSize = 'Small'.obs;
  var timeFormat = '12 Hours'.obs;
  var speedoMeter = 'Analog'.obs;
  var defaultPage = 'Live Page'.obs;
  var mapType = 'Normal'.obs;
  var fuelUnit = 'Liter'.obs;
  var language = 'English'.obs;
  var speed = 'kmh'.obs;
  var distance = 'km'.obs;
  var voiceCommand = 'ON'.obs;
  var currency = 'INR'.obs;
  var livePageTrail = 'OFF'.obs;
  var showHistoryOnLive = 'OFF'.obs;
  var notification = 'ON'.obs;
  var historyRouteColor = 'Default Color'.obs;
  var appColor = 'Default Color'.obs;
  var setPassword = 'set Password'.obs;

  Color pickerColor = Color(0xff443a49);
  Color currentColor = Color(0xff443a49);

  // Options for each dropdown
  final vehicleIconSizeOptions = ['Small', 'Medium', 'Large'];
  final timeFormatOptions = ['12 Hours', '24 Hours'];
  final speedoMeterOptions = ['Analog', 'Digital'];
  final defaultPageOptions = ['Live Page', 'History Page', 'Reports Page'];
  final mapTypeOptions = ['Normal', 'Satellite', 'Terrain', 'Hybrid'];
  final fuelUnitOptions = ['Liter', 'Gallon', 'Imperial Gallon'];
  final languageOptions = ['English', 'Hindi', 'Spanish', 'French', 'German'];
  final speedOptions = ['kmh', 'mph'];
  final distanceOptions = ['km', 'miles'];
  final onOffOptions = ['ON', 'OFF'];
  final historyRouteColorOptions = ['Default Color', 'Custom Color'];
  final appColorOptions = ['Default Color', 'Custom Color'];
  final setPasswordOptions = [
    'Set passwRord',
  ];
  final currencyOptions = ['INR', 'USD', 'EUR', 'GBP', 'JPY'];

  final TextEditingController passwordController = TextEditingController();

  // Observable variables
  var passwordText = ''.obs;
  var isPasswordVisible = false.obs;
  // Toggle theme
  void toggleTheme(bool value) {
    isDarkMode.value = !isDarkMode.value;
    Get.changeTheme(isDarkMode.value ? ThemeData.dark() : ThemeData.light());
  }

  // Show selection dialog
  void showSelectionDialog(String title, List<String> options, RxString selectedValue) {
    RxString tempSelection = selectedValue.value.obs;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        child: Container(
          width: Get.width * 0.8,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Text(
                'Choose ${title.toLowerCase()}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 3),
              // Divider line
              Container(
                height: 3,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 10),

              // Options list
              if (title != 'Set password')
                ...options
                    .map((option) => Obx(() => Container(
                          child: InkWell(
                            onTap: () {
                              debugPrint(">>>>>>>>>>>>${tempSelection.value}");
                              if (tempSelection.value != "Custom Color") {
                                colorPickerDialog(tempSelection.value);
                              }
                              tempSelection.value = option;
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                              child: Row(
                                children: [
                                  // Colored square indicator
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: tempSelection.value == option ? ApplicationColors.lightRed : Colors.grey[300],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  // Option text
                                  Text(
                                    option,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: tempSelection.value == option ? Colors.black : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )))
                    .toList(),
              if (title == 'Set password')
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey[400]!,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: passwordController,
                    obscureText: isPasswordVisible.value,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      letterSpacing: 2.0,
                    ),
                    decoration: InputDecoration(
                      hintText: '••••••',
                      hintStyle: TextStyle(
                        fontSize: 20,
                        color: Colors.grey[500],
                        letterSpacing: 4.0,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      // suffixIcon: IconButton(
                      //   icon: Icon(
                      //     isPasswordVisible.value ? Icons.visibility : Icons.visibility_off,
                      //     color: Colors.grey[600],
                      //   ),
                      //   onPressed: togglePasswordVisibility,
                      // ),
                    ),
                    onChanged: (value) {
                      // Real-time validation can be added here
                    },
                  ),
                ),

              const SizedBox(height: 15),

              // Action buttons
              Row(
                children: [
                  // Cancel button
                  Expanded(
                    child: Container(
                      height: 40,
                      child: ElevatedButton(
                        onPressed: () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ApplicationColors.lightRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'CANCEL',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // OK button
                  Expanded(
                    child: Container(
                      height: 40,
                      child: ElevatedButton(
                        onPressed: () {
                          selectedValue.value = tempSelection.value;
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ApplicationColors.lightRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'OK',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  void onInit() {
    super.onInit();
    // Listen to text changes
    passwordController.addListener(() {
      passwordText.value = passwordController.text;
    });
  }

  @override
  void onClose() {
    passwordController.dispose();
    super.onClose();
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  // Clear password
  void clearPassword() {
    passwordController.clear();
    passwordText.value = '';
  }

  // Validate and save password
  void savePassword() {
    if (passwordController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a password',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (passwordController.text.length < 6) {
      Get.snackbar(
        'Error',
        'Password must be at least 6 characters',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Save password logic here
    debugPrint('Password saved: ${passwordController.text}');

    Get.snackbar(
      'Success',
      'Password set successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );

    Get.back(result: passwordController.text);
  }

  // Cancel dialog
  void cancelDialog() {
    clearPassword();
    Get.back();
  }

  // ValueChanged<Color> callback
  void changeColor(Color color) {
    pickerColor = color;
  }

  void colorPickerDialog(String title) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        child: Container(
          width: Get.width * 0.8,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Text(
                'Choose ${title.toLowerCase()}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Divider(color: Colors.grey[300], thickness: 2),
              const SizedBox(height: 15),

              // Color Picker
              SingleChildScrollView(
                child: ColorPicker(
                  pickerColor: pickerColor,
                  onColorChanged: changeColor,
                  enableAlpha: false,
                  displayThumbColor: true,
                ),
              ),

              const SizedBox(height: 15),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    child: const Text("Cancel"),
                    onPressed: () => Get.back(),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    child: const Text("Select"),
                    onPressed: () {
                      currentColor = pickerColor;
                      Get.back(); // close dialog
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}
