import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:inkstryq/models/faculty_model.dart';
import 'package:inkstryq/models/institution_model.dart';
import 'package:inkstryq/models/program_model.dart';
import 'package:inkstryq/models/student_profile_model.dart';
import 'package:inkstryq/pages/profile/edit_student_details_page.dart';
import 'package:inkstryq/services/academic_service.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(Get.reset);

  testWidgets('empty institution state retries and enables the dropdown', (
    tester,
  ) async {
    final catalog = _FakeAcademicCatalog()..institutions = [];
    await _pumpScreen(tester, catalog);

    expect(find.text('No institutions found.'), findsOneWidget);
    expect(find.text('Select an institution first.'), findsOneWidget);
    expect(_dropdown<InstitutionModel>(tester).onChanged, isNull);
    expect(
      tester.getTopLeft(find.text('Select an institution first.')).dy,
      greaterThan(
        tester
                .getBottomLeft(
                  find.byType(DropdownButtonFormField<InstitutionModel>),
                )
                .dy -
            1,
      ),
    );

    catalog.institutions = [_institution(1, 'University of Calabar (UNICAL)')];
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('No institutions found.'), findsNothing);
    expect(_dropdown<InstitutionModel>(tester).onChanged, isNotNull);
    expect(_dropdown<FacultyModel>(tester).onChanged, isNull);
  });

  testWidgets('faculty error shows a working retry and dependent field hints', (
    tester,
  ) async {
    final catalog = _FakeAcademicCatalog()..failNextFacultyLoad = true;
    await _pumpScreen(tester, catalog);

    final institutionField = _dropdown<InstitutionModel>(tester);
    await _choose(
      tester,
      find.byWidget(institutionField),
      'University of Calabar (UNICAL)',
    );
    expect(find.text('catalog offline'), findsOneWidget);
    expect(_dropdown<FacultyModel>(tester).onChanged, isNull);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('catalog offline'), findsNothing);
    expect(find.text('Select a faculty first.'), findsOneWidget);

    final facultyField = _dropdown<FacultyModel>(tester);
    expect(
      tester.getTopLeft(find.text('Select a faculty first.')).dy,
      greaterThan(tester.getBottomLeft(find.byWidget(facultyField)).dy - 1),
    );
    expect(_dropdown<ProgramModel>(tester).onChanged, isNull);
  });

  testWidgets(
    'department errors can be retried without enabling an empty field',
    (tester) async {
      final catalog = _FakeAcademicCatalog()..failNextProgramLoad = true;
      await _pumpScreen(tester, catalog);

      await _choose(
        tester,
        find.byType(DropdownButtonFormField<InstitutionModel>),
        'University of Calabar (UNICAL)',
      );
      await _choose(
        tester,
        find.byType(DropdownButtonFormField<FacultyModel>),
        'Faculty of Science',
      );
      expect(find.text('catalog offline'), findsOneWidget);
      expect(_dropdown<ProgramModel>(tester).onChanged, isNull);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('catalog offline'), findsNothing);
      expect(_dropdown<ProgramModel>(tester).onChanged, isNotNull);
    },
  );

  testWidgets(
    'changing parents clears dependent selections and saving uses selected ids',
    (tester) async {
      final catalog = _FakeAcademicCatalog();
      Map<String, Object?>? saved;
      await _pumpScreen(
        tester,
        catalog,
        save: ({
          required institutionId,
          required departmentOrProgramId,
          required facultyOrDisciplineId,
          required yearOfStudy,
          required institutionName,
          required facultyName,
          required departmentOrProgramName,
        }) async {
          saved = {
            'institutionId': institutionId,
            'departmentOrProgramId': departmentOrProgramId,
            'facultyOrDisciplineId': facultyOrDisciplineId,
            'institutionName': institutionName,
            'facultyName': facultyName,
            'departmentOrProgramName': departmentOrProgramName,
          };
          return true;
        },
      );

      await _choose(
        tester,
        find.byType(DropdownButtonFormField<InstitutionModel>),
        'University of Calabar (UNICAL)',
      );
      await _choose(
        tester,
        find.byType(DropdownButtonFormField<FacultyModel>),
        'Faculty of Science',
      );
      await _choose(
        tester,
        find.byType(DropdownButtonFormField<ProgramModel>),
        'Computer Science',
      );
      expect(find.text('Computer Science'), findsOneWidget);

      await _choose(
        tester,
        find.byType(DropdownButtonFormField<FacultyModel>),
        'Faculty of Engineering',
      );
      expect(find.text('Computer Science'), findsNothing);
      await _choose(
        tester,
        find.byType(DropdownButtonFormField<ProgramModel>),
        'Civil Engineering',
      );

      await _choose(
        tester,
        find.byType(DropdownButtonFormField<InstitutionModel>),
        'University of Lagos (UNILAG)',
      );
      expect(find.text('Faculty of Engineering'), findsNothing);
      expect(find.text('Civil Engineering'), findsNothing);
      await _choose(
        tester,
        find.byType(DropdownButtonFormField<FacultyModel>),
        'Faculty of Science',
      );
      await _choose(
        tester,
        find.byType(DropdownButtonFormField<ProgramModel>),
        'Mathematics',
      );

      await tester.ensureVisible(find.text('Save student details'));
      await tester.tap(find.text('Save student details'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(saved, {
        'institutionId': 2,
        'departmentOrProgramId': 22,
        'facultyOrDisciplineId': 12,
        'institutionName': 'University of Lagos (UNILAG)',
        'facultyName': 'Faculty of Science',
        'departmentOrProgramName': 'Mathematics',
      });
    },
  );
}

Future<void> _pumpScreen(
  WidgetTester tester,
  _FakeAcademicCatalog catalog, {
  StudentDetailsSaver? save,
}) async {
  await tester.pumpWidget(
    GetMaterialApp(
      home: EditStudentDetailsPage(
        academicDataSource: catalog,
        initialProfile: StudentProfileModel(),
        saveDetails: save ?? _successfulSave,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<bool> _successfulSave({
  required int institutionId,
  required int departmentOrProgramId,
  required int facultyOrDisciplineId,
  required int yearOfStudy,
  required String institutionName,
  required String facultyName,
  required String departmentOrProgramName,
}) async => true;

Future<void> _choose(WidgetTester tester, Finder field, String choice) async {
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(find.text(choice).last);
  await tester.pumpAndSettle();
}

DropdownButtonFormField<T> _dropdown<T>(WidgetTester tester) =>
    tester.widget<DropdownButtonFormField<T>>(
      find.byType(DropdownButtonFormField<T>),
    );

InstitutionModel _institution(int id, String name) => InstitutionModel(
  id: id,
  name: name,
  domain: 'example.edu.ng',
  collegeType: 'University',
  verificationStatus: 'Verified',
  accountStatus: 'Active',
  createdAt: '2026-01-01T00:00:00Z',
  contactCount: 0,
  facultyCount: 2,
);

class _FakeAcademicCatalog implements AcademicCatalogDataSource {
  List<InstitutionModel> institutions = [
    _institution(1, 'University of Calabar (UNICAL)'),
    _institution(2, 'University of Lagos (UNILAG)'),
  ];
  bool failNextFacultyLoad = false;
  bool failNextProgramLoad = false;

  final Map<int, List<FacultyModel>> faculties = {
    1: [
      FacultyModel(id: 11, name: 'Faculty of Science', institutionId: 1),
      FacultyModel(id: 13, name: 'Faculty of Engineering', institutionId: 1),
    ],
    2: [FacultyModel(id: 12, name: 'Faculty of Science', institutionId: 2)],
  };
  final Map<int, List<ProgramModel>> programs = {
    11: [_program(111, 'Computer Science', 11)],
    12: [_program(22, 'Mathematics', 12)],
    13: [_program(131, 'Civil Engineering', 13)],
  };

  @override
  Future<List<InstitutionModel>> getInstitutions() async => institutions;

  @override
  Future<List<FacultyModel>> getFacultiesByInstitution(
    int institutionId,
  ) async {
    if (failNextFacultyLoad) {
      failNextFacultyLoad = false;
      throw Exception('catalog offline');
    }
    return faculties[institutionId] ?? [];
  }

  @override
  Future<List<ProgramModel>> getProgramsByInstitutionAndFaculty(
    int institutionId,
    int facultyId,
  ) async {
    if (failNextProgramLoad) {
      failNextProgramLoad = false;
      throw Exception('catalog offline');
    }
    return programs[facultyId] ?? [];
  }
}

ProgramModel _program(int id, String name, int facultyId) => ProgramModel(
  id: id,
  name: name,
  duration: '4 years',
  facultyId: facultyId,
  isActive: true,
  createdAt: '2026-01-01T00:00:00Z',
);
