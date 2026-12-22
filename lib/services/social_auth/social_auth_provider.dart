/// The native identity providers supported by the mobile authentication flow.
enum SocialAuthProvider { google, apple }

/// Provider credentials exchanged for first-party API tokens by the backend.
///
/// [idToken] is short-lived provider proof. It must only be sent to the backend
/// exchange and must never be persisted as the application's session.
class SocialAuthCredential {
  const SocialAuthCredential({
    required this.provider,
    required this.idToken,
    this.firstName,
    this.lastName,
    this.nonce,
  });

  final SocialAuthProvider provider;
  final String idToken;
  final String? firstName;
  final String? lastName;
  final String? nonce;
}

abstract interface class SocialAuthProviderAdapter {
  SocialAuthProvider get provider;

  Future<SocialAuthCredential> authenticate();
}

class SocialAuthCancelledException implements Exception {
  const SocialAuthCancelledException();
}

class SocialAuthProviderException implements Exception {
  const SocialAuthProviderException(this.message);

  final String message;

  @override
  String toString() => message;
}
