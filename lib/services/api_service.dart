import 'package:http/http.dart' as http;
import '../controllers/auth_controller.dart';
import '../constants/api.dart'; // Using production API constants
import 'package:get/get.dart';
import 'authenticated_http_client.dart';

class ApiService {
  ApiService({http.Client? client})
    : _client = client ?? AuthenticatedHttpClient.instance;

  final http.Client _client;
  http.Client get client => _client;

  Uri _url(String endpoint) {
    final parsed = Uri.tryParse(endpoint);
    if (parsed != null && parsed.hasScheme) {
      return parsed.replace(path: parsed.path.replaceAll(RegExp(r'/+'), '/'));
    }
    final base = ApiConstants.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final path = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    return Uri.parse('$base$path');
  }

  Uri resolveUrl(String endpoint) => _url(endpoint);

  // Get the auth controller for token management
  AuthController? get _authController =>
      Get.isRegistered<AuthController>() ? Get.find<AuthController>() : null;

  // Helper method to get auth headers
  Future<Map<String, String>> _getHeaders() async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Add auth token if available
    if (_authController != null) {
      final token = await _authController!.getAuthToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<http.StreamedResponse> sendMultipart(
    http.MultipartRequest request, {
    http.Client? client,
  }) async {
    final headers = await _getHeaders();
    headers.remove('Content-Type');
    request.headers.addAll(headers);
    return (client ?? _client).send(request);
  }

  // GET request
  Future<http.Response> get(String endpoint) async {
    final url = _url(endpoint);
    final headers = await _getHeaders();

    return await _client.get(url, headers: headers);
  }

  // POST request
  Future<http.Response> post(String endpoint, dynamic body) async {
    final url = _url(endpoint);
    final headers = await _getHeaders();

    return await _client.post(url, headers: headers, body: body);
  }

  // PUT request
  Future<http.Response> put(String endpoint, dynamic body) async {
    final url = _url(endpoint);
    final headers = await _getHeaders();

    return await _client.put(url, headers: headers, body: body);
  }

  // DELETE request
  Future<http.Response> delete(String endpoint) async {
    final url = _url(endpoint);
    final headers = await _getHeaders();

    return await _client.delete(url, headers: headers);
  }
}
