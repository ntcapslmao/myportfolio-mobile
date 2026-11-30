import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportfolio_mobile/models/education.dart';
import 'package:myportfolio_mobile/services/api_client.dart';

void main() {
  const baseUrl = 'http://localhost:8000';

  test('getEducations parses JSON list from /api/v1/education/', () async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.toString(), '$baseUrl/api/v1/education/');
      return http.Response(
        jsonEncode([
          {
            'id': 'edu-1',
            'institution': 'Universitas Indonesia',
            'degree': 'S1 Ilmu Komputer',
            'description': null,
            'started_at': '2025-08-01',
            'ended_at': null,
          },
        ]),
        200,
      );
    });

    final api = ApiClient(client: mockClient, baseUrl: baseUrl);
    final result = await api.getEducations();

    expect(result, hasLength(1));
    expect(result.first.id, 'edu-1');
    expect(result.first.institution, 'Universitas Indonesia');
    expect(result.first.description, '');
    expect(result.first.endedAt, isNull);
  });

  test('createEducation sends Token header and omits id in body', () async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.toString(), '$baseUrl/api/v1/education/');
      expect(request.headers['Authorization'], 'Token test-token');

      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body.containsKey('id'), isFalse);
      expect(body['institution'], 'Universitas Indonesia');
      expect(body['started_at'], '2025-08-01');

      return http.Response(
        jsonEncode({
          'id': 'edu-2',
          'institution': 'Universitas Indonesia',
          'degree': 'S1 Ilmu Komputer',
          'description': 'Fasilkom',
          'started_at': '2025-08-01',
          'ended_at': null,
        }),
        201,
      );
    });

    final api = ApiClient(client: mockClient, baseUrl: baseUrl);
    final created = await api.createEducation(
      const Education(
        id: 'ignored-id',
        institution: 'Universitas Indonesia',
        degree: 'S1 Ilmu Komputer',
        description: 'Fasilkom',
        startedAt: '2025-08-01',
      ),
      token: 'test-token',
    );

    expect(created.id, 'edu-2');
    expect(created.degree, 'S1 Ilmu Komputer');
  });

  test('getExperiences parses JSON list from /api/v1/experience/', () async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.toString(), '$baseUrl/api/v1/experience/');
      return http.Response(
        jsonEncode([
          {
            'id': 'exp-1',
            'title': 'Staff of Documentation',
            'organisation': 'BEM Fasilkom UI',
            'category': 'volunteer',
            'category_display': 'Volunteer',
            'description': 'Documented events',
            'thumbnail': null,
            'started_at': '2025-09-01T00:00:00Z',
            'ended_at': null,
          },
        ]),
        200,
      );
    });

    final api = ApiClient(client: mockClient, baseUrl: baseUrl);
    final result = await api.getExperiences();

    expect(result, hasLength(1));
    expect(result.first.title, 'Staff of Documentation');
    expect(result.first.categoryDisplay, 'Volunteer');
    expect(result.first.endedAt, isNull);
  });

  test(
    'getCreativeProjects parses nested items from /api/v1/portfolio/',
    () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), '$baseUrl/api/v1/portfolio/');
        return http.Response(
          jsonEncode([
            {
              'id': 'cp-1',
              'title': 'Dokumentasi CF18',
              'description': 'Event photography',
              'started_at': '2025-05-10',
              'ended_at': '2025-05-11',
              'items': [
                {
                  'id': 1,
                  'project': 'cp-1',
                  'title': 'Day 1',
                  'image_url': '/static/img/day1.jpg',
                  'video_embed_url': null,
                },
              ],
            },
          ]),
          200,
        );
      });

      final api = ApiClient(client: mockClient, baseUrl: baseUrl);
      final result = await api.getCreativeProjects();

      expect(result, hasLength(1));
      expect(result.first.title, 'Dokumentasi CF18');
      expect(result.first.items, hasLength(1));
      expect(result.first.items.first.id, 1);
      expect(result.first.items.first.title, 'Day 1');
    },
  );

  test('throws ApiException with status 401 on unauthorized POST', () async {
    final mockClient = MockClient((request) async {
      return http.Response('{"detail": "Invalid token."}', 401);
    });

    final api = ApiClient(client: mockClient, baseUrl: baseUrl);

    await expectLater(
      api.createEducation(
        const Education(
          institution: 'UI',
          degree: 'CS',
          startedAt: '2025-08-01',
        ),
        token: 'expired-token',
      ),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
      ),
    );
  });
}
