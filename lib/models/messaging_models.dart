import 'people_models.dart';

class ConversationStart {
  const ConversationStart({
    required this.isRequest,
    this.chatId,
    this.messageRequest,
  });

  final bool isRequest;
  final int? chatId;
  final MessageRequest? messageRequest;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.sentAt,
    required this.isDeleted,
    this.senderId,
    this.clientMessageId,
    this.content,
  });

  final int id;
  final int chatId;
  final String? senderId;
  final String? clientMessageId;
  final String? content;
  final DateTime sentAt;
  final bool isDeleted;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: (json['id'] as num).toInt(),
    chatId: (json['chatId'] as num).toInt(),
    senderId: json['senderId'] as String?,
    clientMessageId: json['clientMessageId'] as String?,
    content: json['content'] as String?,
    sentAt: DateTime.parse(json['sentAt'] as String),
    isDeleted: json['isDeleted'] as bool? ?? false,
  );
}

class ChatMessagePage {
  const ChatMessagePage({
    required this.messages,
    required this.olderCursor,
    required this.newerCursor,
    required this.hasOlder,
    required this.hasNewer,
  });

  final List<ChatMessage> messages;
  final String? olderCursor;
  final String? newerCursor;
  final bool hasOlder;
  final bool hasNewer;

  factory ChatMessagePage.fromJson(Map<String, dynamic> json) =>
      ChatMessagePage(
        messages:
            ((json['messages'] as List?) ?? const [])
                .map(
                  (item) => ChatMessage.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ),
                )
                .toList(),
        olderCursor: json['olderCursor'] as String?,
        newerCursor: json['newerCursor'] as String?,
        hasOlder: json['hasOlder'] as bool? ?? false,
        hasNewer: json['hasNewer'] as bool? ?? false,
      );
}

class ChatReadState {
  const ChatReadState({
    this.lastReadMessageId,
    this.lastReadAt,
    this.unreadCount = 0,
  });
  final int? lastReadMessageId;
  final DateTime? lastReadAt;
  final int unreadCount;
  factory ChatReadState.fromJson(Map<String, dynamic> json) => ChatReadState(
    lastReadMessageId: (json['lastReadMessageId'] as num?)?.toInt(),
    lastReadAt:
        json['lastReadAt'] == null
            ? null
            : DateTime.parse(json['lastReadAt'] as String),
    unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
  );
}

class MessageAttachment {
  const MessageAttachment({
    required this.id,
    required this.messageId,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.contentType,
  });
  final int id;
  final int messageId;
  final String fileName;
  final String fileType;
  final int fileSize;
  final String contentType;
  factory MessageAttachment.fromJson(Map<String, dynamic> json) =>
      MessageAttachment(
        id: (json['id'] as num).toInt(),
        messageId: (json['messageId'] as num).toInt(),
        fileName: json['fileName'] as String,
        fileType: json['fileType'] as String,
        fileSize: (json['fileSize'] as num).toInt(),
        contentType: json['contentType'].toString(),
      );
}

class AttachmentReadUrl {
  const AttachmentReadUrl(this.url, this.expiresAt);
  final Uri url;
  final DateTime expiresAt;
  factory AttachmentReadUrl.fromJson(Map<String, dynamic> json) =>
      AttachmentReadUrl(
        Uri.parse(json['url'] as String),
        DateTime.parse(json['expiresAt'] as String),
      );
}

class ConversationParticipant {
  const ConversationParticipant({
    required this.id,
    this.firstName,
    this.lastName,
    this.profilePhotoUrl,
  });
  final String id;
  final String? firstName;
  final String? lastName;
  final String? profilePhotoUrl;
  String get displayName =>
      [
        firstName,
        lastName,
      ].where((part) => part?.trim().isNotEmpty ?? false).join(' ').trim();
  factory ConversationParticipant.fromJson(Map<String, dynamic> json) =>
      ConversationParticipant(
        id: json['id'].toString(),
        firstName: json['firstName'] as String?,
        lastName: json['lastName'] as String?,
        profilePhotoUrl: json['profilePhotoUrl'] as String?,
      );
}

