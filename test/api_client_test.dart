import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const baseUrl = 'http://test.local';

  final sampleJson = <String, dynamic>{
    'id': 'edu-1',
    'institution': 'Universitas Indonesia',
    'degree': 'S1',
    'field_of_study': 'Sistem Informasi',
    'start_date': '2025-08-18',
    'end_date': null,
    'gpa': '3.75',
    'description': '',
  };

  final newEducation = Education(
    institution: 'Universitas Indonesia',
    degree: 'S1',
    fieldOfStudy: 'Sistem Informasi',
    startDate: DateTime(2025, 8, 18),
  );

  group('ApiClient education', () {
    test(
      'getEducations memanggil endpoint publik dan mem-parsing daftar',
      () async {
        final client = MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.toString(), '$baseUrl/api/v1/education/');
          expect(request.headers.containsKey('Authorization'), isFalse);
          return http.Response(jsonEncode([sampleJson]), 200);
        });
        final api = ApiClient(client: client, baseUrl: baseUrl);

        final result = await api.getEducations();

        expect(result, hasLength(1));
        expect(result.first.institution, 'Universitas Indonesia');
        expect(result.first.gpa, 3.75);
        expect(result.first.isOngoing, isTrue);
      },
    );

    test('createEducation mengirim token dan tidak mengirim id', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(jsonEncode(sampleJson), 201);
      });
      final api = ApiClient(client: client, baseUrl: baseUrl);

      final created = await api.createEducation(newEducation, token: 'abc123');

      expect(captured.method, 'POST');
      expect(captured.headers['Authorization'], 'Token abc123');
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body.containsKey('id'), isFalse);
      expect(body['field_of_study'], 'Sistem Informasi');
      expect(body['start_date'], '2025-08-18');
      expect(created.id, 'edu-1');
    });

    test('respons non-2xx melempar ApiException dengan status code', () async {
      final client = MockClient(
        (_) async => http.Response('{"detail": "Invalid token."}', 401),
      );
      final api = ApiClient(client: client, baseUrl: baseUrl);

      await expectLater(
        api.createEducation(newEducation, token: 'expired'),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });
  });
}
