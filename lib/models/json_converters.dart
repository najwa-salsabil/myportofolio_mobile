import 'package:json_annotation/json_annotation.dart';

class ApiDateConverter implements JsonConverter<DateTime, String> {
  const ApiDateConverter();

  @override
  DateTime fromJson(String json) => DateTime.parse(json);

  @override
  String toJson(DateTime date) => formatApiDate(date);
}

class NullableApiDateConverter implements JsonConverter<DateTime?, String?> {
  const NullableApiDateConverter();

  @override
  DateTime? fromJson(String? json) =>
      json == null || json.isEmpty ? null : DateTime.parse(json);

  @override
  String? toJson(DateTime? date) => date == null ? null : formatApiDate(date);
}

class GpaConverter implements JsonConverter<double?, Object?> {
  const GpaConverter();

  @override
  double? fromJson(Object? json) {
    if (json == null) return null;
    if (json is num) return json.toDouble();
    return double.tryParse(json.toString());
  }

  @override
  Object? toJson(double? gpa) => gpa;
}

String formatApiDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
