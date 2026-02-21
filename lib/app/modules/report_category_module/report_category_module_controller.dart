import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/report_category_module/models/report_type.dart';
import 'package:shazomgps/app/networking/api_client.dart';
import 'package:shazomgps/app/networking/dio_interceptor.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

class ReportCategoryModuleController extends GetxController {
  // Observable list for report types from API
  final RxList<ReportType> reportTypes = <ReportType>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final ApiClient _apiClient = ApiClient();

  @override
  void onInit() {
    super.onInit();
    fetchReports();
  }

  /// Fetch reports from API
  Future<void> fetchReports() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Get user token
      final token = await SharedPrefHelper.getToken();
      if (token == null || token.isEmpty) {
        throw 'User token not found. Please login again.';
      }

      debugPrint('ReportCategoryController: Fetching reports from API');

      // Call API
      final response = await _apiClient.getReports("en", token);

      if (response.response.statusCode == 200 && response.data != null) {
        final responseData = response.data as Map<String, dynamic>;

        // Extract items -> types from response
        if (responseData.containsKey('items') &&
            responseData['items'] != null &&
            responseData['items'].containsKey('types')) {
          final typesData = responseData['items']['types'] as List<dynamic>;

          // ✅ Allowed report titles (case-insensitive)
          final allowedTitles = [
            "General information",
            "Travel sheet",
            "Travel sheet custom",
            "Events",
            "Fuel level",
            "Temperature",
            "Engine hours daily",
            "Ignition ON/OFF",
            "Expenses",
            "Fuel fillings",
            "Fuel thefts",
            "Work hours daily",
          ];

          // Convert to ReportType objects
          final types = typesData
              .map((item) => ReportType.fromJson(item as Map<String, dynamic>))
              .toList();

          //Convert & filter only allowed report types
          final filteredTypes = typesData
              .map((item) => ReportType.fromJson(item as Map<String, dynamic>))
              .where((type) => allowedTitles.any(
                (title) => type.title.toLowerCase() == title.toLowerCase(),
          ))
              .toList();

          //Assign filtered data
          reportTypes.assignAll(filteredTypes);
          debugPrint(
              'ReportCategoryController: Loaded ${filteredTypes.length} filtered report types');
        } else {
          throw 'Invalid response format: items.types not found';
        }
      } else {
        throw 'API request failed with status: ${response.response.statusCode}';
      }
    } on DioException catch (e) {
      final errorMsg = DioInterceptor.getCustomErrorMessage(e);
      errorMessage.value = errorMsg;
      SnackBarHelper.showSnackbar(title: 'Error', message: errorMsg);
      debugPrint('ReportCategoryController: DioException - $errorMsg');
    } catch (e) {
      final errorMsg = e.toString();
      errorMessage.value = errorMsg;
      SnackBarHelper.showSnackbar(title: 'Error', message: errorMsg);
      debugPrint('ReportCategoryController: Error - $errorMsg');
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh reports
  Future<void> refreshReports() async {
    await fetchReports();
  }
}
