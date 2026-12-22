import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api.dart';
import 'auth_token_store.dart';
import 'social_auth/social_auth_provider.dart';

typedef AuthTokenSaver =
    Future<void> Function({
      required String accessToken,
      required String refreshToken,
    });

class AuthService {
  AuthService({http.Client? socialClient, AuthTokenSaver? tokenSaver})
    : _socialClient = socialClient,
      _tokenSaver = tokenSaver ?? AuthTokenStore.saveTokens;

  final http.Client? _socialClient;
  final AuthTokenSaver _tokenSaver;

  String _httpErrorMessage(http.Response response, {required String fallback}) {
    var message = response.body.trim();
    try {
      final decoded = jsonDecode(message);
      if (decoded is Map<String, dynamic>) {
        message =
            (decoded['message'] ??
                    decoded['detail'] ??
                    decoded['title'] ??
                    decoded['error'] ??
                    message)
                .toString();
        if (decoded['errors'] != null)
          message = '$message (${decoded['errors']})';
      }
    } catch (_) {
      // Keep plain-text server messages as-is.
    }
    if (message.isEmpty) message = fallback;
    return 'HTTP ${response.statusCode}: $message';
  }

  /// The API has returned auth payloads both at the root and under `data`.
  /// Accept the common token names from either shape and reject empty values.
  ({String accessToken, String refreshToken})? _extractAuthTokens(
    dynamic responseData,
  ) {
    if (responseData is! Map) return null;

    final accessToken = responseData['accessToken'] ??
        responseData['access_token'] ??
        responseData['token'];
    final refreshToken =
        responseData['refreshToken'] ?? responseData['refresh_token'];
    if (accessToken is String && accessToken.isNotEmpty &&
        refreshToken is String && refreshToken.isNotEmpty) {
      return (accessToken: accessToken, refreshToken: refreshToken);
    }
    return _extractAuthTokens(responseData['data']);
  }

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await AuthTokenStore.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  /// Exchanges a native provider ID token for the app's Core-Service tokens.
  /// Only the returned Core-Service tokens are persisted as the app session.
  Future<Map<String, dynamic>> authenticateWithSocialProvider(
    SocialAuthCredential credential,
  ) async {
    final idToken = credential.idToken.trim();
    if (idToken.isEmpty) {
      return {
        'success': false,
        'message': 'Social sign-in did not return a provider ID token.',
      };
    }

    final body = <String, dynamic>{
      'provider': credential.provider.name,
      'idToken': idToken,
      if (credential.firstName != null) 'firstName': credential.firstName,
      if (credential.lastName != null) 'lastName': credential.lastName,
      if (credential.nonce != null) 'nonce': credential.nonce,
    };

    late final http.Response response;
    try {
      final client = _socialClient;
      response =
          client == null
              ? await http.post(
                Uri.parse(ApiConstants.socialAuth),
                headers: const {'Content-Type': 'application/json'},
                body: jsonEncode(body),
              )
              : await client.post(
                Uri.parse(ApiConstants.socialAuth),
                headers: const {'Content-Type': 'application/json'},
                body: jsonEncode(body),
              );
    } catch (_) {
      return {
        'success': false,
        'message': 'Network error during social sign-in. Please try again.',
      };
    }

    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      return {
        'success': false,
        'message': _httpErrorMessage(
          response,
          fallback: 'Social sign-in failed. Please try again.',
        ),
      };
    }

