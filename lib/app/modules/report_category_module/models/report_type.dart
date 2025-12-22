import 'package:json_annotation/json_annotation.dart';

part 'report_type.g.dart';

@JsonSerializable()
class ReportType {
  final int id;
  final String title;

  ReportType({
    required this.id,
    required this.title,
  });

  factory ReportType.fromJson(Map<String, dynamic> json) =>
      _$ReportTypeFromJson(json);

  Map<String, dynamic> toJson() => _$ReportTypeToJson(this);
}
