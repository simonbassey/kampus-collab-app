import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api.dart';
import '../models/followed_user_model.dart';
import 'api_service.dart';

class FollowedUsersApiException implements Exception {
  const FollowedUsersApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class FollowedUsersApiService {
  FollowedUsersApiService({ApiService? apiService})
    : _api = apiService ?? ApiService();

  final ApiService _api;

  Future<bool> setFollowing(String userId, bool shouldFollow) async {
    final encodedId = Uri.encodeComponent(userId);
    final statusResponse = await _api.get(
      '${ApiConstants.apiPrefix}/following/$encodedId/status',
    );
    if (!ApiConstants.isSuccessfulStatusCode(statusResponse.statusCode)) {
      throw FollowedUsersApiException(
        _errorMessage(statusResponse),
        statusCode: statusResponse.statusCode,
      );
    }
    final statusEnvelope = jsonDecode(statusResponse.body) as Map;
    final current = statusEnvelope['data'] as Map;
    if ((current['isFollowing'] == true) == shouldFollow) return true;
    final response = await _api.post(
      '${ApiConstants.apiPrefix}/following/$encodedId',
      null,
    );
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw FollowedUsersApiException(
        _errorMessage(response),
        statusCode: response.statusCode,
      );
    }
    final envelope = jsonDecode(response.body) as Map;
    final updated = envelope['data'] as Map;
    return updated['isFollowing'] == shouldFollow;
  }

  Future<List<FollowedUserModel>> getCurrentUserFollowing() async {
    final items = <FollowedUserModel>[];
    var page = 1;
    var hasMore = true;
    while (hasMore) {
      final uri = Uri.parse(ApiConstants.currentUserFollowing).replace(
        queryParameters: {'page': '$page', 'pageSize': '100'},
      );
      final response = await _api.get(uri.toString());
      if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        throw FollowedUsersApiException(
          _errorMessage(response),
          statusCode: response.statusCode,
        );
      }
      if (response.body.trim().isEmpty) {
        throw const FormatException('The followed-users response was empty.');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['success'] != true) {
        throw const FormatException(
          'The followed-users response did not match its API contract.',
        );
      }
      final data = decoded['data'];
      if (data == null) return items;
      final rawItems = data is Map ? data['items'] : data;
      if (rawItems == null) {
        throw const FormatException(
          'The followed-users response did not match its API contract.',
        );
      }
      if (rawItems is! List) {
        throw const FormatException(
          'The followed-users response did not match its API contract.',
        );
      }
      items.addAll(rawItems.map((item) => FollowedUserModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          )));
      hasMore = data is Map && data['hasMore'] == true;
      page++;
    }
    return items;
  }

  String _errorMessage(http.Response response) {
    if (response.body.trim().isEmpty) {
      return 'Following request failed (HTTP ${response.statusCode}).';
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['message'] is String) {
        return decoded['message'] as String;
      }
    } on FormatException {
      // Keep non-JSON server error text visible.
    }
    return response.body.trim();
  }
}
