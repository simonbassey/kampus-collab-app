import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/constants/api.dart';
import 'package:inkstryq/services/auth_service.dart';
import 'package:inkstryq/services/social_auth/social_auth_provider.dart';

const _credential = SocialAuthCredential(
  provider: SocialAuthProvider.google,
  idToken: 'provider-id-token',
  firstName: 'Avery',
  lastName: 'Student',
);

http.Response _successResponse() => http.Response(
  jsonEncode({
    'success': true,
    'message': 'Social login successful.',
    'data': {
      'accessToken': 'core-access-token',
      'refreshToken': 'core-refresh-token',
    },
    'errors': null,
  }),
  200,
);

void main() {
  group('AuthService.authenticateWithSocialProvider', () {
    test(
      'sends the ADR request and persists only Core-Service tokens',
      () async {
        http.Request? capturedRequest;
        String? savedAccessToken;
        String? savedRefreshToken;
        final service = AuthService(
          socialClient: MockClient((request) async {
            capturedRequest = request;
            return _successResponse();
          }),
          tokenSaver: ({required accessToken, required refreshToken}) async {
            savedAccessToken = accessToken;
            savedRefreshToken = refreshToken;
          },
        );

        final result = await service.authenticateWithSocialProvider(
          _credential,
        );
        final request = capturedRequest!;
        final payload = jsonDecode(request.body) as Map<String, dynamic>;

        expect(request.method, 'POST');
        expect(request.url, Uri.parse(ApiConstants.socialAuth));
        expect(request.headers['content-type'], 'application/json');
        expect(payload, {
          'provider': 'google',
          'idToken': 'provider-id-token',
          'firstName': 'Avery',
          'lastName': 'Student',
        });
        expect(result['success'], isTrue);
        expect(savedAccessToken, 'core-access-token');
        expect(savedRefreshToken, 'core-refresh-token');
        expect(savedAccessToken, isNot('provider-id-token'));
        expect(savedRefreshToken, isNot('provider-id-token'));
      },
    );

    test('includes an Apple nonce and omits absent optional names', () async {
      http.Request? capturedRequest;
      final service = AuthService(
        socialClient: MockClient((request) async {
          capturedRequest = request;
          return _successResponse();
        }),
        tokenSaver: ({required accessToken, required refreshToken}) async {},
      );

      await service.authenticateWithSocialProvider(
        const SocialAuthCredential(
          provider: SocialAuthProvider.apple,
          idToken: 'apple-id-token',
          nonce: 'raw-apple-nonce',
        ),
      );

      expect(jsonDecode(capturedRequest!.body), {
        'provider': 'apple',
        'idToken': 'apple-id-token',
        'nonce': 'raw-apple-nonce',
      });
    });

    test('returns backend rejection message without saving tokens', () async {
      var saved = false;
      final service = AuthService(
        socialClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'success': false,
              'message': 'Social identity token is invalid or expired.',
            }),
            401,
          ),
        ),
        tokenSaver: ({required accessToken, required refreshToken}) async {
          saved = true;
        },
      );

      final result = await service.authenticateWithSocialProvider(_credential);

      expect(result['success'], isFalse);
      expect(
        result['message'],
        contains('Social identity token is invalid or expired.'),
      );
      expect(saved, isFalse);
    });

    test('rejects malformed success envelopes without saving tokens', () async {
      var saved = false;
      final service = AuthService(
        socialClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'success': true,
              'data': {'accessToken': 'only-one'},
            }),
            200,
          ),
        ),
        tokenSaver: ({required accessToken, required refreshToken}) async {
          saved = true;
        },
      );

      final result = await service.authenticateWithSocialProvider(_credential);

      expect(result['success'], isFalse);
      expect(result['message'], 'Failed to parse social sign-in response.');
      expect(saved, isFalse);
    });

    test('reports secure token persistence failures', () async {
      final service = AuthService(
        socialClient: MockClient((_) async => _successResponse()),
        tokenSaver: ({required accessToken, required refreshToken}) async {
          throw StateError('secure storage unavailable');
        },
      );

      final result = await service.authenticateWithSocialProvider(_credential);

      expect(result['success'], isFalse);
      expect(result['message'], 'Failed to save authentication tokens.');
    });

    test('reports malformed JSON and network failures safely', () async {
      final malformedService = AuthService(
        socialClient: MockClient((_) async => http.Response('not-json', 200)),
      );
      final networkFailureService = AuthService(
        socialClient: MockClient(
          (_) async => throw http.ClientException('offline'),
        ),
      );

      final malformed = await malformedService.authenticateWithSocialProvider(
        _credential,
      );
      final network = await networkFailureService
          .authenticateWithSocialProvider(_credential);

      expect(malformed['success'], isFalse);
      expect(malformed['message'], 'Failed to parse social sign-in response.');
      expect(network['success'], isFalse);
      expect(network['message'], contains('Network error'));
      expect(network['message'], isNot(contains('offline')));
    });

    test('does not send an empty provider token', () async {
      var requestSent = false;
      final service = AuthService(
        socialClient: MockClient((_) async {
          requestSent = true;
          return _successResponse();
        }),
      );

      final result = await service.authenticateWithSocialProvider(
        const SocialAuthCredential(
          provider: SocialAuthProvider.google,
          idToken: '  ',
        ),
      );

      expect(result['success'], isFalse);
      expect(requestSent, isFalse);
    });
  });
}
