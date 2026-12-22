import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:inkstryq/services/social_auth/google_auth_provider.dart';
import 'package:inkstryq/services/social_auth/social_auth_provider.dart';

class FakeGoogleSignInClient implements GoogleSignInClient {
  FakeGoogleSignInClient(this.result);

  final Future<GoogleProviderAccount?> Function() result;

  @override
  Future<GoogleProviderAccount?> authenticate() => result();
}

void main() {
  group('GoogleAuthProviderAdapter', () {
    test(
      'returns ID token and optional name through shared credential',
      () async {
        final adapter = GoogleAuthProviderAdapter(
          client: FakeGoogleSignInClient(
            () async => const GoogleProviderAccount(
              idToken: 'google-id-token',
              displayName: 'Avery Student',
            ),
          ),
        );

        final credential = await adapter.authenticate();

        expect(adapter.provider, SocialAuthProvider.google);
        expect(credential.provider, SocialAuthProvider.google);
        expect(credential.idToken, 'google-id-token');
        expect(credential.firstName, 'Avery');
        expect(credential.lastName, 'Student');
        expect(credential.nonce, isNull);
      },
    );

    test('treats a null account as user cancellation', () async {
      final adapter = GoogleAuthProviderAdapter(
        client: FakeGoogleSignInClient(() async => null),
      );

      await expectLater(
        adapter.authenticate(),
        throwsA(isA<SocialAuthCancelledException>()),
      );
    });

    test('maps the SDK cancellation error to user cancellation', () async {
      final adapter = GoogleAuthProviderAdapter(
        client: FakeGoogleSignInClient(() async {
          throw const GoogleSignInException(
            code: GoogleSignInExceptionCode.canceled,
          );
        }),
      );

      await expectLater(
        adapter.authenticate(),
        throwsA(isA<SocialAuthCancelledException>()),
      );
    });

    test('turns missing Google configuration into a safe setup error', () async {
      final adapter = GoogleAuthProviderAdapter(
        client: FakeGoogleSignInClient(() async {
          throw const GoogleSignInException(
            code: GoogleSignInExceptionCode.clientConfigurationError,
          );
        }),
      );

      await expectLater(
        adapter.authenticate(),
        throwsA(
          isA<SocialAuthProviderException>().having(
            (error) => error.message,
            'message',
            contains('not configured for this build'),
          ),
        ),
      );
    });

    test('rejects a missing ID token', () async {
      final adapter = GoogleAuthProviderAdapter(
        client: FakeGoogleSignInClient(
          () async => const GoogleProviderAccount(idToken: null),
        ),
      );

      await expectLater(
        adapter.authenticate(),
        throwsA(isA<SocialAuthProviderException>()),
      );
    });

    test('wraps SDK errors without exposing their details', () async {
      final adapter = GoogleAuthProviderAdapter(
        client: FakeGoogleSignInClient(() async {
          throw StateError('sensitive platform detail');
        }),
      );

      await expectLater(
        adapter.authenticate(),
        throwsA(
          isA<SocialAuthProviderException>().having(
            (error) => error.message,
            'message',
            'Google sign-in failed.',
          ),
        ),
      );
    });
  });
}
