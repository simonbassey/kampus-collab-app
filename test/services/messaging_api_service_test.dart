import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/constants/api.dart';
import 'package:inkstryq/services/api_service.dart';
import 'package:inkstryq/services/messaging_api_service.dart';

void main() {
  test('history uses backend cursor query and parses response DTO', () async {
    late Uri requested;
    final client = MockClient((request) async {
      requested = request.url;
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'messages': [
              {
                'id': 9,
                'chatId': 4,
                'senderId': 'u',
                'clientMessageId': null,
                'content': 'hello',
                'sentAt': '2026-12-30T20:00:00Z',
                'isDeleted': false,
                'deletedAt': null,
              },
            ],
            'olderCursor': 'cursor-old',
            'newerCursor': null,
            'hasOlder': true,
            'hasNewer': false,
          },
        }),
        200,
      );
    });
    final api = MessagingApiService(apiService: ApiService(client: client));
    final page = await api.history(4, before: 'abc', pageSize: 20);
    expect(requested.path, '/api/chats/4/messages');
    expect(requested.queryParameters, {'before': 'abc', 'pageSize': '20'});
    expect(page.messages.single.content, 'hello');
    expect(page.olderCursor, 'cursor-old');
  });

  test(
    'send posts exact required clientMessageId and content fields',
    () async {
      late Map<String, dynamic> payload;
      final client = MockClient((request) async {
        expect(request.url.path, '/api/chats/11/messages');
        payload = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 18,
              'chatId': 11,
              'senderId': 'u1',
              'clientMessageId': payload['clientMessageId'],
              'content': payload['content'],
              'sentAt': '2026-12-31T01:00:00Z',
              'isDeleted': false,
              'deletedAt': null,
            },
          }),
          201,
        );
      });
      final result = await MessagingApiService(
        apiService: ApiService(client: client),
      ).send(
        11,
        'hello',
        clientMessageId: '5a304178-7b77-4fe2-9335-32a3ae3e0f7e',
      );
      expect(payload, {
        'clientMessageId': '5a304178-7b77-4fe2-9335-32a3ae3e0f7e',
        'content': 'hello',
      });
      expect(result.id, 18);
    },
  );

  test('read state endpoint uses authenticated chat route', () async {
    final client = MockClient((request) async {
      expect(
        request.url.toString(),
        '${ApiConstants.apiPrefix}/chats/7/read-state',
      );
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'lastReadMessageId': 3,
            'lastReadAt': '2026-12-31T01:00:00Z',
            'unreadCount': 2,
          },
        }),
        200,
      );
    });
    final state = await MessagingApiService(
      apiService: ApiService(client: client),
    ).readState(7);
    expect(state.lastReadMessageId, 3);
    expect(state.unreadCount, 2);
  });

  test(
    'conversation list honors backend page contract and participant/latest DTOs',
    () async {
      late Uri requested;
      final client = MockClient((request) async {
        requested = request.url;
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'items': [
                {
                  'id': 42,
                  'name': null,
                  'isGroupChat': false,
                  'participants': [
                    {'id': 'self', 'firstName': 'A', 'lastName': 'User'},
                    {'id': 'peer', 'firstName': 'B', 'lastName': 'Person'},
                  ],
                  'latestMessage': {
                    'id': 8,
                    'senderId': 'peer',
                    'content': 'hi',
                    'sentAt': '2026-12-31T02:00:00Z',
                    'isDeleted': false,
                  },
                  'latestMessageAt': '2026-12-31T02:00:00Z',
                  'unreadCount': 1,
                },
              ],
              'totalCount': 21,
              'page': 2,
              'pageSize': 20,
              'hasMore': true,
            },
          }),
          200,
        );
      });
      final result = await MessagingApiService(
        apiService: ApiService(client: client),
      ).conversations(page: 2, pageSize: 20);
      expect(requested.path, '/api/chats');
      expect(requested.queryParameters, {'page': '2', 'pageSize': '20'});
      expect(result.items.single.latestMessage?.chatId, 42);
      expect(result.items.single.participants.last.displayName, 'B Person');
      expect(result.items.single.unreadCount, 1);
      expect(result.hasMore, true);
    },
  );

  test('create conversation posts the documented participant IDs', () async {
    late Map<String, dynamic> payload;
    final service = MessagingApiService(
      apiService: ApiService(
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/chats');
          payload = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('', 200);
        }),
      ),
    );

    await service.createConversation(
      participantIds: ['f59f4908-8c9b-4b44-9e2b-51ff06b3a351'],
    );

    expect(payload, {
      'participantIds': ['f59f4908-8c9b-4b44-9e2b-51ff06b3a351'],
    });
  });

  test(
    'device registration and delivery acknowledgement use exact contracts',
    () async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/api/devices') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'id': 5,
                'installationId': 'f92e4d14-8bb4-49b8-b5c4-ff972f919ce0',
                'type': 'Mobile',
                'platform': 'Android',
                'registeredAt': '2026-12-31T00:00:00Z',
                'isOnline': false,
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'chatId': 42,
                'messageId': 8,
                'recipientUserId': 'self',
                'deliveredAt': '2026-12-31T02:01:00Z',
                'readAt': null,
                'isDelivered': true,
                'isRead': false,
              },
            ],
          }),
          200,
        );
      });
      final api = MessagingApiService(apiService: ApiService(client: client));
      final device = await api.registerDevice(
        installationId: 'f92e4d14-8bb4-49b8-b5c4-ff972f919ce0',
        token: 'fcm-token-value-that-is-long-enough',
        isIos: false,
      );
      final receipts = await api.acknowledgeDelivered(
        42,
        device.installationId!,
        [8],
      );
      expect(jsonDecode(requests.first.body), {
        'installationId': device.installationId,
        'type': 'Mobile',
        'platform': 'Android',
        'fcmToken': 'fcm-token-value-that-is-long-enough',
      });
      expect(
        requests.last.url.path,
        '/api/chats/42/messages/delivery-receipts',
      );
      expect(jsonDecode(requests.last.body), {
        'installationId': device.installationId,
        'messageIds': [8],
      });
      expect(receipts.single.isDelivered, true);
      expect(receipts.single.isRead, false);
      expect(receipts.single.readAt, isNull);
    },
  );
}
