import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:retrofit/retrofit.dart';
import 'package:shazomgps/app/data_models/login/login_response_model.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart';

import '../data_models/alert_list_model/alert_list_response.dart';
import '../data_models/get_geofence_list_model/get_geofence_list_model.dart';
import '../data_models/latestDevice/get_device_latest_model.dart';
import '../data_models/send_command_data_model/send_command_data_model.dart';

part 'api_client.g.dart';

@RestApi(baseUrl: 'https://go.shazcomgps.net/api')
abstract class ApiClient {
  factory ApiClient() {
    Dio dio = Dio(BaseOptions(
      contentType: "application/json",
      receiveTimeout: const Duration(milliseconds: 30000),
      connectTimeout: const Duration(milliseconds: 30000),
    ));

    dio.interceptors.add(PrettyDioLogger(
        requestBody: true,
        requestHeader: true,
        responseBody: true,
        responseHeader: true));
    return _ApiClient(dio);
  }

  @POST("/login")
  Future<LoginResponseModel> userLogin(
    @Body() Map<String, dynamic> requestBody,
  );

  @GET("/get_devices")
  Future<List<VehicleListResponse>> getDevices(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
  );

  @GET("/get_devices_latest")
  Future<GetDeviceLatest> getLatestDevices(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
    @Query("filters[id]") int deviceId,
  );

  @GET("/get_history")
  Future<dynamic> getHistory(
    @Query("snap_to_road") bool snapToRoad,
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
    @Query("device_id") int deviceId,
    @Query("from_date") String fromDate,
    @Query("from_time") String fromTime,
    @Query("to_date") String toDate,
    @Query("to_time") String toTime,
  );

  @GET("/send_command_data")
  Future<SendCommandDataModel> sendCommandData(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
  );

  @POST("/send_gprs_command")
  Future sendGPRSCommand(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
    @Body() Map<String, dynamic> requestBody,
  );

  @POST("/send_sms_command")
  Future sendSMSCommand(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
    @Body() Map<String, dynamic> requestBody,
  );

  @POST("/add_geofence")
  Future addGeofence(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
    @Body() Map<String, dynamic> requestBody,
  );

  @GET("/get_geofences")
  Future<GetGeofenceListModel> getGeoFencesList(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
  );

  @GET("/get_alerts")
  Future<AlertListResponse> getAlertsList(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
  );

  @POST("/add_alert")
  Future<HttpResponse<dynamic>> addAlert(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
    @Body() Map<String, dynamic> requestBody,
  );

  @GET("/destroy_alert")
  Future<HttpResponse<dynamic>> deleteAlert(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
    @Query("alert_id") int alertId,
  );

  @POST("/edit_alert")
  Future<HttpResponse<dynamic>> editAlert(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
    @Body() Map<String, dynamic> requestBody,
  );

  @POST("/fcm_token")
  Future<HttpResponse<dynamic>> submitFcmToken(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
    @Body() Map<String, dynamic> requestBody,
  );

  @GET("/get_reports")
  Future<HttpResponse<dynamic>> getReports(
    @Query("lang") String lang,
    @Query("user_api_hash") String token,
  );

  @POST("/generate_report")
  Future<HttpResponse<dynamic>> generateReport(
      @Query("lang") String lang,
      @Query("user_api_hash") String token,
      @Body() Map<String, dynamic> requestBody,
      );
}

// @GET("holiday")
// Future<HolidayResponse> holidayList();
//
// @POST("leave")
// Future<LeaveResponse> applyLeave(@Body() Map<String, dynamic> request);
//
// @GET("leave/leave/type")
// Future<LeaveTypeResponse> leaveType();
//
// @GET('leave/{userId}')
// Future<LeaveListResponse> getLeaveList(@Path('userId') String userId);
//
// @GET("attendance")
// Future<AttendanceResponse> attendanceData(
//     @Query('userId') String? userId,
//     @Query('date') String? date,
//     );

// @POST("users/forget_passwrd")
// Future<ForgetResponse> forgetPassword(
//     @Body() Map<String, dynamic> requestBody,
//     );
//
// // @GET("users/{Id}")
// // Future<UserDataResponse> userData(
// //   @Path('Id') String? userId,
// // );
// @GET('users/{Id}')
// Future<UserDataResponse> userData(
//     @Path('Id') String? userId,
//     @Header('Authorization') String token, // ✅ Add token here
//     );
//
// @POST("users/edit_profile_picture/{Id}")
// @MultiPart()
// Future<UpdateProfilePicResponse> updateProfilePic(@Path('Id') String userId, @Part(name: "image") Map<String, dynamic> file);
//
// @POST("attendance/check-in")
// Future<CheckInResponse> checkInApi(
//     @Body() Map<String, dynamic> bodyData,
//     );
//
// @GET("attendance")
// Future<GetCheckInResponse> getCheckInApi(
//     @Query("userId") String userId,
//     @Query("date") String date,
//     );
// @GET("attendance/getattendanceListByDate")
// Future<GetDataByDateResponse> getDataByDate(
//     @Query("userId") String userId,
//     @Query("startdate") String startdate,
//     @Query("enddate") String enddate,
//     );
