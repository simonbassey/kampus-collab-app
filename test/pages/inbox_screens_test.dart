import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:inkstryq/controllers/messaging_controller.dart';
import 'package:inkstryq/models/messaging_models.dart';
import 'package:inkstryq/models/people_models.dart';
import 'package:inkstryq/models/student_profile_model.dart';
import 'package:inkstryq/repositories/messaging_repository.dart';
import 'package:inkstryq/services/messaging_installation_service.dart';
import 'package:inkstryq/services/people_api_service.dart';
import 'package:inkstryq/services/student_profile_service.dart';
import 'package:inkstryq/pages/inbox/inbox_screens.dart';

class _InboxRepository extends MessagingRepository {
  final sentMessages = <({String content, String? clientMessageId, bool attachmentOnly})>[];
  final uploads = <int>[];
  final createdConversations = <List<String>>[];
  final initiatedRequests = <({List<String> participants, String initialMessage})>[];
  bool failNextUpload = false;
  bool failNextSend = false;
  Completer<void>? sendGate;
  int _nextClientMessageId = 0;
  bool requestDeclined = false;
  String privacy = 'Everyone';

  @override
  Future<MessageRequestPage> incomingRequests({int page = 0}) async =>
      MessageRequestPage(
        items: requestDeclined
            ? const []
            : [
                MessageRequest(
                  id: 501,
                  senderId: 'requester',
                  recipientId: 'me',
                  status: MessageRequestStatus.pending,
                  initialMessage: 'Hi, can we talk?',
                  requestedAt: DateTime.utc(2027),
                ),
              ],
        page: page,
        pageSize: 20,
        totalCount: requestDeclined ? 0 : 1,
        hasMore: false,
      );

  @override
  Future<MessageRequestPage> outgoingRequests({int page = 0}) async =>
      MessageRequestPage(
        items: const [], page: page, pageSize: 20, totalCount: 0, hasMore: false,
      );

  @override
  Future<MessageRequestPage> pendingRequests({int page = 0}) async =>
      incomingRequests(page: page);

  @override
  Future<MessageRequest> resolveRequest(int id, String action) async {
    requestDeclined = action == 'decline';
    return MessageRequest(
      id: id,
      senderId: 'requester',
      recipientId: 'me',
      status: action == 'decline'
          ? MessageRequestStatus.declined
          : MessageRequestStatus.accepted,
      initialMessage: 'Hi, can we talk?',
      requestedAt: DateTime.utc(2027),
      resolvedAt: DateTime.utc(2027),
    );
  }

  @override
  Future<MessagingPrivacySettings> messagingPrivacy() async =>
      MessagingPrivacySettings(privacy);

  @override
  Future<MessagingPrivacySettings> updateMessagingPrivacy(String value) async {
    privacy = value;
    return MessagingPrivacySettings(value);
  }

  @override
  String newClientMessageId() =>
      'stable-client-message-id-${++_nextClientMessageId}';

  @override
  Future<void> createConversation({
    required List<String> participantIds,
    String? title,
  }) async {
    createdConversations.add(participantIds);
  }

  @override
  Future<ConversationStart> initiateConversation({
    required List<String> participantIds,
    String? title,
    String? initialMessage,
    String? initialMessageClientId,
  }) async {
    initiatedRequests.add((
      participants: participantIds,
      initialMessage: initialMessage ?? '',
    ));
    return const ConversationStart(isRequest: true);
  }

  @override
  Future<ChatMessage> send(
    int chatId,
    String content, {
    String? clientMessageId,
    bool attachmentOnly = false,
  }) async {
    sentMessages.add((
      content: content,
      clientMessageId: clientMessageId,
      attachmentOnly: attachmentOnly,
    ));
    await sendGate?.future;
    if (failNextSend) {
      failNextSend = false;
      throw const FormatException('message send failed');
    }
    return ChatMessage(
      id: 100 + sentMessages.length,
      chatId: chatId,
      senderId: 'me',
      clientMessageId: clientMessageId,
      content: content,
      sentAt: DateTime.utc(2026, 12, 31),
      isDeleted: false,
    );
  }

  @override
  Future<MessageAttachment> uploadAttachment(
    int chatId,
    int messageId,
    File file, {
    String? fileName,
    String? contentType,
  }) async {
    uploads.add(messageId);
    if (failNextUpload) {
      failNextUpload = false;
      throw const FormatException('storage rejected attachment');
    }
    return MessageAttachment(
      id: uploads.length,
      messageId: messageId,
      fileName: fileName ?? 'notes.pdf',
      fileType: 'Document',
      fileSize: 3,
      contentType: contentType ?? 'application/pdf',
    );
  }

