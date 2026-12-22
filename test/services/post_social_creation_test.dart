import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/services/api_service.dart';
import 'package:inkstryq/services/post_service.dart';

void main() {
  group('PostService social post creation', () {
    test('repost sends the complete request and accepts any 2xx response', () async {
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
  });
}
