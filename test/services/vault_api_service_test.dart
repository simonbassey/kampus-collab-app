import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/models/vault_resource_model.dart';
import 'package:inkstryq/services/api_service.dart';
import 'package:inkstryq/services/vault_api_service.dart';

Map<String, dynamic> resourceJson({int id = 9}) => {
  'id': id,
  'resourceType': 'question_paper',
  'title': 'CSC1101 past paper',
  'description': null,
  'fileName': 'csc1101-2024.pdf',
  'fileSizeBytes': 1234,
  'uploadedAt': '2026-12-01T12:00:00Z',
  'moderationState': 'Approved',
  'institutionId': 42,
  'academicProgramId': 7,
  'courseCode': 'CSC1101',
  'courseTitle': 'Introduction to Computer Science',
  'academicSession': '2024/25',
  'examYear': 2024,
  'category': null,
  'tags': <String>[],
  'rejectionReason': null,
};

void main() {
  test(
    'lists resources through the ApiResponse envelope with query filters',
    () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Vault resources retrieved.',
            'data': {
              'items': [resourceJson()],
              'totalCount': 21,
              'page': 1,
              'pageSize': 20,
              'hasMore': true,
            },
          }),
          200,
        );
      });
      final service = VaultApiService(apiService: ApiService(client: client));

      final page = await service.listResources(
        courseCode: 'CSC1101',
        examYear: 2024,
        page: 1,
        pageSize: 20,
      );

      expect(captured.url.path, '/api/vault/resources');
      expect(captured.url.queryParameters, {
        'courseCode': 'CSC1101',
        'examYear': '2024',
        'page': '1',
        'pageSize': '20',
      });
      expect(page.items.single.id, 9);
      expect(page.items.single.isQuestionPaper, isTrue);
      expect(page.items.single.institutionId, 42);
      expect(page.hasMore, isTrue);
      expect(page.totalCount, 21);
    },
  );

  test(
    'gets detail and file access only from their declared endpoints',
    () async {
      final paths = <String>[];
      final client = MockClient((request) async {
        paths.add(request.url.path);
        if (request.url.path.endsWith('/file-access')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'url': 'https://storage.example/signed/file?token=temporary',
                'expiresAt': '2026-12-31T12:05:00Z',
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({'success': true, 'data': resourceJson()}),
          200,
        );
      });
      final service = VaultApiService(apiService: ApiService(client: client));

      final resource = await service.getResource(9);
      final access = await service.getFileAccess(9);

      expect(resource, isA<VaultResourceModel>());
      expect(access.url.host, 'storage.example');
      expect(paths, [
        '/api/vault/resources/9',
        '/api/vault/resources/9/file-access',
      ]);
    },
  );

  test('surfaces backend error message and status', () async {
    final service = VaultApiService(
      apiService: ApiService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'success': false,
              'message': 'Vault resource not found.',
            }),
            404,
          ),
        ),
      ),
    );

    await expectLater(
      service.getResource(999),
      throwsA(
        isA<VaultApiException>()
            .having((error) => error.statusCode, 'statusCode', 404)
            .having(
              (error) => error.message,
              'message',
              'Vault resource not found.',
            ),
      ),
    );
  });

  test('rejects an invalid success envelope', () async {
    final service = VaultApiService(
      apiService: ApiService(
        client: MockClient((_) async => http.Response('{}', 200)),
      ),
    );
    await expectLater(service.getResource(9), throwsFormatException);
  });
}
