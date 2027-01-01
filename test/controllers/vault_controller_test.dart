import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/controllers/vault_controller.dart';
import 'package:inkstryq/repositories/vault_repository.dart';
import 'package:inkstryq/services/api_service.dart';
import 'package:inkstryq/services/vault_api_service.dart';

Map<String, dynamic> _paper(int id, int year) => {
  'id': id,
  'resourceType': 'question_paper',
  'title': 'Paper $year',
  'fileName': 'paper-$year.pdf',
  'fileSizeBytes': 1200,
  'uploadedAt': '2026-12-01T12:00:00Z',
  'moderationState': 'Approved',
  'institutionId': 8,
  'academicProgramId': null,
  'courseCode': 'CSC1101',
  'courseTitle': 'Computer Science',
  'academicSession': null,
  'examYear': year,
  'category': null,
  'tags': <String>[],
  'rejectionReason': null,
};

Map<String, dynamic> _material(int id) => {
  'id': id,
  'resourceType': 'academic_material',
  'title': 'Global material $id',
  'fileName': 'material-$id.pdf',
  'fileSizeBytes': 100,
  'uploadedAt': '2026-12-02T12:00:00Z',
  'moderationState': 'Approved',
  'institutionId': null,
  'academicProgramId': null,
  'courseCode': null,
  'courseTitle': null,
  'academicSession': null,
  'examYear': null,
  'category': 'Book',
  'tags': <String>[],
  'rejectionReason': null,
};

http.Response _page(List<Map<String, dynamic>> items, int page, int total) =>
    http.Response(
      jsonEncode({
        'success': true,
        'data': {
          'items': items,
          'totalCount': total,
          'page': page,
          'pageSize': 20,
          'hasMore': (page + 1) * 20 < total,
        },
      }),
      200,
    );

void main() {
  test(
    'pagination reveals paper resources and year options after global materials',
    () async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.url.queryParameters['page'] == '0') {
          return _page(
            [
              _paper(1, 2010),
              ...List.generate(19, (index) => _material(index + 2)),
            ],
            0,
            22,
          );
        }
        return _page([_paper(21, 2011), _paper(22, 2020)], 1, 22);
      });
      final controller = VaultController(
        repository: VaultRepository(
          apiService: VaultApiService(apiService: ApiService(client: client)),
        ),
      );

      await controller.loadResources();
      expect(
        controller.resources.where((item) => item.isQuestionPaper),
        hasLength(1),
      );
      expect(controller.availableExamYears, [2010]);
      expect(controller.hasMore.value, isTrue);

      await controller.loadMore();
      expect(
        controller.resources.where((item) => item.isQuestionPaper),
        hasLength(3),
      );
      expect(controller.availableExamYears, [2020, 2011, 2010]);
      expect(controller.hasMore.value, isFalse);
      expect(requests.map((request) => request.url.queryParameters['page']), [
        '0',
        '1',
      ]);
    },
  );

  test('search query is retained across resource pages', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.queryParameters['page'] == '0') {
        return _page(
          [
            _paper(1, 2010),
            ...List.generate(19, (index) => _material(index + 2)),
          ],
          0,
          22,
        );
      }
      return _page([_paper(21, 2011), _paper(22, 2020)], 1, 22);
    });
    final controller = VaultController(
      repository: VaultRepository(
        apiService: VaultApiService(apiService: ApiService(client: client)),
      ),
    );

    await controller.loadResources(search: 'CSC1101');
    await controller.loadMore();

    expect(requests.map((request) => request.url.queryParameters['search']), [
      'CSC1101',
      'CSC1101',
    ]);
    expect(requests.map((request) => request.url.queryParameters['page']), [
      '0',
      '1',
    ]);
  });

  test('empty and failed responses leave explicit controller state', () async {
    var fail = false;
    final client = MockClient((_) async {
      if (fail) {
        return http.Response(
          jsonEncode({
            'success': false,
            'message': 'Vault storage is unavailable.',
          }),
          502,
        );
      }
      return _page(const [], 0, 0);
    });
    final controller = VaultController(
      repository: VaultRepository(
        apiService: VaultApiService(apiService: ApiService(client: client)),
      ),
    );

    await controller.loadResources();
    expect(controller.resources, isEmpty);
    expect(controller.hasMore.value, isFalse);
    expect(controller.error.value, isEmpty);

    fail = true;
    await controller.loadResources();
    expect(controller.resources, isEmpty);
    expect(controller.error.value, contains('Vault storage is unavailable.'));
  });

  test('a stale response cannot replace a newer filter result', () async {
    final first = Completer<http.Response>();
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      if (calls == 1) return first.future;
      return _page([_paper(2, 2020)], 0, 1);
    });
    final controller = VaultController(
      repository: VaultRepository(
        apiService: VaultApiService(apiService: ApiService(client: client)),
      ),
    );

    final oldRequest = controller.loadResources(courseCode: 'OLD');
    await Future<void>.delayed(Duration.zero);
    await controller.loadResources(courseCode: 'CSC1101');
    first.complete(_page([_paper(1, 2010)], 0, 1));
    await oldRequest;

    expect(controller.resources.single.id, 2);
    expect(controller.isLoading.value, isFalse);
  });

  test(
    'year choices survive repeated year and course filter changes',
    () async {
      final requests = <http.Request>[];
      final controller = VaultController(
        repository: VaultRepository(
          apiService: VaultApiService(
            apiService: ApiService(
              client: MockClient((request) async {
                requests.add(request);
                final year = request.url.queryParameters['examYear'];
                final code = request.url.queryParameters['courseCode'];
                final items =
                    year == null
                        ? [_paper(code == 'CSC1201' ? 4 : 2, 2020)]
                        : [_paper(3, int.parse(year))];
                return _page(items, 0, items.length);
              }),
            ),
          ),
        ),
      );

      await controller.loadResources(courseCode: 'CSC1101');
      expect(controller.availableExamYears, [2020]);
      await controller.loadResources(courseCode: 'CSC1101', examYear: 2010);
      expect(controller.availableExamYears, [2020]);
      await controller.loadResources(courseCode: 'CSC1101', examYear: 2020);
      expect(controller.availableExamYears, [2020]);
      await controller.loadResources(courseCode: 'CSC1201');
      expect(controller.availableExamYears, [2020]);
      expect(requests.map((r) => r.url.queryParameters['courseCode']), [
        'CSC1101',
        'CSC1101',
        'CSC1101',
        'CSC1201',
      ]);
      expect(controller.isLoading.value, isFalse);
    },
  );
}
