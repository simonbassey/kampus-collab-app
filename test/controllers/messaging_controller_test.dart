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
  Future<ChatMessage> send(int chatId, String content) async {
    sent.add(content);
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
      realtime.receiptEvents.add(MessageReceipt(chatId: 2, messageId: 3, recipientUserId: 'peer', deliveredAt: _time, readAt: null, isDelivered: true, isRead: false));
      await Future<void>.delayed(Duration.zero);
      expect(withRealtime.messageStatus(3, recipientCount: 1), 'Delivered');
      realtime.receiptEvents.add(MessageReceipt(chatId: 2, messageId: 3, recipientUserId: 'peer', deliveredAt: _time, readAt: null, isDelivered: true, isRead: true));
      await Future<void>.delayed(Duration.zero);
      expect(withRealtime.messageStatus(3, recipientCount: 1), 'Read');
      await realtime.dispose();
    },
  );
}
