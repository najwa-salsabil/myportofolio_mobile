import 'package:json_annotation/json_annotation.dart';
import 'package:myportofolio_mobile/models/json_converters.dart';

part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.institution,
    required this.degree,
    required this.fieldOfStudy,
    required this.startDate,
    this.endDate,
    this.gpa,
    this.description = '',
    this.id,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String institution;
  final String degree;
  final String fieldOfStudy;

  @ApiDateConverter()
  final DateTime startDate;

  @NullableApiDateConverter()
  final DateTime? endDate;

  @GpaConverter()
  final double? gpa;

  @JsonKey(defaultValue: '')
  final String description;

  bool get isOngoing => endDate == null;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
