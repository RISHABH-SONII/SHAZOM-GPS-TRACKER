import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shazomgps/app/utils/snackBar.dart';

class DioInterceptor{
  static void handleApiError(DioException error) {
    debugPrint("API Error: $error");
    String errorMessage = getCustomErrorMessage(error);
    debugPrint("ErrorMessage : $errorMessage");
    SnackBarHelper.showSnackbar(title: "OOPS",message: errorMessage);
  }

  static String getCustomErrorMessage(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return "Request timed out, try again";
    }
    if (error.response != null) {
      switch (error.response?.statusCode) {
        case 400:
          return "Bad request, check input";
        case 401:
          return "Invalid Username or password";
        case 403:
          return "Access forbidden";
        case 404:
          return "Not found, try again";
        case 500:
          return "Server error, try later";
        case 503:
          return "Service unavailable, try later";
        default:
          return "Unexpected error occurred";
      }
    }
    return "Network error, check connection";
  }
}