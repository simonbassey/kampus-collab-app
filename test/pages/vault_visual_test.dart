import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:inkstryq/pages/chat_ai/chat_ai_page.dart';
import 'package:inkstryq/pages/vault/vault_screens.dart';
import 'package:inkstryq/widgets/custom_bottom_navbar.dart';

Future<void> _verifyVaultNavigation(
  WidgetTester tester, {
  required String tab,
  required String destination,
}) async {
  await tester.pumpWidget(
    GetMaterialApp(
      getPages: [
        GetPage(name: '/vault', page: () => const VaultEntryScreen()),
        GetPage(
          name: '/feed',
          page: () => const Scaffold(body: Text('Home destination')),
        ),
        GetPage(
          name: '/inbox',
          page: () => const Scaffold(body: Text('Inbox destination')),
        ),
        GetPage(name: '/chat_ai', page: () => const ChatAIPage()),
      ],
      initialRoute: '/vault',
    ),
  );
  await tester.pumpAndSettle();

  await tester.tap(find.text(tab));
  await tester.pumpAndSettle();

  expect(find.text(destination), findsOneWidget);
}

void main() {
  setUp(() {
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Vault entry uses the light shell and shared navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: VaultEntryScreen()));
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, VaultColors.screen);
    expect(find.text('Welcome to you vault'), findsOneWidget);
    expect(find.byType(CustomBottomNavBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Inbox'), findsOneWidget);
    expect(find.text('Vault'), findsOneWidget);
    expect(find.text('Ask AI'), findsOneWidget);
    expect(find.text('Notification'), findsNothing);
    expect(find.byKey(const Key('bottom-nav-create-post')), findsNothing);
  });

  testWidgets('shared navigation shows create post only when enabled', (tester) async {
    await tester.pumpWidget(GetMaterialApp(home: Scaffold(bottomNavigationBar: CustomBottomNavBar(currentIndex: 0, showCreatePost: true, onTap: (_) {}))));
    expect(find.byKey(const Key('bottom-nav-create-post')), findsOneWidget);
    await tester.pumpWidget(GetMaterialApp(home: Scaffold(bottomNavigationBar: CustomBottomNavBar(currentIndex: 1, onTap: (_) {}))));
    expect(find.byKey(const Key('bottom-nav-create-post')), findsNothing);
  });

  testWidgets('Vault level landing uses the light shell and shared nav', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: VaultLevelScreen()));
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, VaultColors.screen);
    expect(find.text('Institution'), findsOneWidget);
    expect(
      find.text(
        'Add your institution and program details to your profile to browse past questions.',
      ),
      findsOneWidget,
    );
    expect(find.byType(CustomBottomNavBar), findsOneWidget);
  });

  testWidgets('Vault navigation opens Home', (tester) async {
    await _verifyVaultNavigation(
      tester,
      tab: 'Home',
      destination: 'Home destination',
    );
  });

  testWidgets('Vault navigation opens Inbox', (tester) async {
    await _verifyVaultNavigation(
      tester,
      tab: 'Inbox',
      destination: 'Inbox destination',
    );
  });

  testWidgets('Vault navigation opens Ask AI', (tester) async {
    await _verifyVaultNavigation(tester, tab: 'Ask AI', destination: 'AsqAI');
  });

  testWidgets('Ask AI navigation returns to Vault', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(name: '/chat_ai', page: () => const ChatAIPage()),
          GetPage(
            name: '/vault',
            page: () => const Scaffold(body: Text('Vault destination')),
          ),
        ],
        initialRoute: '/chat_ai',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vault'));
    await tester.pumpAndSettle();

    expect(find.text('Vault destination'), findsOneWidget);
  });

  testWidgets('AsqAI welcome has the requested branding and no hero bubble', (tester) async {
    await tester.pumpWidget(const GetMaterialApp(home: ChatAIPage()));
    await tester.pumpAndSettle();
    expect(find.text('AsqAI'), findsOneWidget);
    expect(find.text('Welcome to AsqAI!'), findsOneWidget);
    expect(find.text('Welcome to Chat AI!'), findsNothing);
    expect(find.text('Ask me any questions about campus life, study tips, or academic help.'), findsOneWidget);
    expect(find.text('Try a Sample Question'), findsOneWidget);
  });
}
