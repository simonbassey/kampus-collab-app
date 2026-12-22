import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api.dart';
import '../models/student_profile_model.dart';
import '../models/person_recommendation_model.dart';
import 'authenticated_http_client.dart';
import 'auth_token_store.dart';

class StudentProfileService {
  final String baseUrl = ApiConstants.baseUrl;

  // Helper method to get the auth token
  Future<String?> getAuthToken() async {
    return AuthTokenStore.getAccessToken();
  }

  String _responseError(http.Response response) {
    var message = response.body.trim();
    try {
      final body = jsonDecode(message);
      if (body is Map<String, dynamic>) {
        message =
            (body['message'] ?? body['title'] ?? body['detail'] ?? message)
                .toString();
        if (body['errors'] != null) message = '$message (${body['errors']})';
      }
    } catch (_) {}
    if (message.isEmpty) message = 'No error message returned by server';
    return 'HTTP ${response.statusCode}: $message';
  }

  Future<({List<PersonRecommendationModel> people, bool hasMore})>
  getPeopleRecommendations({int page = 0}) async {
    final uri = Uri.parse(ApiConstants.peopleRecommendations)
        .replace(queryParameters: {'page': '$page'});
    final response = await AuthenticatedHttpClient.instance.get(
      uri,
      headers: await _authHeaders(),
    );
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw Exception(_responseError(response));
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) throw const FormatException('Invalid recommendations response');
    final envelope = decoded['data'] is Map ? decoded['data'] as Map : decoded;
    final rawItems = envelope['items'] ?? envelope['results'] ?? envelope['users'] ?? envelope['content'] ?? (decoded['data'] is List ? decoded['data'] : null);
    if (rawItems is! List) throw const FormatException('Invalid recommendations page');
    final people = rawItems.whereType<Map>().map((item) =>
      PersonRecommendationModel.fromJson(Map<String, dynamic>.from(item)))
      .where((person) => person.userId.isNotEmpty).toList();
    final currentPage = envelope['page'] ?? envelope['pageNumber'] ?? page;
    final hasMore = envelope['hasNext'] == true || envelope['hasMore'] == true ||
        (envelope['totalPages'] is num && currentPage is num &&
         currentPage + 1 < (envelope['totalPages'] as num)) ||
        (envelope['totalCount'] is num && envelope['pageSize'] is num && currentPage is num &&
         (currentPage + 1) * (envelope['pageSize'] as num) < (envelope['totalCount'] as num));
    return (people: people, hasMore: hasMore);
  }

  Future<bool> followUser(String userId) async {
    final url = ApiConstants.followUser.replaceFirst(
      '{userId}',
      Uri.encodeComponent(userId),
    );
    final response = await AuthenticatedHttpClient.instance.post(
      Uri.parse(url),
      headers: await _authHeaders(),
    );
    return _isSuccessfulFollowResponse(response);
  }

  Future<bool> unfollowUser(String userId) async {
    final url = ApiConstants.unfollowUser.replaceFirst(
      '{userId}',
      Uri.encodeComponent(userId),
    );
    final response = await AuthenticatedHttpClient.instance.delete(
      Uri.parse(url),
      headers: await _authHeaders(),
    );
    return _isSuccessfulFollowResponse(response);
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found');
    }
    return {'Accept': 'application/json', 'Authorization': 'Bearer $token'};
  }

  bool _isSuccessfulFollowResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_responseError(response));
    }
    if (response.body.isEmpty) return true;
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic> && body['success'] == false) {
        throw Exception(body['message'] ?? 'Follow request failed');
      }
    } on FormatException {
      // Some successful endpoints return plain text or an empty body.
    }
    return true;
  }

  Future<void> setUsername(String username) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found');
    }
    final url = ApiConstants.setUsername.replaceFirst(
      '{username}',
      Uri.encodeComponent(username.trim()),
    );
    final response = await AuthenticatedHttpClient.instance.post(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token'},
    );
    print('POST $url => ${response.statusCode}: ${response.body}');
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_responseError(response));
    }
    if (response.body.isNotEmpty) {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic> && body['success'] == false) {
        throw Exception(body['message'] ?? 'Username update failed');
      }
    }
  }

  // Update profile using the new /api/profile/me endpoint
  Future<StudentProfileModel> updateUserProfile(
    Map<String, dynamic> profileData,
  ) async {
    print('Updating profile with data: $profileData');

    try {
      final token = await getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final putApiUrl = ApiConstants.getCurrentUserProfile;
      print('PUT $putApiUrl payload: ${jsonEncode(profileData)}');
      final response = await AuthenticatedHttpClient.instance.put(
        Uri.parse(putApiUrl),
        headers: headers,
        body: jsonEncode(profileData),
      );

      print('Update API Response Status Code: ${response.statusCode}');
      print('Update API Response Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isNotEmpty) {
          try {
            final jsonResponse = jsonDecode(response.body);
            if (jsonResponse is Map<String, dynamic>) {
              if (jsonResponse['success'] == false) {
                throw Exception(_responseError(response));
              }
              final data = jsonResponse['data'];
              if (data is Map<String, dynamic>) {
                return StudentProfileModel.fromJson(data);
              }
            }
            throw FormatException(
              'Unexpected profile update response: ${response.body}',
            );
          } catch (e) {
            if (e.toString().contains('HTTP ${response.statusCode}:')) rethrow;
            print('Error parsing PUT response: $e');
            print('PUT Response body: ${response.body}');
            throw Exception('Failed to parse response: $e');
          }
        } else {
          throw Exception('Empty response received from server');
        }
      } else {
        throw Exception(_responseError(response));
      }
    } catch (e, stackTrace) {
      print(
        'Exception updating profile (PUT /api/profile/me): $e\n$stackTrace',
      );
      rethrow;
    }
  }

  // Get a student profile by ID
  Future<StudentProfileModel> getProfileById(int id) async {
    // Get the auth token
    final token = await getAuthToken();

    final response = await AuthenticatedHttpClient.instance.get(
      Uri.parse('$baseUrl/api/StudentProfiles/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      return StudentProfileModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load profile: ${response.body}');
    }
  }

  // Get all student profiles - legacy method
  Future<List<StudentProfileModel>> getAllProfiles() async {
    // Use the known working endpoint instead of legacy endpoint
    // Note: This doesn't actually return all profiles, but we're adapting to the available API
    final workingUrl = '${ApiConstants.baseUrl}/api/profile/me';
    print('Fetching profile from: $workingUrl');

    try {
      // Get the auth token
      final token = await getAuthToken();
      print('Auth token: ${token != null ? 'Present' : 'Not found'}');

      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      print('Request headers: $headers');

      print('REQUEST TYPE: GET - Fetching profile');
      final response = await AuthenticatedHttpClient.instance.get(
        Uri.parse(workingUrl),
        headers: headers,
      );

      print('API Response Status Code: ${response.statusCode}');
      print('API Response Body Length: ${response.body.length}');

      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        if (response.body.isNotEmpty) {
          try {
            final jsonResponse = jsonDecode(response.body);
            if (jsonResponse['success'] == true &&
                jsonResponse['data'] != null) {
              final profileJson = jsonResponse['data'];
              print(
                'Successfully fetched profile for: ${profileJson['email'] ?? 'unknown'}',
              );
              // Return as a list containing just the current user's profile
              return [StudentProfileModel.fromJson(profileJson)];
            } else {
              print('API response format unexpected: ${response.body}');
              return [];
            }
          } catch (e) {
            print('Error parsing profile response: $e');
            print('Profile Response body: ${response.body}');
            return [];
          }
        } else {
          print('Response body is empty even though status code is 200');
          return [];
        }
      } else {
        print(
          'Failed to load profile with status code: ${response.statusCode}',
        );
        throw Exception('Failed to load profile: ${response.body}');
      }
    } catch (e) {
      print('Exception during API call: $e');
      rethrow;
    }
  }

  // Get the current user's profile using the new endpoint
  Future<StudentProfileModel> getCurrentUserProfile() async {
    print(
      'Fetching current user profile from: ${ApiConstants.getCurrentUserProfile}',
    );

    try {
      final token = await getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      print('REQUEST TYPE: GET - Fetching current user profile');
      final response = await AuthenticatedHttpClient.instance.get(
        Uri.parse(ApiConstants.getCurrentUserProfile),
        headers: headers,
      );

      print('API Response Status Code: ${response.statusCode}');

      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        if (response.body.isNotEmpty) {
          return StudentProfileModel.fromJson(
            jsonDecode(response.body)['data'],
          );
        } else {
          throw Exception('Empty response received from server');
        }
      } else {
        throw Exception(
          'Failed to load current user profile: ${response.body}',
        );
      }
    } catch (e) {
      print('Exception fetching current user profile: $e');
      rethrow;
    }
  }

  // Get a user's public profile by userId
  Future<StudentProfileModel> getUserProfileById(String userId) async {
    final endpoint = ApiConstants.getUserProfileById.replaceAll(
      '{userId}',
      userId,
    );
    print('Fetching user profile from: $endpoint');

    try {
      final token = await getAuthToken();

      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      print('Request headers: $token');

      final response = await AuthenticatedHttpClient.instance.get(
        Uri.parse(endpoint),
        headers: headers,
      );

      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        if (response.body.isNotEmpty) {
          final decoded = jsonDecode(response.body);
          final data = decoded is Map<String, dynamic> && decoded['data'] is Map
              ? Map<String, dynamic>.from(decoded['data'])
              : Map<String, dynamic>.from(decoded as Map);
          return StudentProfileModel.fromJson(data);
        } else {
          throw Exception('Empty response received from server');
        }
      } else {
        throw Exception('Failed to load user profile: ${response.body}');
      }
    } catch (e) {
      print('Exception fetching user profile: $e');
      rethrow;
    }
  }

  // Update a student profile
  Future<StudentProfileModel> updateProfile(
    String id,
    StudentProfileModel profile,
  ) async {
    // Get the auth token
    final token = await getAuthToken();

    print(
      'REQUEST TYPE: PUT - Updating profile using legacy endpoint (not recommended)',
    );
    final response = await AuthenticatedHttpClient.instance.put(
      Uri.parse('${ApiConstants.baseUrl}/api/StudentProfiles/update/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(profile.toUpdateJson()),
    );

    if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      return StudentProfileModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update profile: ${response.body}');
    }
  }

  // Delete a student profile
  Future<bool> deleteProfile(String id) async {
    // Get the auth token
    final token = await getAuthToken();

    final response = await AuthenticatedHttpClient.instance.delete(
      Uri.parse('$baseUrl/api/StudentProfiles/delete/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      return true;
    } else {
      throw Exception('Failed to delete profile: ${response.body}');
    }
  }

  // Update academic profile details (institution, course, year of study)
  Future<StudentProfileModel> updateAcademicProfile({
    required int institutionId,
    required int departmentOrProgramId,
    required int yearOfStudy,
  }) async {
    print(
      'Updating academic profile with data: institutionId=$institutionId, programId=$departmentOrProgramId, yearOfStudy=$yearOfStudy',
    );

    try {
      final token = await getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final Map<String, dynamic> requestBody = {
        'institutionId': institutionId,
        'departmentOrProgramId': departmentOrProgramId,
        'yearOfStudy': yearOfStudy,
      };

      print('REQUEST TYPE: POST - Creating academic profile');
      print(
        'Academic profile create URL: ${ApiConstants.createAcademicProfile}',
      );
      print('Academic profile create body: ${jsonEncode(requestBody)}');

      final response = await AuthenticatedHttpClient.instance.post(
        Uri.parse(ApiConstants.createAcademicProfile),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      print('Academic profile create response status: ${response.statusCode}');
      print('Academic profile create response body: ${response.body}');

      // API returns 204 No Content on success
      if (ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
        print('Academic profile created successfully');
        // The write succeeded. A profile refresh is best-effort so a transient
        // GET failure cannot make the user repeat an already-applied update.
        try {
          return await getCurrentUserProfile();
        } catch (e, stackTrace) {
          print(
            'Academic update succeeded but profile refresh failed: $e\n$stackTrace',
          );
          return StudentProfileModel();
        }
      } else {
        throw Exception(_responseError(response));
      }
    } catch (e) {
      print('Exception updating academic profile: $e');
      rethrow;
    }
  }
}
