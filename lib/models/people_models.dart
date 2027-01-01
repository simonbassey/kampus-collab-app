class PublicPerson {
  const PublicPerson({
    required this.userId,
    required this.displayName,
    required this.username,
    this.profilePhotoUrl,
    this.institutionName,
    this.institutionAcronym,
    this.isFollowing,
    this.isFollower,
  });

  final String userId;
  final String displayName;
  final String username;
  final String? profilePhotoUrl;
  final String? institutionName;
  final String? institutionAcronym;
  final bool? isFollowing;
  final bool? isFollower;

  factory PublicPerson.fromJson(Map<String, dynamic> json) => PublicPerson(
    userId: '${json['userId'] ?? ''}',
    displayName: '${json['displayName'] ?? ''}',
    username: '${json['username'] ?? ''}',
    profilePhotoUrl: (json['profilePhotoUrl'] ?? json['avatarUrl']) as String?,
    institutionName: json['institutionName'] as String?,
    institutionAcronym: json['institutionAcronym'] as String?,
    isFollowing: json['isFollowing'] as bool?,
    isFollower: json['isFollower'] as bool?,
  );
}

class PeoplePage {
  const PeoplePage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.hasMore,
  });

  final List<PublicPerson> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final bool hasMore;

  factory PeoplePage.fromJson(Map<String, dynamic> json) => PeoplePage(
    items: ((json['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((item) => PublicPerson.fromJson(Map<String, dynamic>.from(item)))
        .where((person) => person.userId.isNotEmpty)
        .toList(),
    page: (json['page'] as num?)?.toInt() ?? 0,
    pageSize: (json['pageSize'] as num?)?.toInt() ?? 20,
    totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
    hasMore: json['hasMore'] as bool? ?? false,
  );
}

class FollowStatus {
  const FollowStatus({
    required this.isFollowing,
    required this.isFollower,
    required this.isMutual,
  });

  final bool isFollowing;
  final bool isFollower;
  final bool isMutual;

  factory FollowStatus.fromJson(Map<String, dynamic> json) => FollowStatus(
    isFollowing: json['isFollowing'] as bool? ?? false,
    isFollower: json['isFollower'] as bool? ?? false,
    isMutual: json['isMutual'] as bool? ?? false,
  );
}

enum MessageRequestStatus { pending, accepted, declined, cancelled, unknown }

class MessageRequest {
  const MessageRequest({
    required this.id,
    required this.senderId,
    required this.recipientId,
    required this.status,
    required this.initialMessage,
    required this.requestedAt,
    this.resolvedAt,
  });

  final int id;
  final String senderId;
  final String recipientId;
  final MessageRequestStatus status;
  final String initialMessage;
  final DateTime requestedAt;
  final DateTime? resolvedAt;

  factory MessageRequest.fromJson(Map<String, dynamic> json) => MessageRequest(
    id: (json['id'] as num).toInt(),
    senderId: '${json['senderId']}',
    recipientId: '${json['recipientId']}',
    status: MessageRequestStatus.values.firstWhere(
      (value) => value.name.toLowerCase() ==
          '${json['status'] ?? 'Pending'}'.toLowerCase(),
      orElse: () => MessageRequestStatus.unknown,
    ),
    initialMessage: '${json['initialMessage'] ?? ''}',
    requestedAt: DateTime.parse(json['requestedAt'] as String),
    resolvedAt: json['resolvedAt'] == null
        ? null
        : DateTime.parse(json['resolvedAt'] as String),
  );
}

class MessageRequestPage {
  const MessageRequestPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.hasMore,
  });
  final List<MessageRequest> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final bool hasMore;

  factory MessageRequestPage.fromJson(Map<String, dynamic> json) =>
      MessageRequestPage(
        items: ((json['items'] as List?) ?? const [])
            .whereType<Map>()
            .map((item) => MessageRequest.fromJson(Map<String, dynamic>.from(item)))
            .toList(),
        page: (json['page'] as num?)?.toInt() ?? 0,
        pageSize: (json['pageSize'] as num?)?.toInt() ?? 20,
        totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
        hasMore: json['hasMore'] as bool? ?? false,
      );
}

class MessagingPrivacySettings {
  const MessagingPrivacySettings(this.privacy);
  final String privacy;

  factory MessagingPrivacySettings.fromJson(Map<String, dynamic> json) =>
      MessagingPrivacySettings('${json['privacy'] ?? 'Everyone'}');
}