  @override
  Future<ChatMessagePage> history(
    int chatId, {
    String? before,
    String? after,
    int pageSize = 50,
  }) async => ChatMessagePage(
    messages: [
      ChatMessage(
        id: 77,
        chatId: chatId,
        senderId: 'me',
        content: 'sent body',
        sentAt: DateTime.utc(2026, 12, 31, 1),
        isDeleted: false,
      ),
    ],
    olderCursor: null,
    newerCursor: null,
    hasOlder: false,
    hasNewer: false,
  );
  @override
  Future<ChatReadState> readState(int chatId) async => const ChatReadState();
  @override
  Future<List<MessageReceipt>> deliveryReceipts(
    int chatId,
    int messageId,
  ) async => [
    MessageReceipt(
      chatId: chatId,
      messageId: messageId,
      recipientUserId: 'p1',
      deliveredAt: DateTime.utc(2026, 12, 31, 1),
      readAt: null,
      isDelivered: true,
      isRead: false,
    ),
  ];
  @override
  Future<ConversationPage> conversations({
    int page = 1,
    int pageSize = 20,
  }) async => ConversationPage(
    items: [
      ConversationListItem(
        id: 3,
        isGroupChat: false,
        participants: const [
          ConversationParticipant(id: 'me', firstName: 'Self'),
          ConversationParticipant(
            id: 'p1',
            firstName: 'Precious',
            lastName: 'Eyo',
          ),
        ],
        latestMessage: ChatMessage(
          id: 10,
          chatId: 3,
          senderId: 'p1',
          content: 'Good day, what is the price?',
          sentAt: DateTime.utc(2026, 12, 31, 1),
          isDeleted: false,
        ),
        latestMessageAt: DateTime.utc(2026, 12, 31, 1),
        unreadCount: 0,
      ),
      ConversationListItem(
        id: 4,
        isGroupChat: false,
        participants: const [
          ConversationParticipant(id: 'me'),
          ConversationParticipant(
            id: 'p2',
            firstName: 'Mary',
            lastName: 'Okon',
          ),
        ],
        latestMessage: ChatMessage(
          id: 11,
          chatId: 4,
          senderId: 'p2',
          content: 'Good day, what is the price?',
          sentAt: DateTime.utc(2026, 12, 31, 1),
          isDeleted: false,
        ),
        latestMessageAt: DateTime.utc(2026, 12, 31, 1),
        unreadCount: 2,
      ),
    ],
    totalCount: 2,
    page: page,
    pageSize: pageSize,
    hasMore: false,
  );
}

class _Installation extends MessagingInstallationService {
  @override
  Future<String?> currentUserId() async => 'me';
  @override
  Future<String?> registeredInstallationId() async => 'installed-device';
}

class _PeopleApi extends PeopleApiService {
  @override
  Future<PeoplePage> recommendations({int page = 0, int pageSize = 20}) async =>
      PeoplePage(
        items: const [
          PublicPerson(
            userId: 'p1',
            displayName: 'Precious Eyo',
            username: 'precious_eyo',
            isFollower: true,
          ),
          PublicPerson(
            userId: 'p3',
            displayName: 'New Person',
            username: 'new_person',
          ),
        ],
        page: page,
        pageSize: pageSize,
        totalCount: 2,
        hasMore: false,
      );

  @override
  Future<PeoplePage> search(String query, {int page = 0, int pageSize = 20}) async =>
      PeoplePage(
        items: [
          PublicPerson(
            userId: 'p2',
            displayName: 'Mary Okon',
            username: 'mary_okon',
            isFollowing: true,
            isFollower: true,
          ),
        ],
        page: page,
        pageSize: pageSize,
        totalCount: 1,
        hasMore: false,
      );
}

class _RequestProfiles extends StudentProfileService {
  @override
  Future<StudentProfileModel> getUserProfileById(String userId) async =>
      StudentProfileModel(userId: userId, fullName: 'Request Sender');
}

