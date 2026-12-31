import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/controllers/vault_controller.dart';
import 'package:inkstryq/pages/vault/vault_screens.dart';
import 'package:inkstryq/repositories/vault_repository.dart';
import 'package:inkstryq/services/api_service.dart';
import 'package:inkstryq/services/vault_api_service.dart';

Map<String, dynamic> _resource(int id, int year) => {
  'id': id,
  'resourceType': 'question_paper',
  'title': 'CSC1101 past paper',
  'description': null,
  'fileName': 'csc1101-$year.pdf',
  'fileSizeBytes': 1200,
  'uploadedAt': '2026-12-01T12:00:00Z',
  'moderationState': 'Approved',
  'institutionId': 42,
  'academicProgramId': null,
  'courseCode': 'CSC1101',
  'courseTitle': 'Introduction to computer science',
  'academicSession': null,
  'examYear': year,
  'category': null,
  'tags': <String>[],
  'rejectionReason': null,
};

List<int> _registerVaultController({String? fileAccessExpiresAt}) {
  final fileAccessIds = <int>[];
  Get.put(
    VaultController(
      repository: VaultRepository(
        apiService: VaultApiService(
          apiService: ApiService(
            client: MockClient((request) async {
              if (request.url.path.endsWith('/file-access')) {
                final segments = request.url.path.split('/');
                fileAccessIds.add(int.parse(segments[segments.length - 2]));
                return http.Response(
                  jsonEncode({
                    'success': true,
                    'data': {
                      'url': 'https://storage.example/file.pdf',
                      'expiresAt':
                          fileAccessExpiresAt ??
                          DateTime.now()
                              .add(const Duration(hours: 1))
                              .toUtc()
                              .toIso8601String(),
                    },
                  }),
                  200,
                );
              }
              final items = [_resource(9, 2010), _resource(10, 2011)];
              final selectedYear = request.url.queryParameters['examYear'];
              final filtered =
                  selectedYear == null
                      ? items
                      : items
                          .where(
                            (item) =>
                                item['examYear'].toString() == selectedYear,
                          )
                          .toList();
              final id = request.url.path.split('/').last;
              if (request.url.path.endsWith('/9') ||
                  request.url.path.endsWith('/10')) {
                return http.Response(
                  jsonEncode({
                    'success': true,
                    'data': items.firstWhere(
                      (item) => item['id'].toString() == id,
                      orElse: () => items.first,
                    ),
                  }),
                  200,
                );
              }
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'items': filtered,
                    'totalCount': filtered.length,
                    'page': 0,
                    'pageSize': 20,
                    'hasMore': false,
                  },
                }),
                200,
              );
            }),
          ),
        ),
      ),
    ),
  );
  return fileAccessIds;
}

void main() {
  testWidgets('Vault entry shows verified choices', (tester) async {
    await tester.pumpWidget(const GetMaterialApp(home: VaultEntryScreen()));

    expect(find.text('Welcome to you vault'), findsOneWidget);
    expect(find.text('Books'), findsOneWidget);
    expect(find.text('Past questions'), findsOneWidget);
  });

  testWidgets('Vault level and course screens render verified lists', (
    tester,
  ) async {
    final fileAccessIds = _registerVaultController();
    addTearDown(Get.reset);
    await tester.binding.setSurfaceSize(const Size(375, 812));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(name: '/vault', page: () => const VaultEntryScreen()),
          GetPage(name: '/vault/levels', page: () => const VaultLevelScreen()),
          GetPage(
            name: '/vault/courses',
            page: () => const VaultCourseScreen(),
          ),
          GetPage(
            name: '/vault/past-questions',
            page: () => const VaultPastQuestionsScreen(),
          ),
          GetPage(
            name: '/vault/preview',
            page: () => const VaultPdfPreviewScreen(),
          ),
        ],
        initialRoute: '/vault',
      ),
    );

    await tester.tap(find.text('Past questions'));
    await tester.pumpAndSettle();
    expect(find.text('UNICROSS'), findsOneWidget);
    expect(find.text('100 Level'), findsOneWidget);
    expect(find.text('400 Level'), findsOneWidget);

    await tester.tap(find.text('100 Level'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    expect(find.text('CSC1101'), findsWidgets);

    await tester.tap(find.text('CSC1101').first);
    await tester.pumpAndSettle();
    expect(find.text('CSC1101 - 2010'), findsOneWidget);
    expect(find.text('CSC1101 - 2011'), findsOneWidget);

    await tester.tap(find.text('All years'));
    await tester.pumpAndSettle();
    expect(find.text('2010'), findsWidgets);
    expect(find.text('2011'), findsWidgets);
    await tester.tap(find.text('2011').last);
    await tester.pumpAndSettle();
    expect(find.text('CSC1101 - 2011'), findsOneWidget);
    expect(find.text('CSC1101 - 2010'), findsNothing);

    await tester.tap(find.text('Open').first);
    await tester.pumpAndSettle();
    expect(find.text('Open PDF'), findsOneWidget);
    expect(fileAccessIds, [10]);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.text('CSC1101 - 2011'), findsOneWidget);
  });

  testWidgets('expired PDF access is refreshed before opening', (tester) async {
    await tester.binding.setSurfaceSize(const Size(375, 812));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final fileAccessIds = _registerVaultController(
      fileAccessExpiresAt: '2020-01-01T00:00:00Z',
    );
    addTearDown(Get.reset);
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(
            name: '/start',
            page:
                () => Scaffold(
                  body: TextButton(
                    onPressed:
                        () =>
                            Get.toNamed('/vault/preview', arguments: {'id': 9}),
                    child: const Text('Select resource'),
                  ),
                ),
          ),
          GetPage(
            name: '/vault/preview',
            page: () => const VaultPdfPreviewScreen(),
          ),
        ],
        initialRoute: '/start',
      ),
    );

    await tester.tap(find.text('Select resource'));
    await tester.pumpAndSettle();
    expect(fileAccessIds, [9]);
    await tester.tap(find.text('Open PDF'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(fileAccessIds.length, greaterThanOrEqualTo(2));
  });
}
