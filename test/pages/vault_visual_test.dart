import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:inkstryq/pages/vault/vault_screens.dart';

Future<void> _captureVaultScreen(
  WidgetTester tester,
  Widget screen,
  String goldenName,
) async {
  await tester.binding.setSurfaceSize(const Size(375, 812));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(GetMaterialApp(home: screen));
  await tester.pumpAndSettle();

  await expectLater(
    find.byType(Scaffold),
    matchesGoldenFile('../../design-references/vault/$goldenName.png'),
  );
}

void main() {
  testWidgets('Vault entry visual golden', (tester) async {
    await _captureVaultScreen(
      tester,
      const VaultEntryScreen(),
      'flutter-vault-entry-golden',
    );
  });

  testWidgets('Vault level overview visual golden', (tester) async {
    await _captureVaultScreen(
      tester,
      const VaultLevelScreen(),
      'flutter-vault-levels-golden',
    );
  });

  testWidgets('Vault course list visual golden', (tester) async {
    await _captureVaultScreen(
      tester,
      const VaultCourseScreen(),
      'flutter-vault-courses-golden',
    );
  });

  testWidgets('Vault past questions visual golden', (tester) async {
    await _captureVaultScreen(
      tester,
      const VaultPastQuestionsScreen(),
      'flutter-vault-past-questions-golden',
    );
  });

  testWidgets('Vault PDF preview visual golden', (tester) async {
    await _captureVaultScreen(
      tester,
      const VaultPdfPreviewScreen(),
      'flutter-vault-preview-golden',
    );
  });
}
