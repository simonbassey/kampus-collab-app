import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/controllers/vault_controller.dart';
import 'package:inkstryq/models/faculty_model.dart';
import 'package:inkstryq/models/institution_model.dart';
import 'package:inkstryq/models/program_model.dart';
import 'package:inkstryq/models/student_profile_model.dart';
import 'package:inkstryq/pages/vault/vault_add_past_question_screen.dart';
import 'package:inkstryq/pages/vault/vault_screens.dart';
import 'package:inkstryq/repositories/vault_repository.dart';
import 'package:inkstryq/services/academic_service.dart';
import 'package:inkstryq/services/api_service.dart';
import 'package:inkstryq/services/vault_api_service.dart';
import 'package:inkstryq/widgets/custom_bottom_navbar.dart';

Map<String, dynamic> _resource(
  int id,
  int year, {
  String courseCode = 'CSC1101',
  String courseTitle = 'Introduction to computer science',
}) => {
  'id': id,
  'resourceType': 'question_paper',
  'title': 'CSC1101 past paper',
  'description': null,
  'fileName': 'csc1101-$year.pdf',
  'fileSizeBytes': 1200,
  'uploadedAt': '2026-12-01T12:00:00Z',
  'moderationState': 'Approved',
  'institutionId': 42,
  'academicProgramId': 5,
  'courseCode': courseCode,
  'courseTitle': courseTitle,
  'academicSession': null,
  'examYear': year,
  'category': null,
  'tags': <String>[],
  'rejectionReason': null,
};

