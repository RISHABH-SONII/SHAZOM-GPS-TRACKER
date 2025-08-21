// import 'dart:async';
// import 'dart:convert';
//
// import 'package:get/get.dart';
// import 'package:pull_to_refresh/pull_to_refresh.dart';
// import 'package:http/http.dart' as http;
// import 'package:shazomgps/app/Api/auth_service.dart';
// import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart';
// import 'package:shazomgps/app/modules/vehicle_info_module/components/GroupedVehicleModel/grouped_vehicle_model.dart';
// import 'package:shazomgps/app/utils/SharedPrefHelper.dart';
// import 'package:shazomgps/app/utils/snackBar.dart';
//
// class VehicleInfoController extends GetxController {
//   // Reactive state variables
//   final groupedVehicles = <GroupedVehicles>[].obs;
//   final selectedGroupIndex = 0.obs;
//   final isLoading = false.obs;
//   final errorMessage = RxString('');
//   final RefreshController refreshController = RefreshController(initialRefresh: false);
//
//   @override
//   void onInit() {
//     super.onInit();
//     // loadVehicleData();
//   }
//
//   void selectGroup(int index) {
//     selectedGroupIndex.value = index;
//   }
//
//   // Future<void> loadVehicleData() async {
//   //   try {
//   //     _setLoadingState(true);
//   //
//   //     final token = await _getValidToken();
//   //     print("Login token vehicle info ::: $token");
//   //     final response = await _fetchVehicleData(token);
//   //
//   //     _handleApiResponse(response);
//   //   } catch (e) {
//   //     _handleError(e);
//   //   } finally {
//   //     _setLoadingState(false);
//   //   }
//   // }
//
//   // Helper methods
//   // Future<String> _getValidToken() async {
//   //   final token = SharedPrefHelper.getToken();
//   //   if (token == null || token.isEmpty) {
//   //     throw 'Session expired. Please login again.';
//   //   }
//   //   return token;
//   // }
//
//   // Future<List<dynamic>> _fetchVehicleData(String token) async {
//   //   try {
//   //     final response = await AuthService.getDevices("en", token)
//   //         .timeout(const Duration(seconds: 10));
//   //     return _parseResponse(response);
//   //   } catch (e) {
//   //     print('Failed to fetch vehicle data: ${e.toString()}');
//   //     throw 'Failed to fetch vehicle data: ${e.toString()}';
//   //   }
//   // }
//
//   // List<dynamic> _parseResponse(http.Response response) {
//   //   if (response.statusCode != 200) {
//   //     throw 'Server error: ${response.statusCode}';
//   //   }
//   //   return jsonDecode(response.body);
//   // }
//
//   // void _handleApiResponse(List<dynamic> response) {
//   //   final vehicleGroups = response
//   //       .map((groupJson) => VehicleListResponse.fromJson(groupJson))
//   //       .toList();
//   //
//   //   final ungrouped = vehicleGroups.firstWhere(
//   //         (group) => group.title == 'Ungrouped',
//   //     orElse: () => VehicleListResponse(items: []),
//   //   );
//   //
//   //   _groupVehicles(ungrouped);
//   // }
//
//   // void _groupVehicles(VehicleListResponse response) {
//   //   if (response.items == null || response.items!.isEmpty) {
//   //     throw 'No vehicles found';
//   //   }
//   //
//   //   final allVehicles = response.items ?? [];
//   //
//   //   // Initialize groups
//   //   final groups = {
//   //     'moving': <Items>[],
//   //     'stopped': <Items>[],
//   //     'offline': <Items>[],
//   //     'engine': <Items>[],
//   //     'blocked': <Items>[],
//   //   };
//   //
//   //   // Categorize vehicles
//   //   for (final vehicle in allVehicles) {
//   //     try {
//   //       final iconColor = vehicle.iconColor?.toLowerCase() ?? '';
//   //       if (vehicle.iconColor == 'green') {
//   //         groups['moving']!.add(vehicle);
//   //       } else if (vehicle.iconColor == 'yellow') {
//   //         groups['stopped']!.add(vehicle);
//   //       } else if (vehicle.iconColor == 'red') {
//   //         groups['offline']!.add(vehicle);
//   //       } else if (vehicle.iconColor == 'blue') {
//   //         groups['engine']!.add(vehicle);
//   //       } else if (vehicle.iconColor == 'black') {
//   //         groups['blocked']!.add(vehicle);
//   //       }
//   //     } catch (e) {
//   //       print('Error processing vehicle ${vehicle.name}: $e');
//   //       throw "Error processing vehicle ${vehicle.name}: $e";
//   //     }
//   //   }
//   //
//   //   // Create GroupedVehicles objects
//   //   final result = [
//   //     GroupedVehicles(
//   //       groupName: 'All vehicles',
//   //       count: allVehicles.length,
//   //       vehicles: allVehicles,
//   //     ),
//   //     GroupedVehicles(
//   //       groupName: 'Running',
//   //       count: groups['moving']!.length,
//   //       vehicles: groups['moving']!,
//   //     ),
//   //     GroupedVehicles(
//   //       groupName: 'Idle',
//   //       count: groups['stopped']!.length,
//   //       vehicles: groups['stopped']!,
//   //     ),
//   //     GroupedVehicles(
//   //       groupName: 'Offline',
//   //       count: groups['offline']!.length,
//   //       vehicles: groups['offline']!,
//   //     ),
//   //     GroupedVehicles(
//   //       groupName: 'Engine On',
//   //       count: groups['engine']!.length,
//   //       vehicles: groups['engine']!,
//   //     ),
//   //     GroupedVehicles(
//   //       groupName: 'Blocked',
//   //       count: groups['blocked']!.length,
//   //       vehicles: groups['blocked']!,
//   //     ),
//   //   ];
//   //
//   //   groupedVehicles.value = result;
//   // }
//
//   // void _handleError(dynamic error) {
//   //   errorMessage.value = error.toString();
//   //
//   //   if (error is http.ClientException) {
//   //     SnackBarHelper.showSnackbar(
//   //       title: 'Connection Error',
//   //       message: 'Please check your internet connection',
//   //     );
//   //   } else if (error is TimeoutException) {
//   //     SnackBarHelper.showSnackbar(
//   //       title: 'Timeout',
//   //       message: 'Request took too long. Please try again',
//   //     );
//   //   } else {
//   //     SnackBarHelper.showSnackbar(
//   //       title: 'Error',
//   //       message: error.toString(),
//   //     );
//   //   }
//   // }
//
//   // void _setLoadingState(bool loading) {
//   //   isLoading.value = loading;
//   //   if (loading) errorMessage.value = '';
//   // }
//   //
//   // // Refresh data
//
//   Future<void> refreshData() async {
//     // await loadVehicleData();
//   }
// }


