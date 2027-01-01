import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:inkstryq/bindings/app_binding.dart';
import 'package:inkstryq/controllers/auth_controller.dart';
import 'package:inkstryq/controllers/people_controller.dart';
import 'package:inkstryq/repositories/people_repository.dart';
import 'package:inkstryq/services/people_api_service.dart';
import 'package:inkstryq/widgets/custom_bottom_navbar.dart';

void main() {
  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUp(() {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (call) async => null);
  });

  tearDown(() {
    Get.reset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  test('AppBinding initializes the People Discovery dependency chain', () async {
    AppBinding().dependencies();
    await Get.find<AuthController>().checkAuthStatus();
    expect(Get.isRegistered<PeopleApiService>(), isTrue);
    expect(Get.isRegistered<PeopleRepository>(), isTrue);
    expect(Get.find<PeopleRepository>(), isA<PeopleRepository>());
    expect(Get.find<PeopleController>(), isA<PeopleController>());
  });

  testWidgets('bottom navigation uses the AsqAI label', (tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(
        home: Scaffold(
          bottomNavigationBar: CustomBottomNavBar(
            currentIndex: 0,
            onTap: _ignoreTap,
          ),
        ),
      ),
    );

    expect(find.text('AsqAI'), findsOneWidget);
    expect(find.text('Ask AI'), findsNothing);
  });
}

void _ignoreTap(int _) {}
