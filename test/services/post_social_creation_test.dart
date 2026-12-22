import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/services/api_service.dart';
import 'package:inkstryq/services/post_service.dart';

void main() {
  group('PostService social post creation', () {
    for (final statusCode in [200, 201, 204]) {
      test('repost treats HTTP $statusCode as successful', () async {
        final service = PostService(
          apiService: ApiService(
            client: MockClient((_) async => http.Response('', statusCode)),
          ),
        );

        final created = await service.createRepost('42');

        expect(created.postType.name, 'Repost');
      });
    }

    test('repost sends the complete request for 204 No Content', () async {
      late Map<String, dynamic> requestBody;
      final service = PostService(
        apiService: ApiService(
          client: MockClient((request) async {
            expect(request.method, 'POST');
            expect(request.url.path, '/api/posts');
            requestBody = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response('', 204);
          }),
        ),
      );

      final created = await service.createRepost('42');

      expect(created.postType.name, 'Repost');
      expect(requestBody, {
        'content': '',
        'contentType': 'Text',
        'mediaUrls': <String>[],
        'audience': 'Public',
        'parentId': 42,
        'postType': 'Repost',
        'mentions': <dynamic>[],
      });
    });

    test('quote sends non-empty content and parent ID', () async {
      late Map<String, dynamic> requestBody;
      final service = PostService(
        apiService: ApiService(
          client: MockClient((request) async {
            requestBody = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(jsonEncode({'data': {'id': 100}}), 201);
          }),
        ),
      );

      await service.createRepost('42', quote: 'My thoughts');

      expect(requestBody['content'], 'My thoughts');
      expect(requestBody['parentId'], 42);
      expect(requestBody['postType'], 'Quote');
      expect(requestBody['mentions'], isEmpty);
    });

    test('quote accepts HTTP 200 and 201 responses', () async {
      for (final statusCode in [200, 201]) {
        final service = PostService(
          apiService: ApiService(
            client: MockClient((_) async => http.Response('', statusCode)),
          ),
        );

        final created = await service.createRepost('42', quote: 'My thoughts');

        expect(created.postType.name, 'Quote');
        expect(created.content, 'My thoughts');
      }
    });

    test('repost and quote reject genuine failure responses', () async {
      for (final quote in <String?>[null, 'My thoughts']) {
        final service = PostService(
          apiService: ApiService(
            client: MockClient((_) async => http.Response('failed', 400)),
          ),
        );

        await expectLater(
          service.createRepost('42', quote: quote),
          throwsA(isA<Exception>()),
        );
      }
    });
  });
}