    try {
      if (response.body.isEmpty) {
        throw const FormatException('Empty social sign-in response');
      }
      final dynamic envelope = jsonDecode(response.body);
      if (envelope is! Map || envelope['success'] != true) {
        final message =
            envelope is Map && envelope['message'] is String
                ? envelope['message'] as String
                : 'Social sign-in response was invalid.';
        return {'success': false, 'message': message};
      }

      final data = envelope['data'];
      if (data is! Map ||
          data['accessToken'] is! String ||
          (data['accessToken'] as String).isEmpty ||
          data['refreshToken'] is! String ||
          (data['refreshToken'] as String).isEmpty) {
        throw const FormatException('Social response did not contain tokens');
      }

      final accessToken = data['accessToken'] as String;
      final refreshToken = data['refreshToken'] as String;
      await _tokenSaver(accessToken: accessToken, refreshToken: refreshToken);
      return {
        'success': true,
        'message':
            envelope['message'] is String
                ? envelope['message'] as String
                : 'Social login successful.',
        'data': {'accessToken': accessToken, 'refreshToken': refreshToken},
      };
    } on FormatException {
      return {
        'success': false,
        'message': 'Failed to parse social sign-in response.',
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Failed to save authentication tokens.',
      };
    }
  }

  // Login with email/phone and password
  Future<Map<String, dynamic>> login(
    String emailOrPhone,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.token),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'emailOrPhone': emailOrPhone, 'password': password}),
      );

      print('Login Response Status: ${response.statusCode}');

      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        try {
          if (response.body.isEmpty) {
            return {
              'success': false,
              'message': 'Empty response received from server',
            };
          }
          final responseData = jsonDecode(response.body);
          // Save the token
          final tokens = _extractAuthTokens(responseData);
          if (tokens == null) {
            throw FormatException(
              'Login response did not contain both auth tokens',
            );
          }
          await saveTokens(tokens.accessToken, tokens.refreshToken);

          return {
            'success': true,
            'message': 'Login successful',
            'token': responseData,
          };
        } catch (e) {
          print('Error parsing login response');
          return {
            'success': false,
            'message': 'Failed to parse server response',
          };
        }
      } else if (response.statusCode == 401) {
        // Handle email not verified case
        final responseData = response.body;
        if (responseData.contains('not confirmed your email')) {
          // Extract email from response if possible, or use the provided email/phone
          String email = emailOrPhone;
          try {
            final Map<String, dynamic> errorData = jsonDecode(responseData);
            if (errorData['email'] != null) {
              email = errorData['email'];
            }
          } catch (e) {
            // Use the provided email if parsing fails
            print(
              "Error parsing response for unverified email: ${e.toString()}",
            );
          }

          return {
            'success': false,
            'message': 'Email not verified',
            'needsVerification': true,
            'email': email,
          };
        } else {
          // General unauthorized case
          return {'success': false, 'message': 'Invalid credentials'};
        }
      } else {
        // Other errors
        return {'success': false, 'message': 'Login failed. Please try again.'};
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Get stored auth token
  Future<String?> getToken() async {
    return AuthTokenStore.getAccessToken();
  }

  // Check if token is expired
  bool isTokenExpired(String token) {
    try {
      // JWT tokens have 3 parts separated by dots
      final parts = token.split('.');
      if (parts.length != 3) {
        return true; // Not a valid JWT token format
      }

      // Decode the payload (second part)
      String normalizedPayload = parts[1]
          .replaceAll('-', '+')
          .replaceAll('_', '/');
      // Add padding if needed
      while (normalizedPayload.length % 4 != 0) {
        normalizedPayload += '=';
      }

      final payloadJson = utf8.decode(base64Url.decode(normalizedPayload));
      final payload = jsonDecode(payloadJson);

      // Check if 'exp' claim exists
      if (payload['exp'] != null) {
        // JWT exp is in seconds since epoch
        final expiry = DateTime.fromMillisecondsSinceEpoch(
          payload['exp'] * 1000,
        );
        final now = DateTime.now();

        print('Token expiry: $expiry');
        print('Current time: $now');

        return now.isAfter(expiry);
      }

      return true; // No expiry claim means we can't verify
    } catch (e) {
      print('Error checking token expiry: $e');
      return true; // On error, assume token is expired for safety
    }
  }

  // Clear stored auth token (logout)
  Future<void> clearToken() async {
    await AuthTokenStore.clear();
  }

  // Initiate account creation
  Future<Map<String, dynamic>> initiateSignup(
    String firstName,
    String lastName,
    String email,
    String password,
  ) async {
    final requestBody = {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
    };

    print('Initiate Signup Request URL: ${ApiConstants.initiateOnboarding}');
    print('Initiate Signup Request Body: ${jsonEncode(requestBody)}');

    // Try up to 3 times for 500 errors
    for (int attempt = 1; attempt <= 3; attempt++) {
      try {
        print('Attempt $attempt of 3');

        final response = await http.post(
          Uri.parse(ApiConstants.initiateOnboarding),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(requestBody),
        );

        print('Initiate Signup Response Status: ${response.statusCode}');

        if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
          try {
            if (response.body.isEmpty) {
              return {
                'success': false,
                'message': 'Empty response received from server',
              };
            }
            final responseData = jsonDecode(response.body);
            return {
              'success': true,
              'message': 'Account creation initiated successfully',
              'data': responseData,
            };
          } catch (e) {
            print('Error parsing initiate signup response: $e');
            return {
              'success': false,
              'message': 'Failed to parse server response: $e',
            };
          }
        } else if (response.statusCode == 500 && attempt < 3) {
          // Retry on 500 errors
          print('Server error on attempt $attempt, retrying...');
          await Future.delayed(
            Duration(seconds: attempt),
          ); // Exponential backoff
          continue;
        } else {
          try {
            if (response.body.isEmpty) {
              // Handle empty response with specific error messages based on status code
              String errorMessage;
              switch (response.statusCode) {
                case 500:
                  errorMessage =
                      'Server error - Please try a different email address or try again later';
                  break;
                case 404:
                  errorMessage = 'Service temporarily unavailable';
                  break;
                case 503:
                  errorMessage = 'Service temporarily unavailable';
                  break;
                default:
                  errorMessage =
                      'Failed to initiate account creation - Server error (${response.statusCode})';
              }
              return {'success': false, 'message': errorMessage};
            }
            final responseData = jsonDecode(response.body);
            return {
              'success': false,
              'message':
                  responseData['message'] ??
                  'Failed to initiate account creation',
              'errors': responseData['errors'],
            };
          } catch (e) {
            print('Error parsing error response: $e');
            return {
              'success': false,
              'message':
                  'Failed to initiate account creation - Invalid response format',
            };
          }
        }
      } catch (e) {
        if (attempt < 3) {
          print('Network error on attempt $attempt, retrying...');
          await Future.delayed(Duration(seconds: attempt));
          continue;
        }
        return {
          'success': false,
          'message': 'An error occurred: ${e.toString()}',
        };
      }
    }

    // If we get here, all retries failed
    return {
      'success': false,
      'message': 'Failed to initiate account creation after 3 attempts',
    };
  }

  // Complete account creation with OTP
  Future<Map<String, dynamic>> completeSignup(
    String email,
    String otpCode, [
    String? password,
  ]) async {
    try {
      final url = ApiConstants.completeOnboarding.replaceAll('{email}', email);

      final Map<String, dynamic> payload = {'otpCode': otpCode};

      // Add password only if provided
      if (password != null && password.isNotEmpty) {
        payload['password'] = password;
      }

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      print('Complete Signup Response Status: ${response.statusCode}');

      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        try {
          if (response.body.isEmpty) {
            return {
              'success': false,
              'message': 'Empty response received from server',
            };
          }
          final responseData = jsonDecode(response.body);

          // If successful, save the token
          final tokens = _extractAuthTokens(responseData);
          if (tokens == null) {
            throw FormatException(
              'OTP verification response did not contain both auth tokens',
            );
          }
          await saveTokens(tokens.accessToken, tokens.refreshToken);

          return {
            'success': true,
            'message': 'Account creation completed successfully',
            'data': responseData['data'],
          };
        } catch (_) {
          print('Error handling complete signup response');
          return {
            'success': false,
            'message': 'Failed to parse server response',
          };
        }
      } else {
        final message = _httpErrorMessage(
          response,
          fallback: 'Failed to complete account creation',
        );
        print('Complete signup failed: $message');
        return {'success': false, 'message': message};
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Resend OTP
  Future<Map<String, dynamic>> resendOtp(String email) async {
    try {
      final url = ApiConstants.resendOtp.replaceAll('{recipientEmail}', email);

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'OTP resent successfully',
          'data': responseData['data'],
        };
      } else {
        final message = _httpErrorMessage(
          response,
          fallback: 'Failed to resend OTP',
        );
        print('Resend OTP failed: $message');
        return {'success': false, 'message': message};
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Verify OTP
  Future<Map<String, dynamic>> verifyOtp(String email, String otpCode) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.verifyOtp),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'otpCode': otpCode}),
      );

      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'OTP verified successfully',
          'data': responseData['data'],
        };
      } else {
        final message = _httpErrorMessage(
          response,
          fallback: 'Failed to verify OTP',
        );
        print('Verify OTP failed: $message');
        return {'success': false, 'message': message};
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Check if email is already registered
  Future<Map<String, dynamic>> checkEmailExists(String email) async {
    try {
      // Assuming the API has an endpoint to check if email exists
      // If not, we can use the initiateOnboarding endpoint and check the response
      final response = await http.post(
        Uri.parse(ApiConstants.initiateOnboarding),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'checkOnly':
              true, // This is a custom parameter that the backend might support
        }),
      );

      final responseData = jsonDecode(response.body);

      // If the response indicates the email already exists
      if (response.statusCode == 409 ||
          (responseData['message'] != null &&
              responseData['message'].toString().toLowerCase().contains(
                'already exists',
              ))) {
        return {
          'success': false,
          'exists': true,
          'message': 'Email is already registered',
        };
      } else if (ApiConstants.isSuccessfulStatusCode(response.statusCode) ||
          response.statusCode == 404) {
        // Email doesn't exist or is available
        return {
          'success': true,
          'exists': false,
          'message': 'Email is available',
        };
      } else {
        // Some other error
        return {
          'success': false,
          'exists': false,
          'message': responseData['message'] ?? 'Failed to check email',
          'errors': responseData['errors'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'exists': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }
}
