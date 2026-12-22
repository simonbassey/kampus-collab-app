import 'package:flutter_test/flutter_test.dart';
import 'package:inkstryq/controllers/auth_controller.dart';
import 'package:inkstryq/services/auth_service.dart';
import 'package:inkstryq/services/social_auth/social_auth_provider.dart';

class FakeSocialProvider implements SocialAuthProviderAdapter {
  FakeSocialProvider(this.authenticateResult);

  final Future<SocialAuthCredential> Function() authenticateResult;

  @override
  SocialAuthProvider get provider => SocialAuthProvider.google;

  @override
  Future<SocialAuthCredential> authenticate() => authenticateResult();
}

class FakeAuthService extends AuthService {
  Map<String, dynamic> socialResult = {'success': true};
  Map<String, dynamic> passwordResult = {'success': true};
  SocialAuthCredential? receivedCredential;
  int passwordLoginCalls = 0;

  @override
  Future<Map<String, dynamic>> authenticateWithSocialProvider(
    SocialAuthCredential credential,
  ) async {
    receivedCredential = credential;
    return socialResult;
  }

  @override
  Future<Map<String, dynamic>> login(
    String emailOrPhone,
    String password,
  ) async {
    passwordLoginCalls++;
    return passwordResult;
  }
}

const _credential = SocialAuthCredential(
  provider: SocialAuthProvider.google,
  idToken: 'google-provider-token',
);

void main() {
  group('AuthController social authentication', () {
    test('exchanges Google credentials, authenticates and preloads', () async {
      final authService = FakeAuthService();
      var preloadCount = 0;
      final controller = AuthController(
        authService: authService,
        socialAuthProvider: FakeSocialProvider(() async => _credential),
        postAuthPreloader: () async {
          preloadCount++;
        },
        restoreSessionOnInit: false,
      );

      final result = await controller.signInWithGoogle();
      await Future<void>.delayed(Duration.zero);

      expect(result['success'], isTrue);
      expect(controller.isAuthenticated.value, isTrue);
      expect(controller.isLoggingIn.value, isFalse);
      expect(authService.receivedCredential, same(_credential));
      expect(preloadCount, 1);
    });

    test('cancellation is quiet and leaves authentication false', () async {
      final authService = FakeAuthService();
      final controller = AuthController(
        authService: authService,
        socialAuthProvider: FakeSocialProvider(
          () async => throw const SocialAuthCancelledException(),
        ),
        postAuthPreloader: () async {},
        restoreSessionOnInit: false,
      );

      final result = await controller.signInWithGoogle();

      expect(result['cancelled'], isTrue);
      expect(controller.isAuthenticated.value, isFalse);
      expect(controller.errorMessage.value, isEmpty);
      expect(controller.isLoggingIn.value, isFalse);
      expect(authService.receivedCredential, isNull);
    });

    test(
      'provider and backend failures reach the controller error state',
      () async {
        final providerFailure = AuthController(
          authService: FakeAuthService(),
          socialAuthProvider: FakeSocialProvider(
            () async =>
                throw const SocialAuthProviderException(
                  'Google sign-in failed (providerConfigurationError).',
                ),
          ),
          restoreSessionOnInit: false,
        );
        final backendService =
            FakeAuthService()
              ..socialResult = {
                'success': false,
                'message': 'Social identity token is invalid or expired.',
              };
        final backendFailure = AuthController(
          authService: backendService,
          socialAuthProvider: FakeSocialProvider(() async => _credential),
          restoreSessionOnInit: false,
        );

        await providerFailure.signInWithGoogle();
        final backendResult = await backendFailure.signInWithGoogle();

        expect(
          providerFailure.errorMessage.value,
          'Google sign-in failed (providerConfigurationError).',
        );
        expect(backendResult['success'], isFalse);
        expect(
          backendFailure.errorMessage.value,
          'Social identity token is invalid or expired.',
        );
        expect(providerFailure.isAuthenticated.value, isFalse);
        expect(backendFailure.isAuthenticated.value, isFalse);
        expect(providerFailure.isLoggingIn.value, isFalse);
        expect(backendFailure.isLoggingIn.value, isFalse);
      },
    );

    test(
      'existing password login state and verification behavior remain',
      () async {
        final authService = FakeAuthService();
        final controller = AuthController(
          authService: authService,
          socialAuthProvider: FakeSocialProvider(() async => _credential),
          postAuthPreloader: () async {},
          restoreSessionOnInit: false,
        );

        final emptyResult = await controller.login('', 'password');
        expect(emptyResult['success'], isFalse);
        expect(authService.passwordLoginCalls, 0);
        expect(controller.isAuthenticated.value, isFalse);

        authService.passwordResult = {
          'success': false,
          'needsVerification': true,
          'email': 'student@example.com',
          'message': 'Email not verified',
        };
        final verificationResult = await controller.login(
          'student@example.com',
          'password',
        );

        expect(verificationResult['needsVerification'], isTrue);
        expect(verificationResult['email'], 'student@example.com');
        expect(controller.currentEmail.value, 'student@example.com');
        expect(controller.isAuthenticated.value, isFalse);
        expect(authService.passwordLoginCalls, 1);
      },
    );

    test('successful password login still authenticates and preloads', () async {
      final authService = FakeAuthService();
      var preloadCount = 0;
      final controller = AuthController(
        authService: authService,
        socialAuthProvider: FakeSocialProvider(() async => _credential),
        postAuthPreloader: () async {
          preloadCount++;
        },
        restoreSessionOnInit: false,
      );

      final result = await controller.login('student@example.com', 'password');
      await Future<void>.delayed(Duration.zero);

      expect(result['success'], isTrue);
      expect(controller.isAuthenticated.value, isTrue);
      expect(controller.isLoggingIn.value, isFalse);
      expect(authService.passwordLoginCalls, 1);
      expect(preloadCount, 1);
    });
  });
}
