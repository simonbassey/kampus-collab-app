import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:inkstryq/controllers/messaging_controller.dart';
import 'package:inkstryq/models/messaging_models.dart';
import 'package:inkstryq/repositories/messaging_repository.dart';
import 'package:inkstryq/services/messaging_installation_service.dart';
import 'package:inkstryq/services/messaging_realtime_service.dart';

class _Repository extends MessagingRepository {
  final sent = <String>[];
  final acknowledgements = <List<int>>[];
  final deferredSends = <String, Completer<ChatMessage>>{};
  @override
  Future<ConversationPage> conversations({
    int page = 1,
    int pageSize = 20,
  }) async => ConversationPage(
    items: [
      ConversationListItem(
        id: page,
        isGroupChat: false,
        participants: const [
          ConversationParticipant(id: 'me', firstName: 'My', lastName: 'Name'),
          ConversationParticipant(id: 'peer', firstName: 'Peer'),
        ],
        unreadCount: page,
      ),
    ],
    totalCount: 2,
    page: page,
    pageSize: pageSize,
    hasMore: page < 2,
  );
  @override
  Future<ChatMessagePage> history(
    int chatId, {
    String? before,
    String? after,
    int pageSize = 50,
  }) async => ChatMessagePage(
    messages: [
      ChatMessage(
        id: before == null ? 2 : 1,
        chatId: chatId,
        senderId: 'peer',
        content: before == null ? 'new' : 'older',
        sentAt: _time,
        isDeleted: false,
      ),
    ],
    olderCursor: before == null ? 'older' : null,
    newerCursor: null,
    hasOlder: before == null,
    hasNewer: false,
  );
  @override
  Future<ChatReadState> readState(int chatId) async => const ChatReadState();
  @override
  Future<ChatReadState> markRead(int chatId, int messageId) async =>
      ChatReadState(lastReadMessageId: messageId);
  @override
  Future<List<MessageReceipt>> acknowledgeDelivered(
    int chatId,
    String installationId,
    List<int> messageIds,
  ) async {
    acknowledgements.add(messageIds);
    return messageIds
        .map(
          (id) => MessageReceipt(
            chatId: chatId,
            messageId: id,
            recipientUserId: 'me',
            deliveredAt: _time,
            readAt: null,
            isDelivered: true,
            isRead: false,
          ),
        )
        .toList();
  }

  @override
  Future<List<MessageReceipt>> deliveryReceipts(
    int chatId,
    int messageId,
  ) async => [
    MessageReceipt(
      chatId: chatId,
      messageId: messageId,
      recipientUserId: 'peer',
      deliveredAt: _time,
      readAt: null,
      isDelivered: true,
      isRead: false,
    ),
  ];
  @override
  Future<ChatMessage> send(
    int chatId,
    String content, {
    String? clientMessageId,
    bool attachmentOnly = false,
  }) async {
    sent.add(content);
    final deferred = deferredSends[content];
    if (deferred != null) return deferred.future;
    return ChatMessage(
      id: 3,
      chatId: chatId,
      senderId: 'me',
      content: content,
      sentAt: _time,
      isDeleted: false,
    );
  }
}

class _NewConversationRepository extends MessagingRepository {
  _NewConversationRepository({required this.items});

  final List<ConversationListItem> items;
  final createdParticipantIds = <List<String>>[];
  bool publishCreatedConversation = true;

  @override
  Future<ConversationPage> conversations({
    int page = 1,
    int pageSize = 20,
  }) async {
    final start = (page - 1) * pageSize;
    final end =
        start + pageSize < items.length ? start + pageSize : items.length;
    final pageItems =
        start >= items.length
            ? <ConversationListItem>[]
            : items.sublist(start, end);
    return ConversationPage(
      items: pageItems,
      totalCount: items.length,
      page: page,
      pageSize: pageSize,
      hasMore: end < items.length,
    );
  }

  @override
  Future<void> createConversation({
    required List<String> participantIds,
    String? title,
  }) async {
    createdParticipantIds.add(participantIds);
    if (publishCreatedConversation) {
      items.add(
        ConversationListItem(
          id: 99,
          isGroupChat: false,
          participants: [
            const ConversationParticipant(id: 'me'),
            ConversationParticipant(id: participantIds.single),
          ],
          unreadCount: 0,
        ),
      );
    }
  }
}

class _Installation extends MessagingInstallationService {
  @override
  Future<String?> currentUserId() async => 'me';
  @override
  Future<String?> registeredInstallationId() async => 'installed-device';
}

class _Realtime extends MessagingRealtimeService {
  String? connectedInstallation;
  final receiptEvents = StreamController<MessageReceipt>.broadcast();
  @override
  Stream<MessageReceipt> get receipts => receiptEvents.stream;
  @override
  Future<void> connect({
    required int chatId,
    required String installationId,
  }) async {
    connectedInstallation = installationId;
  }

  @override
  Future<void> dispose() async => receiptEvents.close();
}

final _time = DateTime.utc(2026, 12, 31);

