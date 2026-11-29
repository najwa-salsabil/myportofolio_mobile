import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/education.dart';

void main() {
  group('Education', () {
    test('fromJson membaca snake_case, tanggal, dan IPK berupa string', () {
      final education = Education.fromJson(<String, dynamic>{
        'id': 'edu-1',
        'institution': 'Universitas Indonesia',
        'degree': 'S1',
        'field_of_study': 'Sistem Informasi',
        'start_date': '2025-08-18',
        'end_date': null,
        'gpa': '3.75',
        'description': null,
      });

      expect(education.id, 'edu-1');
      expect(education.fieldOfStudy, 'Sistem Informasi');
      expect(education.startDate, DateTime(2025, 8, 18));
      expect(education.isOngoing, isTrue);
      expect(education.gpa, 3.75);
      expect(education.description, '');
    });

    test('fromJson menerima IPK berupa angka', () {
      final education = Education.fromJson(<String, dynamic>{
        'institution': 'SMA Contoh',
        'degree': 'SMA/SMK',
        'field_of_study': 'IPA',
        'start_date': '2022-07-01',
        'end_date': '2025-06-01',
        'gpa': 3.9,
      });

      expect(education.gpa, 3.9);
      expect(education.endDate, DateTime(2025, 6, 1));
    });

    test('toJson tidak menyertakan id dan memformat tanggal', () {
      final education = Education(
        id: 'edu-1',
        institution: 'Universitas Indonesia',
        degree: 'S1',
        fieldOfStudy: 'Sistem Informasi',
        startDate: DateTime(2025, 8, 18),
      );

      final json = education.toJson();

      expect(json.containsKey('id'), isFalse);
      expect(json['field_of_study'], 'Sistem Informasi');
      expect(json['start_date'], '2025-08-18');
      expect(json['end_date'], isNull);
      expect(json['gpa'], isNull);
    });
  });
}
