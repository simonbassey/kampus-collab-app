import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/post_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../controllers/auth_controller.dart';
import '../constants/api.dart';

class PostService {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  /// Fetch one page of the global feed.
  Future<({List<PostModel> posts, bool hasMore})> getFeed({
    int page = 0,
    int pageSize = 20,
  }) async {
    try {
      final uri = Uri.parse(
        ApiConstants.postsFeed,
      ).replace(queryParameters: {'page': '$page', 'pageSize': '$pageSize'});
      final response = await _apiService.get(uri.toString());
      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        return _parseFeedResponse(response.body);
      }
      if (response.statusCode == 401) {
        _handleUnauthorized();
        throw Exception('Session expired. Please log in again.');
      }
      throw Exception('Failed to load feed: ${response.statusCode}');
    } catch (e) {
      print('Error getting feed: $e');
      rethrow;
    }
  }

  Future<({List<PostModel> posts, bool hasMore})> searchPosts({
    required String searchTerm,
    int page = 0,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse(ApiConstants.searchPosts).replace(
      queryParameters: {
        'searchTerm': searchTerm,
        'page': '$page',
        'pageSize': '$pageSize',
      },
    );
    final response = await _apiService.get(uri.toString());
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception('Failed to search posts: ${response.statusCode}');
    }
    return _parseFeedResponse(response.body);
  }

  ({List<PostModel> posts, bool hasMore}) _parseFeedResponse(String body) {
    final dynamic data = json.decode(body);
    if (data is! Map || data['posts'] is! List) {
      throw const FormatException('Invalid posts response');
    }
    final posts =
        (data['posts'] as List)
            .whereType<Map>()
            .map((item) => PostModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
    return (posts: posts, hasMore: data['hasMore'] == true);
  }

  // Get all posts - handle paginated API response
  Future<List<PostModel>> getPosts({int page = 0, int pageSize = 20}) async {
    try {
      final uri = Uri.parse(
        ApiConstants.getPosts,
      ).replace(queryParameters: {'page': '$page', 'pageSize': '$pageSize'});
      final response = await _apiService.get(uri.toString());

      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        final dynamic data = json.decode(response.body);

        if (data is Map && data['posts'] is List) {
          return (data['posts'] as List)
              .whereType<Map>()
              .map(
                (item) => PostModel.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList();
        }
        throw const FormatException('Invalid posts response');
      } else if (response.statusCode == 401) {
        // Unauthorized - token expired or invalid
        print('401 Unauthorized: Logging out user...');
        _handleUnauthorized();
        throw Exception('Session expired. Please log in again.');
      } else {
        throw Exception('Failed to load posts: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting posts: $e');
      rethrow;
    }
  }

  // Get a specific post by ID
  Future<PostModel> getPostById(int postId) async {
    try {
      final response = await _apiService.get('/api/posts/$postId');

      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        final data = json.decode(response.body);

        if (data['data'] != null) {
          return PostModel.fromJson(data['data']);
        } else {
          throw Exception('Post not found');
        }
      } else {
        throw Exception('Failed to load post: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting post: $e');
      throw Exception('Failed to load post: $e');
    }
  }

  // Create a new post with simplified API structure
  Future<PostModel> createPost({
    required String content,
    String contentType = 'Text',
    List<String>? mediaUrls,
    String audience = 'Public',
    int? parentId,
    String postType = 'Original',
  }) async {
    try {
      // Prepare request body according to simplified API structure
      final Map<String, dynamic> requestBody = {
        'content': content,
        'contentType': contentType,
        'mediaUrls': mediaUrls ?? [],
        'audience': audience,
        'postType': postType,
      };

      // Only include parentId if it's not null and not 0 (for replies/comments)
      if (parentId != null && parentId != 0) {
        requestBody['parentId'] = parentId;
      }

      print('Creating post with body: ${json.encode(requestBody)}');
      final body = json.encode(requestBody);

      final response = await _apiService.post('/api/posts', body);

      print('POST Create Response Status: ${response.statusCode}');
      print('POST Create Response Body: ${response.body}');

      if (response.statusCode == 401) {
        // Unauthorized - token expired or invalid
        print('401 Unauthorized: Logging out user...');
        _handleUnauthorized();
        throw Exception('Session expired. Please log in again.');
      } else if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        Map<String, dynamic> postData = Map<String, dynamic>.from(requestBody);

        if (response.body.trim().isNotEmpty) {
          try {
            final dynamic data = json.decode(response.body);
            if (data is Map && data['data'] is Map) {
              postData.addAll(Map<String, dynamic>.from(data['data'] as Map));
            } else if (data is Map && data['post'] is Map) {
              postData.addAll(Map<String, dynamic>.from(data['post'] as Map));
            } else if (data is Map) {
              postData.addAll(Map<String, dynamic>.from(data));
            }
          } catch (e) {
            print(
              'Created post response could not be parsed; using request data: $e',
            );
          }
        }

        return PostModel.fromJson(postData);
      } else {
        print('Failed to create post: Status code ${response.statusCode}');
        print('Error response: ${response.body}');
        throw Exception(
          'Failed to create post: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('Error creating post: $e');
      rethrow; // Re-throw to let the controller handle it
    }
  }

  Future<void> updatePost({
    required String postId,
    required String content,
    required List<String> mediaUrls,
    required String audience,
  }) async {
    final response = await _apiService.put(
      '/api/posts/$postId',
      json.encode({
        'content': content,
        'mediaUrls': mediaUrls,
        'audience': audience,
      }),
    );
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception('Failed to update post: ${response.statusCode}');
    }
  }

  Future<void> deletePost(String postId) async {
    final response = await _apiService.delete('/api/posts/$postId');
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception('Failed to delete post: ${response.statusCode}');
    }
    // DELETE returns 204 No Content; do not attempt to decode a response body.
  }

  // Like a post
  Future<bool> likePost(String postId) async {
    try {
      await reactToPost(postId);
      return true;
    } catch (e) {
      print('Error liking post: $e');
      return false;
    }
  }

  // Unlike a post
  Future<bool> unlikePost(String postId) async {
    try {
      // The backend reaction endpoint toggles the current reaction when the
      // same reaction type is submitted again.
      await reactToPost(postId);
      return true;
    } catch (e) {
      print('Error unliking post: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> reactToPost(String postId) async {
    final response = await _apiService.post(
      '/api/posts/$postId/reactions',
      json.encode({'reactionType': 'Like'}),
    );
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception('Failed to update post reaction: ${response.statusCode}');
    }
    final decoded = json.decode(response.body);
    final data =
        decoded is Map && decoded['data'] is Map ? decoded['data'] : decoded;
    if (data is! Map)
      throw const FormatException('Invalid post reaction response');
    return Map<String, dynamic>.from(data);
  }

  Future<Map<String, dynamic>> getPostReactionSummary(String postId) async {
    final response = await _apiService.get(
      '/api/posts/$postId/reactions/summary',
    );
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception('Failed to load post reactions: ${response.statusCode}');
    }
    final decoded = json.decode(response.body);
    final data =
        decoded is Map && decoded['data'] is Map ? decoded['data'] : decoded;
    if (data is! Map) throw const FormatException('Invalid reaction summary');
    return Map<String, dynamic>.from(data);
  }

  Future<Map<String, dynamic>> reactToComment(String commentId) async {
    final response = await _apiService.post(
      '/api/comments/$commentId/reactions',
      json.encode({'reactionType': 'Like'}),
    );
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception('Failed to react to comment: ${response.statusCode}');
    }
    final decoded = json.decode(response.body);
    final data =
        decoded is Map && decoded['data'] is Map ? decoded['data'] : decoded;
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> getCommentReactionSummary(
    String commentId,
  ) async {
    final response = await _apiService.get(
      '/api/comments/$commentId/reactions/summary',
    );
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception(
        'Failed to load comment reactions: ${response.statusCode}',
      );
    }
    final decoded = json.decode(response.body);
    final data =
        decoded is Map && decoded['data'] is Map ? decoded['data'] : decoded;
    return Map<String, dynamic>.from(data as Map);
  }

  Future<({List<PostModel> posts, bool hasMore})> getRelatedPosts(
    String postId,
    String relation, {
    int page = 0,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse(
      '/api/posts/$postId/$relation',
    ).replace(queryParameters: {'page': '$page', 'pageSize': '$pageSize'});
    final response = await _apiService.get(uri.toString());
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception('Failed to load $relation: ${response.statusCode}');
    }
    return _parseFeedResponse(response.body);
  }

  Future<PostModel> createRepost(String postId, {String? quote}) async {
    final isQuote = quote != null;
    final response = await _apiService.post(
      ApiConstants.createPost,
      json.encode({
        'content': quote ?? '',
        'contentType': 'Text',
        'mediaUrls': <String>[],
        'audience': 'Public',
        'parentId': int.parse(postId),
        'postType': isQuote ? 'Quote' : 'Repost',
      }),
    );
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception(
        'Failed to ${isQuote ? 'quote' : 'repost'}: ${response.statusCode}',
      );
    }
    if (response.body.trim().isEmpty) {
      return PostModel(
        id: '', userId: '', userName: '', userAvatar: '', userHandle: '',
        userRole: '', content: quote ?? '', createdAt: DateTime.now(),
        type: PostType.text,
        postType: isQuote ? ApiPostType.Quote : ApiPostType.Repost,
      );
    }
    final decoded = json.decode(response.body);
    final data =
        decoded is Map && decoded['data'] is Map ? decoded['data'] : decoded;
    if (data is! Map)
      throw const FormatException('Invalid created post response');
    return PostModel.fromJson(Map<String, dynamic>.from(data));
  }

  // Handle 401 Unauthorized - logout user
  void _handleUnauthorized() {
    try {
      // Get AuthController and logout
      final authController = Get.find<AuthController>();

      // Show message to user
      Get.snackbar(
        'Session Expired',
        'Your session has expired. Please log in again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFFF5252),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 3),
      );

      // Logout user (this will redirect to login screen)
      authController.logout();
    } catch (e) {
      print('Error handling unauthorized: $e');
      // If AuthController not found, clear token and navigate to login directly
      _authService.clearToken();
      Get.offAllNamed('/login');
    }
  }
}
