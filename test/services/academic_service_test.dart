import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/services/academic_service.dart';

void main() {
  test(
    'loads institutions and cascaded catalog entries from their API routes',
    () async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        switch (request.url.path) {
          case '/api/institutions':
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  {
                    'id': 1,
                    'name': 'University of Calabar',
                    'acronym': 'UNICAL',
                    'location': 'Calabar, Cross River State',
                    'institutionType': 'Federal University',
                    'domain': 'unical.edu.ng',
                    'collegeType': 'University',
                    'verificationStatus': 'Verified',
                    'accountStatus': 'Active',
                    'createdAt': '2026-01-01T00:00:00Z',
                    'contactCount': 0,
                    'facultyCount': 1,
                  },
                ],
              }),
              200,
            );
          case '/api/institutions/1/faculties':
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  {'id': 2, 'name': 'Faculty of Science', 'institutionId': 1},
                ],
              }),
              200,
            );
          case '/api/programs/programs/institution/1/faculty/2':
            return http.Response(
              jsonEncode([
                {
                  'id': 3,
                  'name': 'Computer Science',
                  'duration': '4 years',
                  'facultyId': 2,
                  'isActive': true,
                  'createdAt': '2026-01-01T00:00:00Z',
                },
              ]),
              200,
            );
          default:
            return http.Response('Unexpected path ${request.url.path}', 404);
        }
      });
      final service = AcademicService(
        client: client,
        tokenProvider: () async => 'test-token',
      );

      final institutions = await service.getInstitutions();
      final faculties = await service.getFacultiesByInstitution(1);
      final programs = await service.getProgramsByInstitutionAndFaculty(1, 2);

      expect(institutions.single.name, 'University of Calabar');
      expect(institutions.single.acronym, 'UNICAL');
      expect(institutions.single.location, 'Calabar, Cross River State');
      expect(institutions.single.displayName, 'University of Calabar (UNICAL)');
      expect(faculties.single.institutionId, 1);
      expect(programs.single.facultyId, 2);
      expect(requests.map((request) => request.url.path), [
        '/api/institutions',
        '/api/institutions/1/faculties',
        '/api/programs/programs/institution/1/faculty/2',
      ]);
      expect(
        requests.every(
          (request) => request.headers['authorization'] == 'Bearer test-token',
        ),
        isTrue,
      );
    },
  );
}
