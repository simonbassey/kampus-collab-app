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

  Future<List<FollowedUserModel>> getCurrentUserFollowing() async {
    final response = await _api.get(ApiConstants.currentUserFollowing);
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
    if (decoded is! Map ||
        decoded['success'] != true ||
        (decoded['data'] != null && decoded['data'] is! List)) {
      throw const FormatException(
        'The followed-users response did not match its API contract.',
      );
    }
    final data = decoded['data'];
    if (data == null) return const [];
    return (data as List)
        .map(
          (item) => FollowedUserModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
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
