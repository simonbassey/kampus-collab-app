import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api.dart';
import '../models/people_models.dart';
import 'api_service.dart';

class PeopleApiException implements Exception {
  const PeopleApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class PeopleApiService {
  PeopleApiService({ApiService? apiService})
    : _api = apiService ?? ApiService();

  final ApiService _api;

  Future<PeoplePage> recommendations({int page = 0, int pageSize = 20}) async {
    final uri = Uri.parse('${ApiConstants.apiPrefix}/people/recommendations')
        .replace(queryParameters: {'page': '$page'});
    return _getPage(uri.toString());
  }

  Future<PeoplePage> search(String query, {int page = 0, int pageSize = 20}) async {
    final uri = Uri.parse('${ApiConstants.apiPrefix}/people/search')
        .replace(queryParameters: {
          'q': query.trim(),
          'page': '$page',
          'pageSize': '$pageSize',
        });
    return _getPage(uri.toString());
  }

  Future<PeoplePage> _getPage(String endpoint) async {
    final response = await _api.get(endpoint);
    final data = _unwrap(response);
    return PeoplePage.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<FollowStatus> followStatus(String userId) async {
    final response = await _api.get(
      '${ApiConstants.apiPrefix}/following/${Uri.encodeComponent(userId)}/status',
    );
    return FollowStatus.fromJson(
      Map<String, dynamic>.from(_unwrap(response) as Map),
    );
  }

  /// The backend exposes one idempotent toggle endpoint. Read status first so
  /// callers can request a target state without accidentally toggling twice.
  Future<FollowStatus> setFollowing(String userId, bool shouldFollow) async {
    final current = await followStatus(userId);
    if (current.isFollowing == shouldFollow) return current;
    final response = await _api.post(
      '${ApiConstants.apiPrefix}/following/${Uri.encodeComponent(userId)}',
      null,
    );
    final result = FollowStatus.fromJson(
      Map<String, dynamic>.from(_unwrap(response) as Map),
    );
    if (result.isFollowing != shouldFollow) {
      throw const PeopleApiException('The follow status did not update.');
    }
    return result;
  }

  Future<PeoplePage> following({String? userId, int page = 1, int pageSize = 20}) =>
      _followList(userId, 'following', page, pageSize);

  Future<PeoplePage> followers({String? userId, int page = 1, int pageSize = 20}) =>
      _followList(userId, 'followers', page, pageSize);

  Future<PeoplePage> _followList(
    String? userId,
    String kind,
    int page,
    int pageSize,
  ) {
    final path = userId == null
        ? '$kind/me'
        : 'users/${Uri.encodeComponent(userId)}/$kind';
    final uri = Uri.parse('${ApiConstants.apiPrefix}/$path').replace(
      queryParameters: {'page': '$page', 'pageSize': '$pageSize'},
    );
    return _getPage(uri.toString());
  }

  dynamic _unwrap(http.Response response) {
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw PeopleApiException(
        _errorMessage(response),
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode == 204 || response.body.trim().isEmpty) return null;
    final decoded = jsonDecode(response.body);
    if (decoded is Map && decoded['success'] == true) return decoded['data'];
    if (decoded is Map && decoded.containsKey('data')) return decoded['data'];
    return decoded;
  }

  String _errorMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map) {
        final message = body['message'] ?? body['title'] ?? body['detail'];
        if (message != null) return message.toString();
      }
    } on FormatException {
      // Keep plain-text backend responses useful too.
    }
    return response.body.trim().isEmpty
        ? 'People request failed (HTTP ${response.statusCode}).'
        : response.body.trim();
  }
}