List<int> _registerVaultController({
  String? fileAccessExpiresAt,
  List<Map<String, String>>? resourceQueries,
  bool includeAcademicMaterial = false,
}) {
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
              final items = [
                _resource(9, 2010),
                _resource(10, 2011),
                _resource(
                  11,
                  2012,
                  courseCode: 'CSC1201',
                  courseTitle: 'Introduction to information systems',
                ),
                if (includeAcademicMaterial)
                  {
                    ..._resource(12, 2013),
                    'resourceType': 'academic_material',
                    'title': 'CSC1101 course material',
                  },
              ];
              final resourceId = int.tryParse(request.url.pathSegments.last);
              final matchingDetails =
                  items.where((item) => item['id'] == resourceId).toList();
              if (matchingDetails.isNotEmpty) {
                return http.Response(
                  jsonEncode({'success': true, 'data': matchingDetails.single}),
                  200,
                );
              }
              resourceQueries?.add(
                Map<String, String>.from(request.url.queryParameters),
              );
              final selectedYear = request.url.queryParameters['examYear'];
              final selectedCourseCode =
                  request.url.queryParameters['courseCode'];
              final selectedProgram =
                  request.url.queryParameters['programmeId'];
              final filtered =
                  selectedYear == null
                      ? items
                      : items
                          .where(
                            (item) =>
                                item['examYear'].toString() == selectedYear,
                          )
                          .toList();
              final filteredByCourse =
                  selectedCourseCode == null
                      ? filtered
                      : filtered
                          .where(
                            (item) => item['courseCode'] == selectedCourseCode,
                          )
                          .toList();
              final filteredByProgram =
                  selectedProgram == null
                      ? filteredByCourse
                      : filteredByCourse
                          .where(
                            (item) =>
                                item['academicProgramId'].toString() ==
                                selectedProgram,
                          )
                          .toList();
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'items': filteredByProgram,
                    'totalCount': filteredByProgram.length,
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
    final catalog = _FakeAcademicCatalog();
    final profile = _profile();
    final resourceQueries = <Map<String, String>>[];
    final fileAccessIds = _registerVaultController(
      resourceQueries: resourceQueries,
    );
    addTearDown(Get.reset);
    await tester.binding.setSurfaceSize(const Size(375, 812));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(name: '/vault', page: () => const VaultEntryScreen()),
          GetPage(
            name: '/vault/levels',
            page:
                () => VaultLevelScreen(
                  academicCatalog: catalog,
                  initialProfile: profile,
                ),
          ),
          GetPage(
            name: '/vault/downloads',
            page: () => const VaultDownloadsScreen(),
          ),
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
    expect(
      find.text(
        'Courses are shown for this program. Vault does not currently filter by level or semester.',
      ),
      findsOneWidget,
    );
    expect(resourceQueries, isNotEmpty);
    expect(resourceQueries.last['programmeId'], '5');
    expect(resourceQueries.last.containsKey('academicSession'), isFalse);
    expect(resourceQueries.last.containsKey('level'), isFalse);
    expect(resourceQueries.last.containsKey('semester'), isFalse);

    final queryCountBeforeLevelChange = resourceQueries.length;
    await tester.tap(find.text('100 Level').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('200 Level').last);
    await tester.pumpAndSettle();
    expect(find.text('200 Level'), findsOneWidget);
    expect(resourceQueries, hasLength(queryCountBeforeLevelChange));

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
    expect(find.text('CSC1101'), findsOneWidget);
    expect(find.text('2011'), findsOneWidget);
    expect(fileAccessIds, [10]);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.text('CSC1101 - 2011'), findsOneWidget);

    await tester.tap(find.text('CSC1101').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('CSC1201').last);
    await tester.pumpAndSettle();
    expect(find.text('CSC1201 - 2012'), findsOneWidget);
    expect(resourceQueries.last['programmeId'], '5');
    expect(resourceQueries.last['courseCode'], 'CSC1201');
  });

  testWidgets(
    'past-question search submits a query, filters result types, and opens a paper',
    (tester) async {
      final resourceQueries = <Map<String, String>>[];
      final fileAccessIds = _registerVaultController(
        resourceQueries: resourceQueries,
        includeAcademicMaterial: true,
      );
      addTearDown(Get.reset);
      await tester.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          getPages: [
            GetPage(
              name: '/vault/levels',
              page:
                  () => VaultLevelScreen(
                    academicCatalog: _FakeAcademicCatalog(),
                    initialProfile: _profile(),
                  ),
            ),
            GetPage(
              name: '/vault/search-past-questions',
              page: () => const VaultSearchPastQuestionsScreen(),
            ),
            GetPage(
              name: '/vault/preview',
              page: () => const VaultPdfPreviewScreen(),
            ),
            GetPage(name: '/vault', page: () => const VaultEntryScreen()),
          ],
          initialRoute: '/vault/levels',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('vault-search-past-questions')));
      await tester.pumpAndSettle();
      expect(resourceQueries, isEmpty);
      expect(find.byType(CustomBottomNavBar), findsOneWidget);
      expect(find.text('Notification'), findsNothing);

      final searchField = find.byKey(
        const Key('vault-past-question-search-field'),
      );
      await tester.enterText(searchField, '   ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(resourceQueries, isEmpty);

      await tester.enterText(searchField, '  CSC1101  ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(resourceQueries, hasLength(1));
      expect(resourceQueries.single['search'], 'CSC1101');
      expect(find.text('CSC1101 - 2010'), findsOneWidget);
      expect(find.text('CSC1101 course material'), findsNothing);

      await tester.tap(find.text('Open').first);
      await tester.pumpAndSettle();
      expect(fileAccessIds, [9]);
      expect(find.text('Open PDF'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vault'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to you vault'), findsOneWidget);
    },
  );

  testWidgets('department and semester selectors preserve supported filters', (
    tester,
  ) async {
    final resourceQueries = <Map<String, String>>[];
    _registerVaultController(resourceQueries: resourceQueries);
    addTearDown(Get.reset);
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(
            name: '/vault/levels',
            page:
                () => VaultLevelScreen(
                  academicCatalog: _FakeAcademicCatalog(),
                  initialProfile: _profile(selectedProgramId: null),
                ),
          ),
          GetPage(
            name: '/vault/courses',
            page: () => const VaultCourseScreen(),
          ),
        ],
        initialRoute: '/vault/levels',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Select department'), findsOneWidget);
    await tester.tap(find.text('Select department'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Computer science').last);
    await tester.pumpAndSettle();
    expect(find.text('100 Level'), findsOneWidget);

    await tester.tap(find.text('1st semester').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('2nd semester').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('100 Level'));
    await tester.pumpAndSettle();

    expect(find.text('2nd semester'), findsOneWidget);
    expect(find.text('CSC1101'), findsWidgets);
    expect(resourceQueries.last['programmeId'], '5');
    expect(resourceQueries.last.containsKey('academicSession'), isFalse);
    expect(resourceQueries.last.containsKey('level'), isFalse);
    expect(resourceQueries.last.containsKey('semester'), isFalse);
  });

  testWidgets('department overflow opens truthful Downloads screen', (
    tester,
  ) async {
    addTearDown(Get.reset);
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(name: '/vault/levels', page: () => const VaultLevelScreen()),
          GetPage(
            name: '/vault/downloads',
            page: () => const VaultDownloadsScreen(),
          ),
        ],
        initialRoute: '/vault/levels',
      ),
    );

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Downloads'));
    await tester.pumpAndSettle();

    expect(find.text('Select department'), findsOneWidget);
    expect(find.text('Downloads'), findsOneWidget);
    expect(find.text("Downloaded items can't be shown yet"), findsOneWidget);
    expect(
      find.text('Vault does not currently provide a downloaded-items list.'),
      findsOneWidget,
    );
    expect(find.byType(CustomBottomNavBar), findsOneWidget);
    expect(find.text('CSC1101 past paper'), findsNothing);
  });

  testWidgets('department overflow opens and prefills the add form', (
    tester,
  ) async {
    addTearDown(Get.reset);
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(
            name: '/vault/levels',
            page:
                () => VaultLevelScreen(
                  academicCatalog: _FakeAcademicCatalog(),
                  initialProfile: _profile(),
                ),
          ),
          GetPage(
            name: '/vault/add-past-question',
            page: () => const VaultAddPastQuestionScreen(),
          ),
        ],
        initialRoute: '/vault/levels',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add past questions'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('vault-add-school')))
          .controller
          ?.text,
      'University of Cross River State',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('vault-add-department')))
          .controller
          ?.text,
      'Computer science',
    );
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

