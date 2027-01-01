import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:inkstryq/controllers/messaging_controller.dart';
import 'package:inkstryq/models/followed_user_model.dart';
import 'package:inkstryq/models/messaging_models.dart';
import 'package:inkstryq/models/student_profile_model.dart';
import 'package:inkstryq/repositories/messaging_repository.dart';
import 'package:inkstryq/services/followed_users_api_service.dart';
import 'package:inkstryq/services/messaging_installation_service.dart';
import 'package:inkstryq/services/student_profile_service.dart';
import 'package:inkstryq/pages/inbox/inbox_screens.dart';

class _InboxRepository extends MessagingRepository {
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

class _FollowedUsers extends FollowedUsersApiService {
  @override
  Future<List<FollowedUserModel>> getCurrentUserFollowing() async => const [
    FollowedUserModel(userId: 'p1'),
    FollowedUserModel(userId: 'p2'),
  ];
}

class _FollowingProfiles extends StudentProfileService {
  @override
  Future<StudentProfileModel> getUserProfileById(String userId) async =>
      StudentProfileModel(
        userId: userId,
        fullName: userId == 'p1' ? 'Precious Eyo' : 'Mary Okon',
        username: userId == 'p1' ? 'precious_eyo' : 'mary_okon',
      );
}

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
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

  testWidgets('New Conversation searches follows and opens an existing chat', (
    tester,
  ) async {
    Get.put(
      MessagingController(
        repository: _InboxRepository(),
        installation: _Installation(),
      ),
    );
    Get.put<FollowedUsersApiService>(_FollowedUsers());
    Get.put<StudentProfileService>(_FollowingProfiles());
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
    expect(find.text('Mary Okon'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('new-conversation-search')),
      'mary',
    );
    await tester.pumpAndSettle();
    expect(find.text('Mary Okon'), findsOneWidget);
    expect(find.text('Precious Eyo'), findsNothing);

    await tester.tap(find.byKey(const Key('followed-user-p2')));
    await tester.pumpAndSettle();
    expect(find.text('@mary_okon'), findsOneWidget);
    expect(find.text('sent body'), findsOneWidget);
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

  testWidgets('document picker places a removable document card in the composer', (tester) async {
    await tester.pumpWidget(GetMaterialApp(home: ConversationScreen(
      documentPicker: () async => XFile('C:/tmp/notes.pdf', name: 'notes.pdf'),
    )));
    await tester.tap(find.byKey(const Key('conversation-add')));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.description_outlined));
    await tester.pump();
    expect(find.byKey(const Key('conversation-attachment-preview')), findsOneWidget);
    expect(find.byIcon(Icons.description_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    await tester.tap(find.byKey(const Key('conversation-remove-attachment')));
    await tester.pump();
    expect(find.byKey(const Key('conversation-attachment-preview')), findsNothing);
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
}
