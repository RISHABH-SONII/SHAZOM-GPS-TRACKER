import 'dart:convert';

import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart';

class GroupedVehicles {
  final String groupName;
  final int count;
  final List<Items> vehicles;

  GroupedVehicles({
    required this.groupName,
    required this.count,
    required this.vehicles,
  });

  Map<String, dynamic> toJson() {
    return {
      "groupName": groupName,
      "count": count,
      "vehicles": vehicles.map((v) => v.toJson()).toList(),
    };
  }

  factory GroupedVehicles.fromJson(Map<String, dynamic> json) {
    return GroupedVehicles(
      groupName: json["groupName"],
      count: json["count"],
      vehicles: (json["vehicles"] as List)
          .map((v) => Items.fromJson(v))
          .toList(),
    );
  }

  static String encodeList(List<GroupedVehicles> groups) =>
      jsonEncode(groups.map((e) => e.toJson()).toList());

  static List<GroupedVehicles> decodeList(String groupsJson) =>
      (jsonDecode(groupsJson) as List)
          .map((e) => GroupedVehicles.fromJson(e))
          .toList();
}