import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:inkstryq/pages/vault/vault_screens.dart';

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

    expect(find.text('CSC1101'), findsWidgets);

    await tester.tap(find.text('CSC1101').first);
    await tester.pumpAndSettle();
    expect(find.text('CSC1101 - 2010'), findsOneWidget);

    await tester.tap(find.text('Open').first);
    await tester.pumpAndSettle();
    expect(find.text('CSC1101 - 2010'), findsOneWidget);
    expect(find.text('PAST QUESTIONS'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.text('CSC1101 - 2010'), findsOneWidget);
  });
}
