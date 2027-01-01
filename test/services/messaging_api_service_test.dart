import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkstryq/constants/api.dart';
import 'package:inkstryq/controllers/auth_controller.dart';
import 'package:inkstryq/services/api_service.dart';
import 'package:inkstryq/services/auth_service.dart';
import 'package:inkstryq/services/messaging_api_service.dart';
import 'package:get/get.dart';

class _UploadAuthService extends AuthService {
  @override
  Future<String?> getToken() async => 'test-upload-token';
}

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

  test(
    'send creates an attachment-only message with an idempotency key',
    () async {
      late Map<String, dynamic> payload;
      final result = await MessagingApiService(
        apiService: ApiService(
          client: MockClient((request) async {
            payload = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'id': 19,
                  'chatId': 11,
                  'senderId': 'u1',
                  'clientMessageId': payload['clientMessageId'],
                  'content': '',
                  'sentAt': '2026-12-31T01:00:00Z',
                  'isDeleted': false,
                },
              }),
              201,
            );
          }),
        ),
      ).send(
        11,
        '',
        clientMessageId: '9a304178-7b77-4fe2-9335-32a3ae3e0f7e',
        attachmentOnly: true,
      );
      expect(payload, {
        'clientMessageId': '9a304178-7b77-4fe2-9335-32a3ae3e0f7e',
        'content': '',
        'isAttachmentOnly': true,
      });
      expect(result.id, 19);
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

  test('current user ID comes from the authenticated profile DTO', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/profile/me');
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {'userId': 'profile-user-id'},
        }),
        200,
      );
    });
    expect(
      await MessagingApiService(
        apiService: ApiService(client: client),
      ).currentUserId(),
      'profile-user-id',
    );
  });

  test(
    'attachment upload posts multipart file and parses persisted DTO',
    () async {
      final file = File('${Directory.systemTemp.path}/messaging-test.pdf');
      await file.writeAsBytes([37, 80, 68, 70]);
      Get.put(
        AuthController(
          authService: _UploadAuthService(),
          restoreSessionOnInit: false,
        ),
      );
      try {
        final client = MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.origin, Uri.parse(ApiConstants.baseUrl).origin);
          expect(request.url.path, '/api/chats/11/messages/18/attachments');
          expect(request.headers['authorization'], 'Bearer test-upload-token');
          expect(
            request.headers['content-type'],
            startsWith('multipart/form-data;'),
          );
          expect(request.headers['accept'], 'application/json');
          final body = utf8.decode(request.bodyBytes);
          expect(body, contains('name="file"'));
          expect(body, contains('filename="notes.pdf"'));
          return http.Response(
            jsonEncode({
              'id': 24,
              'messageId': 18,
              'fileName': 'notes.pdf',
              'fileType': 'Document',
              'fileSize': 4,
              'contentType': 'application/pdf',
            }),
            201,
          );
        });
        final result = await MessagingApiService(
          apiService: ApiService(client: client),
        ).uploadAttachment(11, 18, file, fileName: 'notes.pdf');
        expect(result.id, 24);
        expect(result.messageId, 18);
        expect(result.contentType, 'application/pdf');
      } finally {
        await file.delete();
        await Get.delete<AuthController>(force: true);
      }
    },
  );

  test('attachment upload failure is surfaced as a failed response', () async {
    final file = File('${Directory.systemTemp.path}/messaging-test.pdf');
    await file.writeAsBytes([37, 80, 68, 70]);
    try {
      final service = MessagingApiService(
        apiService: ApiService(
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({'message': 'Storage rejected the file.'}),
              503,
            ),
          ),
        ),
      );
      await expectLater(
        service.uploadAttachment(11, 18, file),
        throwsA(
          isA<MessagingApiException>().having(
            (error) => error.message,
            'message',
            contains('Storage rejected'),
          ),
        ),
      );
    } finally {
      await file.delete();
    }
  });

  test('attachment upload reports backend bare-string validation errors', () async {
    final file = File('${Directory.systemTemp.path}/messaging-test.pdf');
    await file.writeAsBytes([37, 80, 68, 70]);
    try {
      final service = MessagingApiService(
        apiService: ApiService(
          client: MockClient(
            (_) async => http.Response(
              jsonEncode('Attachment content signature does not match its declared type.'),
              400,
            ),
          ),
        ),
      );
      await expectLater(
        service.uploadAttachment(11, 18, file),
        throwsA(
          isA<MessagingApiException>().having(
            (error) => error.message,
            'message',
            contains('signature does not match'),
          ),
        ),
      );
    } finally {
      await file.delete();
    }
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

  test('conversation creation distinguishes a message request from a chat', () async {
    late Map<String, dynamic> payload;
    final service = MessagingApiService(
      apiService: ApiService(
        client: MockClient((request) async {
          payload = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'isRequest': true,
                'messageRequest': {
                  'id': 71,
                  'senderId': 'sender',
                  'recipientId': 'recipient',
                  'status': 'Pending',
                  'initialMessage': 'Hello there',
                  'requestedAt': '2027-01-01T10:00:00Z',
                  'resolvedAt': null,
                },
              },
            }),
            201,
          );
        }),
      ),
    );

    final result = await service.initiateConversation(
      participantIds: ['recipient'],
      initialMessage: 'Hello there',
      initialMessageClientId: 'request-id',
    );
    expect(result.isRequest, isTrue);
    expect(result.messageRequest?.id, 71);
    expect(payload['initialMessage'], 'Hello there');
    expect(payload['initialMessageClientId'], 'request-id');
  });

  test('conversation creation parses a direct chat outcome', () async {
    final service = MessagingApiService(
      apiService: ApiService(
        client: MockClient((_) async => http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'isRequest': false,
              'chat': {'id': 93, 'name': 'Direct chat', 'participantIds': ['peer']},
            },
          }),
          201,
        )),
      ),
    );
    final result = await service.initiateConversation(
      participantIds: ['peer'],
      initialMessage: 'Hello',
      initialMessageClientId: 'client-id',
    );
    expect(result.isRequest, isFalse);
    expect(result.chatId, 93);
  });

  test('requests, privacy, and block endpoints match backend routes', () async {
    final requests = <http.Request>[];
    final service = MessagingApiService(
      apiService: ApiService(
        client: MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/messaging/privacy') &&
              request.method == 'GET') {
            return http.Response(
              jsonEncode({'success': true, 'data': {'privacy': 'Everyone'}}),
              200,
            );
          }
          if (request.url.path.endsWith('/messaging/privacy')) {
            expect(jsonDecode(request.body), {'privacy': 'Nobody'});
            return http.Response(
              jsonEncode({'success': true, 'data': {'privacy': 'Nobody'}}),
              200,
            );
          }
          if (request.method == 'DELETE') return http.Response('', 204);
          if (request.url.path.endsWith('/message-requests/8/accept')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'id': 8,
                  'senderId': 'sender',
                  'recipientId': 'recipient',
                  'status': 'Accepted',
                  'initialMessage': 'Hi',
                  'requestedAt': '2027-01-01T10:00:00Z',
                  'resolvedAt': '2027-01-01T10:01:00Z',
                },
              }),
              200,
            );
          }
          if (request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'items': [
                    {
                      'id': 8,
                      'senderId': 'sender',
                      'recipientId': 'recipient',
                      'status': 'Pending',
                      'initialMessage': 'Hi',
                      'requestedAt': '2027-01-01T10:00:00Z',
                      'resolvedAt': null,
                    },
                  ],
                  'page': 0,
                  'pageSize': 20,
                  'totalCount': 1,
                  'hasMore': false,
                },
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({'success': true, 'data': {'message': 'ok'}}),
            200,
          );
        }),
      ),
    );

    expect((await service.incomingRequests()).items.single.id, 8);
    expect((await service.messagingPrivacy()).privacy, 'Everyone');
    expect((await service.updateMessagingPrivacy('Nobody')).privacy, 'Nobody');
    await service.blockUser('blocked-user');
    await service.unblockUser('blocked-user');
    await service.resolveRequest(8, 'accept');
    expect(requests.map((request) => request.url.path), [
      '/api/message-requests/incoming',
      '/api/messaging/privacy',
      '/api/messaging/privacy',
      '/api/messaging/blocks',
      '/api/messaging/blocks/blocked-user',
      '/api/message-requests/8/accept',
    ]);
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
