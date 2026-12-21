import 'dart:convert';

import '../constants/api.dart';
import 'api_service.dart';

class CommentService {
  final ApiService _apiService = ApiService();

  dynamic _data(String body) {
    final decoded = json.decode(body);
    return decoded is Map && decoded.containsKey('data')
        ? decoded['data']
        : decoded;
  }

  Future<List<Map<String, dynamic>>> getComments(
    String postId, {
    int page = 0,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse(
      '/api/posts/$postId/comments',
    ).replace(queryParameters: {'page': '$page', 'pageSize': '$pageSize'});
    final response = await _apiService.get(uri.toString());
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception('Failed to load comments: ${response.statusCode}');
    }
    final data = _data(response.body);
    if (data is! List) throw const FormatException('Invalid comments response');
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getReplies(
    String postId,
    String commentId, {
    int page = 0,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse(
      '/api/posts/$postId/comments/$commentId/replies',
    ).replace(queryParameters: {'page': '$page', 'pageSize': '$pageSize'});
    final response = await _apiService.get(uri.toString());
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception('Failed to load replies: ${response.statusCode}');
    }
    final data = _data(response.body);
    if (data is! List) throw const FormatException('Invalid replies response');
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<Map<String, dynamic>> addComment({
    required String postId,
    required String content,
    String? parentCommentId,
  }) async {
    final response = await _apiService.post(
      '/api/posts/$postId/comments',
      json.encode({
        'postId': int.parse(postId),
        'content': content,
        if (parentCommentId != null)
          'parentCommentId': int.parse(parentCommentId),
      }),
    );
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception('Failed to add comment: ${response.statusCode}');
    }
    final data = _data(response.body);
    if (data is! Map)
      throw const FormatException('Invalid created comment response');
    return Map<String, dynamic>.from(data);
  }

  Future<bool> deleteComment(String postId, String commentId) async {
    final response = await _apiService.delete(
      '/api/posts/$postId/comments/$commentId',
    );
    return ApiConstants.isSuccessfulStatusCode(response.statusCode);
  }

  Future<Map<String, dynamic>> toggleCommentReaction(String commentId) async {
    final response = await _apiService.post(
      '/api/comments/$commentId/reactions',
      json.encode({'reactionType': 'Like'}),
    );
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception(
        'Failed to update comment reaction: ${response.statusCode}',
      );
    }
    final data = _data(response.body);
    if (data is! Map) throw const FormatException('Invalid reaction response');
    return Map<String, dynamic>.from(data);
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
    final data = _data(response.body);
    if (data is! Map) throw const FormatException('Invalid reaction summary');
    return Map<String, dynamic>.from(data);
  }
}
