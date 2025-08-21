// class ApiUrls {
//   //Base URL
//   static const String baseUrl = "https://go.shazcomgps.net/api";
//
//   //Static URLs
//   static const String login = "$baseUrl/login";
//
//   // Dynamic URLs
//   static String getDevicesData(String lang, String loginToken) =>
//       "$baseUrl/get_devices?lang=$lang&user_api_hash=$loginToken";
//
//   static String getLiveDevicesData(String lang, String loginToken) =>
//       "$baseUrl/get_devices_latest?lang=$lang&user_api_hash=$loginToken";
//
//   static String getHistoricalData(String lang, String loginToken, int deviceId,
//       String fromDate, String fromTime, String toDate, String toTime) =>
//       "$baseUrl/get_history?lang=$lang&user_api_hash=$loginToken&device_id=$deviceId&from_date=$fromDate&from_time=$fromTime&to_date=$toDate&to_time=$toTime";
// }