Widget _conversationHarness({
  ConversationFilePicker? imagePicker,
  ConversationFilePicker? documentPicker,
}) => GetMaterialApp(
  home: ConversationScreen(
    chat: const InboxChat(
      id: 9,
      currentUserId: 'me',
      recipientCount: 1,
      name: 'Friend',
      handle: '@friend',
      preview: '',
      time: '',
    ),
    imagePicker: imagePicker,
    documentPicker: documentPicker,
  ),
);

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  test(
    'direct conversation header resolves the peer from either perspective',
    () {
      const me = ConversationParticipant(
        id: 'user-a',
        firstName: 'Alice',
        lastName: 'One',
        profilePhotoUrl: 'https://images.test/alice.png',
      );
      const friend = ConversationParticipant(
        id: 'user-b',
        firstName: 'Bob',
        lastName: 'Two',
        profilePhotoUrl: 'https://images.test/bob.png',
      );
      final conversation = ConversationListItem(
        id: 90,
        name: 'misleading backend name',
        isGroupChat: false,
        participants: const [friend, me], // backend order is not meaningful
        unreadCount: 0,
      );

      final aliceHeader = InboxChat.fromConversation(
        conversation,
        currentUserId: 'user-a',
      );
      final bobHeader = InboxChat.fromConversation(
        conversation,
        currentUserId: 'user-b',
      );

      expect(aliceHeader.name, 'Bob Two');
      expect(aliceHeader.profilePhotoUrl, friend.profilePhotoUrl);
      expect(bobHeader.name, 'Alice One');
      expect(bobHeader.profilePhotoUrl, me.profilePhotoUrl);
    },
  );

  test('group conversation keeps backend group name', () {
    final group = InboxChat.fromConversation(
      const ConversationListItem(
        id: 91,
        name: 'Project team',
        isGroupChat: true,
        participants: [
          ConversationParticipant(id: 'me', firstName: 'Self'),
          ConversationParticipant(id: 'p1', firstName: 'One'),
          ConversationParticipant(id: 'p2', firstName: 'Two'),
        ],
        unreadCount: 0,
      ),
      currentUserId: 'me',
    );
    expect(group.name, 'Project team');
    expect(group.recipientCount, 2);
  });

  test('direct header never guesses a peer when authenticated ID is missing', () {
    final header = InboxChat.fromConversation(
      const ConversationListItem(
        id: 92,
        name: 'misleading direct display name',
        isGroupChat: false,
        participants: [
          ConversationParticipant(id: 'user-a', firstName: 'Alice'),
          ConversationParticipant(id: 'user-b', firstName: 'Bob'),
        ],
        unreadCount: 0,
      ),
      currentUserId: null,
    );
    expect(header.name, 'Conversation 92');
    expect(header.profilePhotoUrl, isNull);
  });

  testWidgets(
    'Inbox renders backend conversations and preserves overflow menu',
    (tester) async {
      Get.put(
        MessagingController(
          repository: _InboxRepository(),
          installation: _Installation(),
        ),
      );
      await tester.pumpWidget(const GetMaterialApp(home: InboxScreen()));
      await tester.pump();

      expect(find.byKey(const Key('inbox-title')), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Precious Eyo'), findsOneWidget);
      expect(find.text('Mary Okon'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byKey(const Key('inbox-overflow')));
      await tester.pump();

      expect(find.text('Projects'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);

      await tester.tap(find.text('Projects'));
      await tester.pump();

      expect(find.text('Projects'), findsNothing);
    },
  );

  testWidgets('New Conversation shows suggestions and opens mutual chats', (
    tester,
  ) async {
    Get.put(
      MessagingController(
        repository: _InboxRepository(),
        installation: _Installation(),
      ),
    );
    Get.put<PeopleApiService>(_PeopleApi());
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(name: '/inbox', page: () => const InboxScreen()),
          GetPage(
            name: '/inbox/new-conversation',
            page: () => const NewConversationScreen(),
          ),
          GetPage(
            name: '/inbox/conversation',
            page: () => const ConversationScreen(),
          ),
        ],
        initialRoute: '/inbox',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('inbox-new-conversation')));
    await tester.pumpAndSettle();
    expect(find.text('New Conversation'), findsOneWidget);
    expect(find.text('Precious Eyo'), findsOneWidget);
    expect(find.text('New Person'), findsOneWidget);
    expect(find.text('Request'), findsNWidgets(2));

    await tester.enterText(
      find.byKey(const Key('new-conversation-search')),
      'mary',
    );
    await tester.pumpAndSettle();
    expect(find.text('Mary Okon'), findsOneWidget);
    expect(find.text('Precious Eyo'), findsNothing);
    expect(find.text('Message'), findsOneWidget);

    await tester.tap(find.byKey(const Key('new-conversation-action-p2')));
    await tester.pumpAndSettle();
    expect(find.text('@mary_okon'), findsOneWidget);
    expect(find.text('sent body'), findsOneWidget);
  });

  testWidgets('request composer sends only after explicit confirmation', (tester) async {
    final repository = _InboxRepository();
    Get.put(
      MessagingController(
        repository: repository,
        installation: _Installation(),
      ),
    );
    Get.put<PeopleApiService>(_PeopleApi());
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(
            name: '/inbox/new-conversation',
            page: () => const NewConversationScreen(),
          ),
          GetPage(
            name: '/inbox/conversation',
            page: () => const ConversationScreen(),
          ),
        ],
        initialRoute: '/inbox/new-conversation',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('new-conversation-action-p3')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('new-conversation-request-composer')), findsOneWidget);
    expect(repository.initiatedRequests, isEmpty);
    expect(repository.createdConversations, isEmpty);
    expect(find.byKey(const Key('conversation-message')), findsNothing);

    await tester.enterText(
      find.byKey(const Key('new-conversation-request-message')),
      'Hello, I would like to connect.',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('new-conversation-send-request')));
    await tester.pumpAndSettle();

    expect(repository.initiatedRequests, hasLength(1));
    expect(repository.initiatedRequests.single.participants, ['p3']);
    expect(
      repository.initiatedRequests.single.initialMessage,
      'Hello, I would like to connect.',
    );
    expect(repository.createdConversations, isEmpty);
    expect(find.byKey(const Key('conversation-message')), findsNothing);
    expect(find.byKey(const Key('new-conversation-request-composer')), findsNothing);
    expect(find.byKey(const Key('new-conversation-person-p3')), findsOneWidget);
  });

  testWidgets(
    'Conversation has no placeholder history and toggles attachments',
    (tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: ConversationScreen()));
      await tester.pump();

      expect(find.text('@Precious_Eyo'), findsOneWidget);
      expect(find.text('Open a conversation from your inbox.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('conversation-message')),
        'Available today',
      );
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      expect(find.text('Available today'), findsOneWidget);

      await tester.tap(find.byKey(const Key('conversation-add')));
      await tester.pump();

      expect(find.byIcon(Icons.description_outlined), findsOneWidget);
      expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
      expect(find.byIcon(Icons.photo_library_outlined), findsOneWidget);
    },
  );

  testWidgets(
    'document picker places a removable document card in the composer',
    (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: ConversationScreen(
            documentPicker:
                () async => XFile('C:/tmp/notes.pdf', name: 'notes.pdf'),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('conversation-add')));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.description_outlined));
      await tester.pump();
      expect(
        find.byKey(const Key('conversation-attachment-preview')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.description_outlined), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      await tester.tap(find.byKey(const Key('conversation-remove-attachment')));
      await tester.pump();
      expect(
        find.byKey(const Key('conversation-attachment-preview')),
        findsNothing,
      );
    },
  );

  testWidgets('text-only conversation messages remain supported', (tester) async {
    final repository = _InboxRepository();
    Get.put(
      MessagingController(repository: repository, installation: _Installation()),
    );
    await tester.pumpWidget(_conversationHarness());
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('conversation-message')), 'hello');
    await tester.pump();
    expect(
      tester.widget<InkWell>(find.byKey(const Key('conversation-send'))).onTap,
      isNotNull,
    );
    await tester.tap(find.byKey(const Key('conversation-send')));
    await tester.pumpAndSettle();
    expect(repository.sentMessages, hasLength(1));
    expect(repository.sentMessages.single.content, 'hello');
    expect(repository.uploads, isEmpty);
  });

  test('image-only message sends and uploads the persisted message', () async {
    final file = File('${Directory.systemTemp.path}/chat-image.png');
    await file.writeAsBytes(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC',
      ),
    );
    final repository = _InboxRepository();
    final controller = MessagingController(
      repository: repository,
      installation: _Installation(),
    );
    await controller.openChat(9);
    final message = await controller.sendMessage(
      '',
      clientMessageId: 'image-only-client-id',
      attachmentOnly: true,
    );
    expect(message?.id, 101);
    expect(repository.sentMessages.single.attachmentOnly, isTrue);
    expect(repository.sentMessages.single.content, isEmpty);
    final attachment = await controller.upload(
      message!.id,
      file,
      fileName: 'chat-image.png',
      contentType: 'image/png',
    );
    expect(attachment?.messageId, 101);
    expect(repository.uploads, [101]);
    await file.delete();
  });

  testWidgets('document-only and text with attachment upload successfully', (tester) async {
    final repository = _InboxRepository();
    Get.put(
      MessagingController(repository: repository, installation: _Installation()),
    );
    await tester.pumpWidget(
      _conversationHarness(
        documentPicker: () async =>
            XFile('C:/tmp/chat-document.pdf', name: 'chat-document.pdf'),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('conversation-add')));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.description_outlined));
    await tester.pump();
    await tester.tap(find.byKey(const Key('conversation-send')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(repository.sentMessages.single.attachmentOnly, isTrue);
    expect(repository.uploads, [101]);

    await tester.tap(find.byKey(const Key('conversation-add')));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.description_outlined));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('conversation-message')), 'with file');
    await tester.pump();
    await tester.tap(find.byKey(const Key('conversation-send')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(repository.sentMessages, hasLength(2));
    expect(repository.sentMessages.last.content, 'with file');
    expect(repository.sentMessages.last.attachmentOnly, isFalse);
    expect(repository.uploads, [101, 102]);
  });

  testWidgets(
    'failed attachment retry keeps its message and file in the bubble',
    (tester) async {
      final repository = _InboxRepository()..failNextUpload = true;
      var pickerCalls = 0;
      final controller = MessagingController(
        repository: repository,
        installation: _Installation(),
      );
      Get.put(controller);
      await tester.pumpWidget(
        _conversationHarness(
          documentPicker: () async {
            pickerCalls++;
            return XFile('C:/tmp/chat-retry.pdf', name: 'chat-retry.pdf');
          },
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('conversation-add')));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.description_outlined));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('conversation-message')),
        'text stays pending with its attachment',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('conversation-send')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        controller.outgoingAttachmentName(controller.messages.last),
        'chat-retry.pdf',
      );
      expect(find.text('Attachment failed'), findsOneWidget);
      expect(find.text('chat-retry.pdf'), findsOneWidget);
      expect(
        find.text('text stays pending with its attachment'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('conversation-message')))
            .controller!
            .text,
        '',
      );
      expect(repository.sentMessages, hasLength(1));
      final firstClientId = repository.sentMessages.single.clientMessageId;
      await tester.tap(find.byKey(const Key('conversation-message-retry')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(repository.sentMessages, hasLength(1));
      expect(repository.uploads, [101, 101]);
      expect(pickerCalls, 1);
      expect(find.text('Attachment failed'), findsNothing);
      expect(repository.sentMessages.single.clientMessageId, firstClientId);
    },
  );

  testWidgets('send displays immediately and failed text can be retried', (
    tester,
  ) async {
    final repository =
        _InboxRepository()
          ..sendGate = Completer<void>()
          ..failNextSend = true;
    Get.put(
      MessagingController(
        repository: repository,
        installation: _Installation(),
      ),
    );
    await tester.pumpWidget(_conversationHarness());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('conversation-message')),
      'keep this message',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('conversation-send')));
    await tester.pump();

    expect(find.text('keep this message'), findsOneWidget);
    expect(find.text('Sending'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('conversation-message')))
          .controller!
          .text,
      '',
    );

    repository.sendGate!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Failed'), findsOneWidget);
    expect(find.byKey(const Key('conversation-message-retry')), findsOneWidget);
    final clientId = repository.sentMessages.single.clientMessageId;

    repository.failNextSend = false;
    await tester.tap(find.byKey(const Key('conversation-message-retry')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(repository.sentMessages, hasLength(2));
    expect(repository.sentMessages.last.content, 'keep this message');
    expect(repository.sentMessages.last.clientMessageId, clientId);
    expect(find.text('Failed'), findsNothing);
  });

  testWidgets('conversation bubble renders backend delivery status', (
    tester,
  ) async {
    Get.put(
      MessagingController(
        repository: _InboxRepository(),
        installation: _Installation(),
      ),
    );
    await tester.pumpWidget(
      GetMaterialApp(
        home: const InboxScreen(),
        getPages: [
          GetPage(
            name: '/inbox/conversation',
            page: () => const ConversationScreen(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Precious Eyo'));
    await tester.pumpAndSettle();
    expect(find.text('sent body'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
  });

  testWidgets('incoming message requests can be declined and disappear', (tester) async {
    final repository = _InboxRepository();
    Get.put(
      MessagingController(repository: repository, installation: _Installation()),
    );
    Get.put<StudentProfileService>(_RequestProfiles());
    await tester.pumpWidget(const GetMaterialApp(home: MessageRequestsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Hi, can we talk?'), findsOneWidget);
    await tester.tap(find.byTooltip('Decline request'));
    await tester.pumpAndSettle();
    expect(repository.requestDeclined, isTrue);
    expect(find.text('Hi, can we talk?'), findsNothing);
  });

  testWidgets('messaging privacy selection persists through the repository', (
    tester,
  ) async {
    final repository = _InboxRepository();
    Get.put(
      MessagingController(
        repository: repository,
        installation: _Installation(),
      ),
    );
    await tester.pumpWidget(
      const GetMaterialApp(home: MessagingPrivacyScreen()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('messaging-privacy-setting')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('People I follow').last);
    await tester.pumpAndSettle();
    expect(repository.privacy, 'PeopleIFollow');
  });
}
