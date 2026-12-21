import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../constants/api.dart';
import '../controllers/auth_controller.dart';
import 'auth_token_store.dart';

/// Shared HTTP client that refreshes expired credentials once and retries the
/// original request. Concurrent 401 responses await the same refresh future.
class AuthenticatedHttpClient extends http.BaseClient {
  AuthenticatedHttpClient._() : _inner = http.Client();

  static final AuthenticatedHttpClient instance = AuthenticatedHttpClient._();

  final http.Client _inner;
  Future<bool>? _refreshInProgress;
  int _lastFailedTokenGeneration = -1;

  /// Refresh a persisted session during startup before routing past the splash.
  Future<bool> refreshSession() => _refreshTokensSingleFlight();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final requestBytes = await request.finalize().toBytes();
    final tokenGenerationAtSend = AuthTokenStore.generation;
    final shouldAttachAuth =
        _isApiRequest(request.url) && !_isPublicAuthRoute(request.url);
    final accessToken = await AuthTokenStore.getAccessToken();
    final headers = Map<String, String>.from(request.headers);
    if (shouldAttachAuth && accessToken != null && accessToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $accessToken';
    }

    final initialResponse = await _sendBytes(request, requestBytes, headers);
    if (initialResponse.statusCode != 401 ||
        !_isApiRequest(request.url) ||
        _isPublicAuthRoute(request.url)) {
      return initialResponse;
    }
    final originalResponse = await http.Response.fromStream(initialResponse);

    // A different request may have completed refresh after this request was
    // sent but before its 401 arrived. Retry with those new tokens directly.
    final alreadyRefreshed = AuthTokenStore.generation != tokenGenerationAtSend;
    final refreshed = alreadyRefreshed || await _refreshTokensSingleFlight();
    if (!refreshed) {
      await _handleRefreshFailure();
      return _toStreamedResponse(originalResponse);
    }

    final newAccessToken = await AuthTokenStore.getAccessToken();
    if (newAccessToken == null || newAccessToken.isEmpty) {
      await _handleRefreshFailure();
      return _toStreamedResponse(originalResponse);
    }

    final retryHeaders = Map<String, String>.from(headers)
      ..['Authorization'] = 'Bearer $newAccessToken';
    final retryResponse = await _sendBytes(request, requestBytes, retryHeaders);
    if (retryResponse.statusCode == 401) {
      await _handleRefreshFailure();
    }
    return retryResponse;
  }

  http.StreamedResponse _toStreamedResponse(http.Response response) =>
      http.StreamedResponse(
        http.ByteStream.fromBytes(response.bodyBytes),
        response.statusCode,
        contentLength: response.contentLength,
        request: response.request,
        headers: response.headers,
        isRedirect: response.isRedirect,
        reasonPhrase: response.reasonPhrase,
        persistentConnection: response.persistentConnection,
      );

  Future<http.StreamedResponse> _sendBytes(
    http.BaseRequest original,
    List<int> body,
    Map<String, String> headers,
  ) {
    final request =
        http.Request(original.method, original.url)
          ..headers.addAll(headers)
          ..bodyBytes = body
          ..followRedirects = original.followRedirects
          ..maxRedirects = original.maxRedirects
          ..persistentConnection = original.persistentConnection;
    return _inner.send(request);
  }

  Future<bool> _refreshTokensSingleFlight() {
    final pending = _refreshInProgress;
    if (pending != null) return pending;

    late final Future<bool> task;
    task = _performRefresh().whenComplete(() {
      if (identical(_refreshInProgress, task)) _refreshInProgress = null;
    });
    _refreshInProgress = task;
    return task;
  }

  Future<bool> _performRefresh() async {
    try {
      final refreshToken = await AuthTokenStore.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return false;

      final response = await _inner.post(
        Uri.parse(ApiConstants.refreshToken),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'refreshToken': refreshToken}),
      );
      if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        return false;
      }

      final dynamic payload = jsonDecode(response.body);
      final dynamic data = payload is Map ? payload['data'] : null;
      if (data is! Map) return false;
      final accessToken = data['accessToken'];
      final rotatedRefreshToken = data['refreshToken'];
      if (accessToken is! String ||
          accessToken.isEmpty ||
          rotatedRefreshToken is! String ||
          rotatedRefreshToken.isEmpty) {
        return false;
      }

      await AuthTokenStore.saveTokens(
        accessToken: accessToken,
        refreshToken: rotatedRefreshToken,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _handleRefreshFailure() async {
    if (_lastFailedTokenGeneration == AuthTokenStore.generation) return;
    _lastFailedTokenGeneration = AuthTokenStore.generation;
    if (Get.isRegistered<AuthController>()) {
      await Get.find<AuthController>().logout();
    } else {
      await AuthTokenStore.clear();
    }
  }

  bool _isApiRequest(Uri uri) =>
      uri.origin == Uri.parse(ApiConstants.baseUrl).origin;

  bool _isRefreshRoute(Uri uri) =>
      uri.path.toLowerCase().endsWith('/api/auth/refresh');

  bool _isPublicAuthRoute(Uri uri) {
    final path = uri.path.toLowerCase();
    return path.endsWith('/api/auth/token') ||
        _isRefreshRoute(uri) ||
        (path.startsWith('/api/onboarding/') && path.endsWith('/complete')) ||
        path.endsWith('/api/otp/verify') ||
        path.contains('/api/otp/resend/');
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
