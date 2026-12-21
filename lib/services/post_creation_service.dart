import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../constants/api.dart';
import '../controllers/auth_controller.dart';
import 'authenticated_http_client.dart';

class PostCreationService {
  final AuthController _authController = Get.find<AuthController>();

  Future<Map<String, dynamic>> createPost(
    String content,
    String visibility, {
    List<String>? imageUrls, // Public URLs returned by Core-Service uploads
  }) async {
    // Check authentication
    if (!_authController.isAuthenticated.value) {
      throw Exception('User not authenticated. Please log in.');
    }

    final token = await _authController.getAuthToken();
    if (token == null) {
      throw Exception('User is not authenticated');
    }

    final mediaUrls = imageUrls ?? [];

    // Determine content type based on whether images are provided
    String contentType = 'Text';
    if (mediaUrls.isNotEmpty) {
      contentType = 'Image';
    }

    final response = await AuthenticatedHttpClient.instance.post(
      Uri.parse(ApiConstants.createPost),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'content': content,
        'contentType': contentType,
        'mediaUrls': mediaUrls,
        'audience': _convertVisibilityToApiValue(visibility),
        // Don't include parentId for original posts (backend validation issue)
        'postType': 'Original',
      }),
    );

    print('REQUEST TYPE: POST - Creating a new post');
    print('POST create post status: ${response.statusCode}');
    print('POST create post response: ${response.body}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _decodeCreatedPost(
        response.body,
        content: content,
        mediaUrls: mediaUrls,
        contentType: contentType,
      );
    } else {
      throw Exception('Failed to create post: ${response.body}');
    }
  }

  Map<String, dynamic> _decodeCreatedPost(
    String responseBody, {
    required String content,
    required List<String> mediaUrls,
    required String contentType,
  }) {
    Map<String, dynamic> postData = <String, dynamic>{};
    if (responseBody.trim().isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(responseBody);
        if (decoded is Map) {
          final dynamic data = decoded['data'] ?? decoded['post'];
          postData = data is Map
              ? Map<String, dynamic>.from(data)
              : Map<String, dynamic>.from(decoded);
        }
      } catch (e) {
        print('Created post response was not valid JSON: $e');
      }
    }
    // A successful 201 may have an empty or partial response body.
    postData.putIfAbsent('content', () => content);
    postData.putIfAbsent('mediaUrls', () => mediaUrls);
    postData.putIfAbsent('contentType', () => contentType);
    postData.putIfAbsent('createdAt', () => DateTime.now().toIso8601String());
    return postData;
  }

  // Convert UI visibility options to API-compatible audience values
  String _convertVisibilityToApiValue(String visibility) {
    switch (visibility) {
      case 'Everyone':
        return 'Public';
      case 'Verified accounts only':
        return 'Public'; // API only supports Public, Private, Friends
      case 'Accounts you follow':
        return 'Friends';
      case 'Accounts you mention':
        return 'Private';
      default:
        return 'Public';
    }
  }
}