// import 'package:get/get.dart';
// import 'package:pull_to_refresh/pull_to_refresh.dart';
// import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart';
// import 'package:shazomgps/app/modules/vehicle_info_module/components/GroupedVehicleModel/grouped_vehicle_model.dart';
//
// class VehicleInfoController extends GetxController {
//   final groupedVehicles = <GroupedVehicles>[].obs;
//   final selectedGroupIndex = 0.obs;
//   final isLoading = false.obs;
//   final errorMessage = ''.obs;
//   final RefreshController refreshController = RefreshController(initialRefresh: false);
//
//   @override
//   void onInit() {
//     super.onInit();
//     _loadStaticData();
//   }
//
//   void _loadStaticData() {
//     // Mock vehicles
//     final vehicles = [
//       Items(
//         id: 2613,
//         name: "UP82AP2250",
//         iconColor: "grey",
//         speed: 0,
//         address: "No data",
//         time: "Aug 05,2025 07:50:29 PM",
//
//       ),
//       Items(
//           id: 2409,
//         name: "UP80HQ9261",
//         iconColor: "red",
//         speed: 0,
//         address: "Arjun Nagar, Agra Division, 282001, Agra, India, Uttar Pradesh",
//         time: "Aug 05,2025 07:50:29 PM"
//       ),
//       Items(
//           id: 6358,
//         name: "HOSHIYAR",
//         iconColor: "blue",
//         speed: 0,
//         address: "Shastri Puram Road, 103-A, Lohamandi, Agra, 282007, Agra",
//         time: "Aug 05,2025 07:50:29 PM"
//       ),
//     ];
//
//     groupedVehicles.value = [
//       GroupedVehicles(
//         groupName: 'All vehicles',
//         count: vehicles.length,
//         vehicles: vehicles,
//       ),
//       GroupedVehicles(
//         groupName: 'Running',
//         count: 1,
//         vehicles: [vehicles[0]],
//       ),
//       GroupedVehicles(
//         groupName: 'Idle',
//         count: 1,
//         vehicles: [vehicles[1]],
//       ),
//       GroupedVehicles(
//         groupName: 'Offline',
//         count: 0,
//         vehicles: [],
//       ),
//       GroupedVehicles(
//         groupName: 'Engine On',
//         count: 1,
//         vehicles: [vehicles[2]],
//       ),
//       GroupedVehicles(
//         groupName: 'Blocked',
//         count: 0,
//         vehicles: [],
//       ),
//     ];
//   }
//
//   Future<void> refreshData() async {
//     _loadStaticData();
//     refreshController.refreshCompleted();
//   }
// }


