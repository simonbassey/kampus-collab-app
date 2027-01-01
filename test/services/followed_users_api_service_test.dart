import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/services/api_service.dart';
import 'package:inkstryq/services/followed_users_api_service.dart';

void main() {
  test(
    'loads followed profile IDs from the documented current-user endpoint',
    () async {
      late Uri requested;
      final service = FollowedUsersApiService(
        apiService: ApiService(
          client: MockClient((request) async {
            requested = request.url;
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  {
                    'userId': 'd8722292-6fb6-45f8-92b8-3a9f299a9e83',
                    'profilePhotoUrl': 'https://example.test/profile.png',
                  },
                ],
              }),
              200,
            );
          }),
        ),
      );

      final users = await service.getCurrentUserFollowing();

      expect(requested.path, '/api/following/me');
      expect(requested.queryParameters, {'page': '1', 'pageSize': '100'});
      expect(users.single.userId, 'd8722292-6fb6-45f8-92b8-3a9f299a9e83');
      expect(users.single.profilePhotoUrl, 'https://example.test/profile.png');
    },
  );

  test('rejects an undocumented followed-user response shape', () async {
    final service = FollowedUsersApiService(
      apiService: ApiService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'success': true,
              'data': {'notItems': []},
            }),
            200,
          ),
        ),
      ),
    );

    await expectLater(service.getCurrentUserFollowing(), throwsFormatException);
  });

  test(
    'treats the contractually nullable data collection as no follows',
    () async {
      final service = FollowedUsersApiService(
        apiService: ApiService(
          client: MockClient(
            (_) async =>
                http.Response(jsonEncode({'success': true, 'data': null}), 200),
          ),
        ),
      );

      expect(await service.getCurrentUserFollowing(), isEmpty);
    },
  );
}