StudentProfileModel _profile({int? selectedProgramId = 5}) =>
    StudentProfileModel(
      institutionId: 1,
      facultyId: 2,
      departmentOrProgramId: selectedProgramId,
    );

class _FakeAcademicCatalog implements AcademicCatalogDataSource {
  @override
  Future<List<InstitutionModel>> getInstitutions() async => [
    InstitutionModel(
      id: 1,
      name: 'University of Cross River State',
      domain: 'unicross.edu.ng',
      acronym: 'UNICROSS',
      collegeType: 'University',
      verificationStatus: 'Verified',
      accountStatus: 'Active',
      createdAt: '2026-01-01T00:00:00Z',
      contactCount: 0,
      facultyCount: 1,
    ),
  ];

  @override
  Future<List<FacultyModel>> getFacultiesByInstitution(
    int institutionId,
  ) async => [
    FacultyModel(id: 2, name: 'Faculty of Science', institutionId: 1),
  ];

  @override
  Future<List<ProgramModel>> getProgramsByInstitutionAndFaculty(
    int institutionId,
    int facultyId,
  ) async => [
    ProgramModel(
      id: 5,
      name: 'Computer science',
      duration: '4 years',
      facultyId: facultyId,
      isActive: true,
      createdAt: '2026-01-01T00:00:00Z',
    ),
    ProgramModel(
      id: 6,
      name: 'Mathematics',
      duration: '4 years',
      facultyId: facultyId,
      isActive: true,
      createdAt: '2026-01-01T00:00:00Z',
    ),
  ];
}
