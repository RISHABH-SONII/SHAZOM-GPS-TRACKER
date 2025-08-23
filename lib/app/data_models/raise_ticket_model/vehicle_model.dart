class Vehicle {
  final String id;
  final String number;
  final String type;
  final String location;

  Vehicle({
    required this.id,
    required this.number,
    required this.type,
    required this.location,
  });

  String get displayText => '$number $type, Loc $location';
}
