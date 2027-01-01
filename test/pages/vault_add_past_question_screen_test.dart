import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:inkstryq/pages/vault/vault_add_past_question_screen.dart';

void main() {
  testWidgets('add form validates step one and selects a PDF in step two', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(375, 812));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(Get.reset);
    var selectedFileName = 'not-a-pdf.txt';

    await tester.pumpWidget(
      GetMaterialApp(
        home: VaultAddPastQuestionScreen(
          pdfPicker: () async => _TestPdf(selectedFileName),
        ),
      ),
    );

    final continueButton = find.byKey(const Key('vault-add-continue'));
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('vault-add-school')), '   ');
    await tester.enterText(
      find.byKey(const Key('vault-add-department')),
      'Computer science',
    );
    await tester.enterText(
      find.byKey(const Key('vault-add-course-title')),
      'Introduction to computer science',
    );
    await tester.enterText(
      find.byKey(const Key('vault-add-course-code')),
      'CSC1101',
    );
    await tester.pump();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('vault-add-school')),
      'University of Cross River State',
    );
    await tester.pump();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('vault-add-semester')), findsOneWidget);
    expect(find.text('Select level'), findsOneWidget);
    final uploadButton = find.byKey(const Key('vault-add-upload'));
    expect(tester.widget<FilledButton>(uploadButton).onPressed, isNull);

    await _selectDropdown(tester, 'vault-add-semester', '2nd semester');
    await _selectDropdown(tester, 'vault-add-level', '600 Level');
    await _selectDropdown(tester, 'vault-add-year', '2015');
    await tester.tap(find.byKey(const Key('vault-add-select-pdf')));
    await tester.pumpAndSettle();
    expect(find.text('Choose a PDF file.'), findsOneWidget);
    expect(tester.widget<FilledButton>(uploadButton).onPressed, isNull);

    selectedFileName = 'csc1101.pdf';
    await tester.tap(find.byKey(const Key('vault-add-select-pdf')));
    await tester.pumpAndSettle();

    expect(find.text('csc1101.pdf'), findsOneWidget);
    expect(tester.widget<FilledButton>(uploadButton).onPressed, isNotNull);
    await tester.tap(uploadButton);
    await tester.pump();

    expect(find.textContaining('Your file was not submitted.'), findsOneWidget);
    expect(find.text('Past question successfully added'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('add form uses school and department route arguments', (
    tester,
  ) async {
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
                        () => Get.toNamed(
                          '/vault/add-past-question',
                          arguments: {
                            'schoolName': 'University of Cross River State',
                            'department': 'Computer science',
                          },
                        ),
                    child: const Text('Add question'),
                  ),
                ),
          ),
          GetPage(
            name: '/vault/add-past-question',
            page: () => const VaultAddPastQuestionScreen(),
          ),
        ],
        initialRoute: '/start',
      ),
    );

    await tester.tap(find.text('Add question'));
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
}

Future<void> _selectDropdown(
  WidgetTester tester,
  String key,
  String option,
) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

base class _TestPdf extends PlatformFile {
  _TestPdf(this.name);

  @override
  final String name;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
