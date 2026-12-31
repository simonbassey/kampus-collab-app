import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:inkstryq/pages/inbox/inbox_screens.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Inbox list renders search, chats and overflow menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      const GetMaterialApp(home: InboxScreen()),
    );
    await tester.pump();

    expect(find.byKey(const Key('inbox-title')), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Precious Eyo'), findsWidgets);
    expect(find.text('Mary Okon'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('inbox-overflow')));
    await tester.pump();

    expect(find.text('Projects'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);

    await tester.tap(find.text('Projects'));
    await tester.pump();

    expect(find.text('Projects'), findsNothing);
  });

  testWidgets('Conversation opens, sends a message and toggles attachments', (
    tester,
  ) async {
    await tester.pumpWidget(
      const GetMaterialApp(home: ConversationScreen()),
    );
    await tester.pump();

    expect(find.text('@Precious_Eyo'), findsOneWidget);
    expect(find.text('Hello Isaiah'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('conversation-message')),
      'Available today',
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump();

    expect(find.text('Available today'), findsOneWidget);

    await tester.tap(find.byKey(const Key('conversation-add')));
    await tester.pump();

    expect(find.byIcon(Icons.description_outlined), findsOneWidget);
    expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
    expect(find.byIcon(Icons.photo_library_outlined), findsOneWidget);
  });
}
