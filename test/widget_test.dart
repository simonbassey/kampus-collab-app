import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:inkstryq/controllers/auth_controller.dart';
import 'package:inkstryq/pages/auth/create_account_flow/create_account_otp_screen.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    Get.put(AuthController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('OTP entry shows six boxes and resend is immediately available', (
    tester,
  ) async {
    await tester.pumpWidget(
      const GetMaterialApp(home: CreateAccountOtpScreen()),
    );
    await tester.pump();

    expect(find.text('Resend code'), findsOneWidget);
    expect(find.text('Code is valid for 1 hour.'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Row && widget.children.length == 6,
      ),
      findsOneWidget,
    );

    final entry = tester.widget<TextField>(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '1-2a34');
    await tester.pump();

    expect(entry.controller!.text, '1234');
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(entry.controller!.text, '123');
  });
}
