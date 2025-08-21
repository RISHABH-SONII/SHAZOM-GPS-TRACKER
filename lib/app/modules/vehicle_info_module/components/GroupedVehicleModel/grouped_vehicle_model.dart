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
}