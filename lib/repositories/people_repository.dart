import '../models/people_models.dart';
import '../services/people_api_service.dart';

class PeopleRepository {
  PeopleRepository({PeopleApiService? apiService})
    : _api = apiService ?? PeopleApiService();

  final PeopleApiService _api;

  Future<PeoplePage> load({String query = '', int page = 0}) =>
      query.trim().isEmpty
          ? _api.recommendations(page: page)
          : _api.search(query, page: page);
  Future<FollowStatus> followStatus(String userId) => _api.followStatus(userId);
  Future<FollowStatus> setFollowing(String userId, bool value) =>
      _api.setFollowing(userId, value);
  Future<PeoplePage> followers({String? userId, int page = 1}) =>
      _api.followers(userId: userId, page: page);
  Future<PeoplePage> following({String? userId, int page = 1}) =>
      _api.following(userId: userId, page: page);
}
