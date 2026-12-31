import 'dart:convert';

import 'package:inkstryq/constants/api.dart';
import 'package:inkstryq/models/vault_resource_model.dart';
import 'package:inkstryq/services/api_service.dart';

class VaultApiException implements Exception {
  const VaultApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class VaultApiService {
  VaultApiService({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<VaultPagedResources> listResources({
    String? search,
    String? category,
    String? courseCode,
    int? examYear,
    int? programmeId,
    String? academicSession,
    String? tag,
    int page = 0,
    int pageSize = 20,
  }) async {
    if (page < 0 || pageSize < 1) {
      throw ArgumentError('Page must be non-negative and pageSize positive.');
    }
    final query = <String, String>{'page': '$page', 'pageSize': '$pageSize'};
    void add(String key, Object? value) {
      if (value != null && value.toString().trim().isNotEmpty) {
        query[key] = value.toString();
      }
    }

    add('search', search);
    add('category', category);
    add('courseCode', courseCode);
    add('examYear', examYear);
    add('programmeId', programmeId);
    add('academicSession', academicSession);
    add('tag', tag);
    final uri = Uri.parse(
      ApiConstants.vaultResources,
    ).replace(queryParameters: query);
    final response = await _apiService.get(uri.toString());
    final data = _readData(response.statusCode, response.body);
    if (data is! Map) {
      throw const FormatException('Invalid Vault resource list response');
    }
    return VaultPagedResources.fromJson(Map<String, dynamic>.from(data));
  }

  Future<VaultResourceModel> getResource(int id) async {
    if (id <= 0) throw ArgumentError.value(id, 'id', 'Must be positive');
    final path = ApiConstants.vaultResourceById.replaceFirst('{id}', '$id');
    final response = await _apiService.get(path);
    final data = _readData(response.statusCode, response.body);
    if (data is! Map) {
      throw const FormatException('Invalid Vault resource response');
    }
    return VaultResourceModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<VaultFileAccessModel> getFileAccess(int id) async {
    if (id <= 0) throw ArgumentError.value(id, 'id', 'Must be positive');
    final path = ApiConstants.vaultFileAccess.replaceFirst('{id}', '$id');
    final response = await _apiService.get(path);
    final data = _readData(response.statusCode, response.body);
    if (data is! Map) {
      throw const FormatException('Invalid Vault file-access response');
    }
    return VaultFileAccessModel.fromJson(Map<String, dynamic>.from(data));
  }

  dynamic _readData(int statusCode, String body) {
    dynamic decoded;
    if (body.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        if (ApiConstants.isSuccessfulStatusCode(statusCode)) rethrow;
      }
    }
    if (!ApiConstants.isSuccessfulStatusCode(statusCode)) {
      final message =
          decoded is Map && decoded['message'] is String
              ? decoded['message'] as String
              : switch (statusCode) {
                401 => 'Session expired. Please log in again.',
                403 => 'You do not have access to this Vault resource.',
                404 => 'Vault resource not found.',
                _ => 'Vault request failed (HTTP $statusCode).',
              };
      throw VaultApiException(message, statusCode: statusCode);
    }
    if (decoded is! Map ||
        decoded['success'] != true ||
        !decoded.containsKey('data')) {
      throw const FormatException('Invalid Vault API response envelope');
    }
    return decoded['data'];
  }
}
