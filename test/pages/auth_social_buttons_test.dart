import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:inkstryq/controllers/auth_controller.dart';
import 'package:inkstryq/pages/auth/login_screen.dart';
import 'package:inkstryq/pages/auth/signup_screen.dart';
import 'package:inkstryq/services/auth_service.dart';
import 'package:inkstryq/services/social_auth/social_auth_provider.dart';

class WidgetFakeGoogleProvider implements SocialAuthProviderAdapter {
  WidgetFakeGoogleProvider(this.action);

  final Future<SocialAuthCredential> Function() action;

  @override
  SocialAuthProvider get provider => SocialAuthProvider.google;

  @override
  Future<SocialAuthCredential> authenticate() => action();
}

class WidgetFakeAuthService extends AuthService {
  int socialCalls = 0;

  @override
  Future<Map<String, dynamic>> authenticateWithSocialProvider(
    SocialAuthCredential credential,
  ) async {
    socialCalls++;
    return {'success': true};
  }
}

const _credential = SocialAuthCredential(
  provider: SocialAuthProvider.google,
  idToken: 'google-id-token',
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  Future<WidgetFakeAuthService> mountScreen(
    WidgetTester tester,
    Widget screen, {
    Future<SocialAuthCredential> Function()? authenticate,
  }) async {
    final service = WidgetFakeAuthService();
    Get.put<AuthController>(
      AuthController(
        authService: service,
        socialAuthProvider: WidgetFakeGoogleProvider(
          authenticate ?? () async => _credential,
        ),
        postAuthPreloader: () async {},
        restoreSessionOnInit: false,
      ),
    );
    tester.view.physicalSize = const Size(640, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      GetMaterialApp(
        home: screen,
        getPages: [
          GetPage(
            name: '/feed',
            page: () => const Scaffold(body: Text('Authenticated feed')),
          ),
        ],
      ),
    );
    await tester.pump();
    return service;
  }

  testWidgets('login Google button completes authentication and navigates', (
    tester,
  ) async {
    final service = await mountScreen(tester, const LoginScreen());

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(service.socialCalls, 1);
    expect(find.text('Authenticated feed'), findsOneWidget);
  });

  testWidgets('signup Google button completes authentication and navigates', (
    tester,
  ) async {
    final service = await mountScreen(tester, const SignupScreen());

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(service.socialCalls, 1);
    expect(find.text('Authenticated feed'), findsOneWidget);
  });

  testWidgets('provider cancellation leaves the signup screen in place', (
    tester,
  ) async {
    final service = await mountScreen(
      tester,
      const SignupScreen(),
      authenticate: () async => throw const SocialAuthCancelledException(),
    );

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(service.socialCalls, 0);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Google sign-in failed'), findsNothing);
  });
}
