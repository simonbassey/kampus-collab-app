import 'package:google_sign_in/google_sign_in.dart';

import 'social_auth_provider.dart';

/// Minimal SDK boundary so provider behavior can be tested without native UI.
abstract interface class GoogleSignInClient {
  Future<GoogleProviderAccount?> authenticate();
}

class GoogleProviderAccount {
  const GoogleProviderAccount({required this.idToken, this.displayName});

  final String? idToken;
  final String? displayName;
}

class NativeGoogleSignInClient implements GoogleSignInClient {
  NativeGoogleSignInClient({GoogleSignIn? signIn})
    : _signIn = signIn ?? GoogleSignIn.instance;

  static const _clientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
  static const _serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  final GoogleSignIn _signIn;
  Future<void>? _initialization;

  Future<void> _initialize() =>
      _initialization ??= _signIn.initialize(
        clientId: _clientId.isEmpty ? null : _clientId,
        serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
      );

  @override
  Future<GoogleProviderAccount?> authenticate() async {
    await _initialize();
    if (!_signIn.supportsAuthenticate()) {
      throw const SocialAuthProviderException(
        'Google sign-in is not supported on this platform.',
      );
    }

    final account = await _signIn.authenticate();
    return GoogleProviderAccount(
      idToken: account.authentication.idToken,
      displayName: account.displayName,
    );
  }
}

/// Obtains a Google ID token and maps it into the shared provider contract.
class GoogleAuthProviderAdapter implements SocialAuthProviderAdapter {
  GoogleAuthProviderAdapter({GoogleSignInClient? client})
    : _client = client ?? NativeGoogleSignInClient();

  final GoogleSignInClient _client;

  @override
  SocialAuthProvider get provider => SocialAuthProvider.google;

  @override
  Future<SocialAuthCredential> authenticate() async {
    try {
      final account = await _client.authenticate();
      if (account == null) throw const SocialAuthCancelledException();

      final idToken = account.idToken?.trim();
      if (idToken == null || idToken.isEmpty) {
        throw const SocialAuthProviderException(
          'Google did not return an ID token. Check the OAuth client configuration.',
        );
      }

      final nameParts = (account.displayName ?? '')
          .trim()
          .split(RegExp(r'\s+'))
          .where((part) => part.isNotEmpty)
          .toList(growable: false);

      return SocialAuthCredential(
        provider: provider,
        idToken: idToken,
        firstName: nameParts.isEmpty ? null : nameParts.first,
        lastName: nameParts.length < 2 ? null : nameParts.skip(1).join(' '),
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const SocialAuthCancelledException();
      }
      if (error.code == GoogleSignInExceptionCode.clientConfigurationError ||
          error.code == GoogleSignInExceptionCode.providerConfigurationError) {
        throw const SocialAuthProviderException(
          'Google sign-in is not configured for this build. Add the Google client IDs to the local config files.',
        );
      }
      throw SocialAuthProviderException(
        'Google sign-in failed (${error.code.name}).',
      );
    } on SocialAuthCancelledException {
      rethrow;
    } on SocialAuthProviderException {
      rethrow;
    } catch (_) {
      throw const SocialAuthProviderException('Google sign-in failed.');
    }
  }
}
