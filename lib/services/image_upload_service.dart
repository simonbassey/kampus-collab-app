import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:get/get.dart';

import '../constants/api.dart';
import '../controllers/auth_controller.dart';
import 'authenticated_http_client.dart';

class ImageUploadService {
  ImageUploadService({http.Client? client, Future<String?> Function()? tokenProvider})
    : _client = client ?? AuthenticatedHttpClient.instance,
      _tokenProvider = tokenProvider;

  final http.Client _client;
  final Future<String?> Function()? _tokenProvider;

  Future<String> upload(File file, {required String purpose}) async {
    final token = await (_tokenProvider ?? _getAuthToken)();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please sign in again.');
    }

    final mimeType = lookupMimeType(file.path);
    if (mimeType != 'image/jpeg' && mimeType != 'image/png' && mimeType != 'image/webp') {
      throw Exception('Only JPEG, PNG, and WebP images are supported.');
    }

    final baseUrl = ApiConstants.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/uploads/image'))
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['purpose'] = purpose
      ..files.add(await http.MultipartFile.fromPath(
        'file',
        file.path,
        contentType: MediaType.parse(mimeType!),
      ));

    final streamedResponse = await _client.send(request);
    final response = await http.Response.fromStream(streamedResponse);
    Map<String, dynamic>? body;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) body = decoded;
    } catch (_) {}

    if (response.statusCode < 200 || response.statusCode >= 300 || body?['success'] == false) {
      final message = body?['message']?.toString().trim();
      throw Exception(message == null || message.isEmpty
          ? 'Image upload failed (HTTP ${response.statusCode}).'
          : message);
    }

    final data = body?['data'];
    final publicUrl = data is Map ? data['publicUrl'] : null;
    if (publicUrl is! String || publicUrl.isEmpty) {
      throw Exception('The server did not return an image URL.');
    }
    return publicUrl;
  }

  Future<String?> _getAuthToken() async => Get.find<AuthController>().getAuthToken();
}