import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/components/GroupedVehicleModel/grouped_vehicle_model.dart';

class VehicleInfoController extends GetxController {
  final groupedVehicles = <GroupedVehicles>[].obs;
  final selectedGroupIndex = 0.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final RefreshController refreshController =
  RefreshController(initialRefresh: false);

  @override
  void onInit() {
    super.onInit();
    _loadStaticData();
  }

  void _loadStaticData() {
    // Simulated static VehicleListResponse data
    final vehicleListResponse = VehicleListResponse(
      id: 1,
      title: "Ungrouped",
      items: [
        Items(
          id: 2613,
          alarm: 0,
          name: "UP82AP2250",
          online: "online",
          time: "Aug 05,2025 07:50:29 PM",
          timestamp: 1754662549,
          lat: 27.1767,
          lng: 78.0081,
          speed: 60,
          address: "No data",
          iconColor: "green",
          deviceData: DeviceData(
            id: 101,
            name: "UP82AP2250",
            imei: "123456789012345",
            iconColors: IconColors(moving: "green"),
          ),
        ),
        Items(
          id: 2409,
          alarm: 0,
          name: "UP80HQ9261",
          online: "offline",
          time: "Aug 05,2025 07:50:29 PM",
          timestamp: 1754662549,
          lat: 27.2046,
          lng: 77.4977,
          speed: 0,
          address: "Arjun Nagar, Agra Division, 282001, Agra, India, Uttar Pradesh",
          iconColor: "yellow",
          deviceData: DeviceData(
            id: 102,
            name: "UP80HQ9261",
            imei: "987654321098765",
            iconColors: IconColors(stopped: "yellow"),
          ),
        ),
        Items(
          id: 6358,
          alarm: 0,
          name: "HOSHIYAR",
          online: "online",
          time: "Aug 05,2025 07:50:29 PM",
          timestamp: 1754662549,
          lat: 27.20,
          lng: 77.50,
          speed: 0,
          address: "Shastri Puram Road, Lohamandi, Agra",
          iconColor: "blue",
          deviceData: DeviceData(
            id: 103,
            name: "HOSHIYAR",
            imei: "112233445566778",
            iconColors: IconColors(engine: "blue"),
          ),
        ),
      ],
    );

    // Grouping logic
    final allVehicles = vehicleListResponse.items ?? [];
    final groups = {
      'moving': <Items>[],
      'stopped': <Items>[],
      'offline': <Items>[],
      'engine': <Items>[],
      'blocked': <Items>[],
    };

    for (final vehicle in allVehicles) {
      switch (vehicle.iconColor?.toLowerCase()) {
        case 'green':
          groups['moving']!.add(vehicle);
          break;
        case 'yellow':
          groups['stopped']!.add(vehicle);
          break;
        case 'red':
          groups['offline']!.add(vehicle);
          break;
        case 'blue':
          groups['engine']!.add(vehicle);
          break;
        case 'black':
          groups['blocked']!.add(vehicle);
          break;
      }
    }

    groupedVehicles.value = [
      GroupedVehicles(
        groupName: 'All vehicles',
        count: allVehicles.length,
        vehicles: allVehicles,
      ),
      GroupedVehicles(
        groupName: 'Running',
        count: groups['moving']!.length,
        vehicles: groups['moving']!,
      ),
      GroupedVehicles(
        groupName: 'Idle',
        count: groups['stopped']!.length,
        vehicles: groups['stopped']!,
      ),
      GroupedVehicles(
        groupName: 'Offline',
        count: groups['offline']!.length,
        vehicles: groups['offline']!,
      ),
      GroupedVehicles(
        groupName: 'Engine On',
        count: groups['engine']!.length,
        vehicles: groups['engine']!,
      ),
      GroupedVehicles(
        groupName: 'Blocked',
        count: groups['blocked']!.length,
        vehicles: groups['blocked']!,
      ),
    ];
  }

  Future<void> refreshData() async {
    _loadStaticData();
    refreshController.refreshCompleted();
  }
}
