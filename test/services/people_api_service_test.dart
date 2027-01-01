import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/services/api_service.dart';
import 'package:inkstryq/services/people_api_service.dart';

http.Response _ok(Object data) =>
    http.Response(jsonEncode({'success': true, 'data': data}), 200);

void main() {
  test('recommendations and search use authenticated paged people contracts', () async {
    final requests = <http.Request>[];
    final service = PeopleApiService(
      apiService: ApiService(
        client: MockClient((request) async {
          requests.add(request);
          return _ok({
            'items': [
              {
                'userId': 'person-1',
                'displayName': 'Alex User',
                'username': 'alex',
                'profilePhotoUrl': 'https://example.test/alex.png',
                'institutionName': 'North University',
                'isFollowing': true,
                'isFollower': true,
              },
            ],
            'page': request.url.queryParameters['page'] == '3' ? 3 : 0,
            'pageSize': 10,
            'totalCount': 11,
            'hasMore': request.url.queryParameters['page'] != '3',
          });
        }),
      ),
    );

    final suggestions = await service.recommendations();
    final results = await service.search('Alex U', page: 3);

    expect(requests[0].url.path, '/api/people/recommendations');
    expect(requests[0].url.queryParameters, {'page': '0'});
    expect(requests[1].url.path, '/api/people/search');
    expect(requests[1].url.queryParameters, {
      'q': 'Alex U',
      'page': '3',
      'pageSize': '20',
    });
    expect(suggestions.items.single.profilePhotoUrl, 'https://example.test/alex.png');
    expect(suggestions.items.single.institutionName, 'North University');
    expect(suggestions.items.single.isFollowing, isTrue);
    expect(suggestions.items.single.isFollower, isTrue);
    expect(suggestions.hasMore, isTrue);
    expect(results.page, 3);
    expect(results.hasMore, isFalse);
  });

  test('follow status and target-state toggle use canonical following routes', () async {
    var follows = false;
    final service = PeopleApiService(
      apiService: ApiService(
        client: MockClient((request) async {
          if (request.method == 'GET') {
            return _ok({
              'targetUserId': 'peer',
              'isFollowing': follows,
              'isFollower': true,
              'isMutual': follows,
            });
          }
          follows = !follows;
          return _ok({
            'targetUserId': 'peer',
            'isFollowing': follows,
            'isFollower': true,
            'isMutual': follows,
          });
        }),
      ),
    );

    final status = await service.setFollowing('peer', true);
    expect(status.isFollowing, isTrue);
    final unchanged = await service.setFollowing('peer', true);
    expect(unchanged.isFollowing, isTrue);
  });

  test('current and public follower lists include page parameters and public fields', () async {
    final paths = <Uri>[];
    final service = PeopleApiService(
      apiService: ApiService(
        client: MockClient((request) async {
          paths.add(request.url);
          return _ok({
            'items': [
              {
                'userId': 'person-2',
                'displayName': 'Casey',
                'username': 'casey',
                'avatarUrl': 'https://example.test/casey.png',
                'institutionAcronym': 'NU',
              },
            ],
            'page': 2,
            'pageSize': 20,
            'totalCount': 40,
            'hasMore': true,
          });
        }),
      ),
    );

    final current = await service.followers(page: 2);
    final publicList = await service.following(userId: 'profile-id', page: 2);
    expect(paths[0].path, '/api/followers/me');
    expect(paths[1].path, '/api/users/profile-id/following');
    expect(paths.first.queryParameters, {'page': '2', 'pageSize': '20'});
    expect(current.items.single.profilePhotoUrl, 'https://example.test/casey.png');
    expect(publicList.items.single.institutionAcronym, 'NU');
  });
}