void main() {
  setUp(() => Get.testMode = true);
  tearDown(Get.reset);
  test(
    'loads history, marks read, idempotently acknowledges incoming and paginates',
    () async {
      final repo = _Repository();
      final controller = MessagingController(
        repository: repo,
        installation: _Installation(),
      );
      await controller.openChat(2);
      expect(controller.messages.single.content, 'new');
      expect(controller.readState.value.lastReadMessageId, 2);
      expect(repo.acknowledgements, [
        [2],
      ]);
      await controller.loadOlder();
      expect(repo.acknowledgements, [
        [2],
        [1],
      ]);
      expect(controller.messages.map((m) => m.content), ['older', 'new']);
      expect(controller.hasOlder.value, false);
      expect(await controller.send(' reply '), true);
      expect(repo.sent.single, 'reply');
      await Future<void>.delayed(Duration.zero);
      expect(controller.messageStatus(3, recipientCount: 1), 'Delivered');
    },
  );

  test(
    'loads backend conversation pages and uses stored registered installation for SignalR',
    () async {
      final repo = _Repository();
      final controller = MessagingController(
        repository: repo,
        installation: _Installation(),
      );
      await controller.loadConversations();
      expect(
        controller.conversations.single.participants.last.displayName,
        'Peer',
      );
      await controller.loadConversations();
      expect(controller.conversations.length, 2);
      expect(controller.hasMoreConversations.value, false);
      final realtime = _Realtime();
      final withRealtime = MessagingController(
        repository: repo,
        installation: _Installation(),
        realtime: realtime,
      );
      await withRealtime.openChat(2);
      expect(realtime.connectedInstallation, 'installed-device');
      await withRealtime.send('my message');
      realtime.receiptEvents.add(
        MessageReceipt(
          chatId: 2,
          messageId: 3,
          recipientUserId: 'peer',
          deliveredAt: _time,
          readAt: null,
          isDelivered: true,
          isRead: false,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(withRealtime.messageStatus(3, recipientCount: 1), 'Delivered');
      realtime.receiptEvents.add(
        MessageReceipt(
          chatId: 2,
          messageId: 3,
          recipientUserId: 'peer',
          deliveredAt: _time,
          readAt: null,
          isDelivered: true,
          isRead: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(withRealtime.messageStatus(3, recipientCount: 1), 'Read');
      await realtime.dispose();
    },
  );

  test('optimistic messages reconcile once and keep their send order', () async {
    final repo = _Repository();
    final firstResponse = Completer<ChatMessage>();
    final secondResponse = Completer<ChatMessage>();
    repo.deferredSends['first'] = firstResponse;
    repo.deferredSends['second'] = secondResponse;
    final controller = MessagingController(
      repository: repo,
      installation: _Installation(),
    );
    await controller.openChat(2);

    final first = controller.sendMessage(
      'first',
      clientMessageId: 'first-client-id',
    );
    final second = controller.sendMessage(
      'second',
      clientMessageId: 'second-client-id',
    );
    expect(
      controller.messages
          .where((message) => message.senderId == 'me')
          .map((message) => message.content),
      ['first', 'second'],
    );

    final secondServerMessage = ChatMessage(
      id: 4,
      chatId: 2,
      senderId: 'me',
      clientMessageId: 'second-client-id',
      content: 'second',
      sentAt: _time,
      isDeleted: false,
    );
    controller.addRealtimeMessage(secondServerMessage);
    secondResponse.complete(secondServerMessage);
    firstResponse.complete(
      ChatMessage(
        id: 3,
        chatId: 2,
        senderId: 'me',
        clientMessageId: 'first-client-id',
        content: 'first',
        sentAt: _time,
        isDeleted: false,
      ),
    );
    await Future.wait([first, second]);

    expect(controller.messages.where((message) => message.senderId == 'me'),
        hasLength(2));
    await controller.openChat(2);
    expect(
      controller.messages
          .where((message) => message.senderId == 'me')
          .map((message) => message.content),
      ['first', 'second'],
    );
  });

  test(
    'opens an existing direct conversation without creating a duplicate',
    () async {
      final repository = _NewConversationRepository(
        items: [
          ConversationListItem(
            id: 12,
            isGroupChat: false,
            participants: const [
              ConversationParticipant(id: 'me'),
              ConversationParticipant(id: 'followed-user'),
            ],
            unreadCount: 0,
          ),
        ],
      );
      final controller = MessagingController(
        repository: repository,
        installation: _Installation(),
      );

      final conversation = await controller.openOrCreateDirectConversation(
        'followed-user',
      );

      expect(conversation.id, 12);
      expect(repository.createdParticipantIds, isEmpty);
    },
  );

  test(
    'creates a supported conversation and resolves its ID from the list',
    () async {
      final repository = _NewConversationRepository(items: []);
      final controller = MessagingController(
        repository: repository,
        installation: _Installation(),
      );

      final conversation = await controller.openOrCreateDirectConversation(
        'new-user',
      );

      expect(conversation.id, 99);
      expect(repository.createdParticipantIds, [
        ['new-user'],
      ]);
    },
  );

  test(
    'does not repeat a successful create when the list cannot resolve it',
    () async {
      final repository = _NewConversationRepository(items: [])
        ..publishCreatedConversation = false;
      final controller = MessagingController(
        repository: repository,
        installation: _Installation(),
      );

      await expectLater(
        controller.openOrCreateDirectConversation('new-user'),
        throwsStateError,
      );
      await expectLater(
        controller.openOrCreateDirectConversation('new-user'),
        throwsStateError,
      );

      expect(repository.createdParticipantIds, [
        ['new-user'],
      ]);
    },
  );
}
