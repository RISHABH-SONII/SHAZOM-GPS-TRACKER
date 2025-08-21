// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:shazomgps/app/Api/ApiEndPoints.dart';
//
// class AuthService {
//   static Future<http.Response> login(String email, String password) async {
//     return await http.post(
//       Uri.parse(ApiUrls.login),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({'email': email, 'password': password}),
//     ).timeout(const Duration(seconds: 10));
//   }
//
//   static Future<http.Response> getDevices(String lang, String loginToken) async {
//     return await http.post(
//       Uri.parse(ApiUrls.getDevicesData(lang, loginToken)),
//     ).timeout(const Duration(seconds: 10));
//   }
//
//
//   static Future<http.Response> getLiveDevicesData(String lang, String loginToken) async {
//     return await http.post(
//       Uri.parse(ApiUrls.getLiveDevicesData(lang, loginToken)),
//     ).timeout(const Duration(seconds: 10));
//   }
//
//   static Future<http.Response> getHistoricData(String lang, String loginToken, int deviceId,
//       String fromDate, String fromTime, String toDate, String toTime) async {
//     return await http.post(
//       Uri.parse(ApiUrls.getHistoricalData(lang, loginToken, deviceId, fromDate, fromTime, toDate, toTime)),
//     ).timeout(const Duration(seconds: 10));
//   }
//
//
// }
//