class ConversationListItem {
  const ConversationListItem({
    required this.id,
    required this.isGroupChat,
    required this.participants,
    required this.unreadCount,
    this.name,
    this.latestMessage,
    this.latestMessageAt,
  });
  final int id;
  final String? name;
  final bool isGroupChat;
  final List<ConversationParticipant> participants;
  final ChatMessage? latestMessage;
  final DateTime? latestMessageAt;
  final int unreadCount;
  factory ConversationListItem.fromJson(Map<String, dynamic> json) =>
      ConversationListItem(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String?,
        isGroupChat: json['isGroupChat'] as bool? ?? false,
        participants:
            ((json['participants'] as List?) ?? const [])
                .map(
                  (item) => ConversationParticipant.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ),
                )
                .toList(),
        latestMessage:
            json['latestMessage'] is Map
                ? ChatMessage.fromJson({
                  ...Map<String, dynamic>.from(json['latestMessage'] as Map),
                  'chatId': json['id'],
                })
                : null,
        latestMessageAt:
            json['latestMessageAt'] == null
                ? null
                : DateTime.parse(json['latestMessageAt'] as String),
        unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      );
}

class ConversationPage {
  const ConversationPage({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });
  final List<ConversationListItem> items;
  final int totalCount;
  final int page;
  final int pageSize;
  final bool hasMore;
  factory ConversationPage.fromJson(Map<String, dynamic> json) =>
      ConversationPage(
        items:
            ((json['items'] as List?) ?? const [])
                .map(
                  (item) => ConversationListItem.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ),
                )
                .toList(),
        totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
        page: (json['page'] as num?)?.toInt() ?? 1,
        pageSize: (json['pageSize'] as num?)?.toInt() ?? 20,
        hasMore: json['hasMore'] as bool? ?? false,
      );
}

class MessageReceipt {
  const MessageReceipt({
    required this.chatId,
    required this.messageId,
    required this.recipientUserId,
    required this.isDelivered,
    required this.isRead,
    this.deliveredAt,
    this.readAt,
  });
  final int chatId;
  final int messageId;
  final String recipientUserId;
  final DateTime? deliveredAt;
  final DateTime? readAt;
  final bool isDelivered;
  final bool isRead;
  factory MessageReceipt.fromJson(Map<String, dynamic> json) => MessageReceipt(
    chatId: (json['chatId'] as num).toInt(),
    messageId: (json['messageId'] as num).toInt(),
    recipientUserId: json['recipientUserId'].toString(),
    deliveredAt:
        json['deliveredAt'] == null
            ? null
            : DateTime.parse(json['deliveredAt'] as String),
    readAt:
        json['readAt'] == null
            ? null
            : DateTime.parse(json['readAt'] as String),
    isDelivered: json['isDelivered'] as bool,
    isRead: json['isRead'] as bool,
  );
}

class ConversationReadUpdate {
  const ConversationReadUpdate({
    required this.chatId,
    required this.recipientUserId,
    required this.state,
  });
  final int chatId;
  final String recipientUserId;
  final ChatReadState state;
}

class RegisteredDevice {
  const RegisteredDevice({
    required this.id,
    this.installationId,
    required this.type,
    required this.platform,
    required this.registeredAt,
    required this.isOnline,
  });
  final int id;
  final String? installationId;
  final String type;
  final String platform;
  final DateTime registeredAt;
  final bool isOnline;
  factory RegisteredDevice.fromJson(Map<String, dynamic> json) =>
      RegisteredDevice(
        id: (json['id'] as num).toInt(),
        installationId: json['installationId'] as String?,
    type: json['type'].toString(),
    platform: json['platform'].toString(),
        registeredAt: DateTime.parse(json['registeredAt'] as String),
        isOnline: json['isOnline'] as bool? ?? false,
      );
}
