import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../constants/api.dart';
import '../models/messaging_models.dart';
import '../models/people_models.dart';
import 'api_service.dart';
import 'authenticated_http_client.dart';

class MessagingApiException implements Exception {
  const MessagingApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class MessagingApiService {
  MessagingApiService({ApiService? apiService, http.Client? client})
    : _client =
          client ?? apiService?.client ?? AuthenticatedHttpClient.instance,
      _api =
          apiService ??
          ApiService(client: client ?? AuthenticatedHttpClient.instance);
  final ApiService _api;
  final http.Client _client;

  Future<ConversationPage> conversations({
    int page = 1,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse(
      ApiConstants.chats,
    ).replace(queryParameters: {'page': '$page', 'pageSize': '$pageSize'});
    final response = await _api.get(uri.toString());
    return ConversationPage.fromJson(
      Map<String, dynamic>.from(
        _data(response.statusCode, response.body) as Map,
      ),
    );
  }

  /// The profile endpoint returns the same userId used by conversation
  /// participants. JWT `sub` is not assumed to use that representation.
  Future<String?> currentUserId() async {
    final response = await _api.get(ApiConstants.getCurrentUserProfile);
    final profile = _data(response.statusCode, response.body);
    if (profile is! Map || profile['userId'] == null) return null;
    final id = profile['userId'].toString().trim();
    return id.isEmpty ? null : id;
  }

  Future<void> createConversation({
    required List<String> participantIds,
    String? title,
  }) async {
    if (participantIds.isEmpty) {
      throw ArgumentError.value(participantIds, 'participantIds', 'Must not be empty');
    }
    final response = await _api.post(
      ApiConstants.chats,
      jsonEncode({
        'participantIds': participantIds,
        if (title != null) 'title': title,
      }),
    );
    _data(response.statusCode, response.body, allowBare: true);
  }

  Future<ConversationStart> initiateConversation({
    required List<String> participantIds,
    String? title,
    String? initialMessage,
    String? initialMessageClientId,
  }) async {
    if (participantIds.isEmpty) {
      throw ArgumentError.value(
        participantIds,
        'participantIds',
        'Must not be empty',
      );
    }
    final response = await _api.post(
      ApiConstants.chats,
      jsonEncode({
        'participantIds': participantIds,
        if (title != null) 'title': title,
        if (initialMessage != null) 'initialMessage': initialMessage,
        if (initialMessageClientId != null)
          'initialMessageClientId': initialMessageClientId,
      }),
    );
    final data = _data(response.statusCode, response.body);
    if (data is! Map) {
      throw const FormatException('Invalid conversation creation response.');
    }
    final result = Map<String, dynamic>.from(data);
    final isRequest = result['isRequest'] == true;
    final rawRequest = result['messageRequest'];
    final rawChat = result['chat'];
    final chat = rawChat is Map ? Map<String, dynamic>.from(rawChat) : result;
    final id = (chat['id'] ?? chat['Id']) as num?;
    return ConversationStart(
      isRequest: isRequest,
      chatId: id?.toInt(),
      messageRequest: rawRequest is Map
          ? MessageRequest.fromJson(Map<String, dynamic>.from(rawRequest))
          : null,
    );
  }

  Future<MessageRequestPage> _requestPage(String endpoint) async {
    final response = await _api.get(endpoint);
    final data = _data(response.statusCode, response.body);
    return MessageRequestPage.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<MessageRequestPage> incomingRequests({int page = 0}) =>
      _requestPage(
        '${ApiConstants.apiPrefix}/message-requests/incoming?page=$page&pageSize=100',
      );
  Future<MessageRequestPage> outgoingRequests({int page = 0}) =>
      _requestPage(
        '${ApiConstants.apiPrefix}/message-requests/outgoing?page=$page&pageSize=100',
      );
  Future<MessageRequestPage> pendingRequests({int page = 0}) =>
      _requestPage(
        '${ApiConstants.apiPrefix}/message-requests/pending?page=$page&pageSize=100',
      );

  Future<MessageRequest> resolveRequest(int id, String action) async {
    if (!const {'accept', 'decline', 'cancel'}.contains(action)) {
      throw ArgumentError.value(action, 'action');
    }
    final response = await _api.post(
      '${ApiConstants.apiPrefix}/message-requests/$id/$action',
      null,
    );
    return MessageRequest.fromJson(
      Map<String, dynamic>.from(_data(response.statusCode, response.body) as Map),
    );
  }

  Future<MessagingPrivacySettings> messagingPrivacy() async {
    final response = await _api.get('${ApiConstants.apiPrefix}/messaging/privacy');
    return MessagingPrivacySettings.fromJson(
      Map<String, dynamic>.from(_data(response.statusCode, response.body) as Map),
    );
  }

  Future<MessagingPrivacySettings> updateMessagingPrivacy(String privacy) async {
    if (!const {'Everyone', 'PeopleIFollow', 'Nobody'}.contains(privacy)) {
      throw ArgumentError.value(privacy, 'privacy');
    }
    final response = await _api.put(
      '${ApiConstants.apiPrefix}/messaging/privacy',
      jsonEncode({'privacy': privacy}),
    );
    return MessagingPrivacySettings.fromJson(
      Map<String, dynamic>.from(_data(response.statusCode, response.body) as Map),
    );
  }

  Future<void> blockUser(String userId) async {
    final response = await _api.post(
      '${ApiConstants.apiPrefix}/messaging/blocks',
      jsonEncode({'userId': userId}),
    );
    _data(response.statusCode, response.body);
  }

  Future<void> unblockUser(String userId) async {
    final response = await _api.delete(
      '${ApiConstants.apiPrefix}/messaging/blocks/${Uri.encodeComponent(userId)}',
    );
    _data(response.statusCode, response.body);
  }

  Future<RegisteredDevice> registerDevice({
    required String installationId,
    required String token,
    required bool isIos,
  }) async {
    final response = await _api.post(
      ApiConstants.devices,
      jsonEncode({
        'installationId': installationId,
        'type': 'Mobile',
        'platform': isIos ? 'iOS' : 'Android',
        if (isIos) 'apnsToken': token else 'fcmToken': token,
      }),
    );
    return RegisteredDevice.fromJson(
      Map<String, dynamic>.from(
        _data(response.statusCode, response.body) as Map,
      ),
    );
  }

  Uri _chatUri(int chatId, [String suffix = '']) =>
      Uri.parse('${ApiConstants.apiPrefix}/chats/$chatId$suffix');

  Future<ChatMessagePage> history(
    int chatId, {
    String? before,
    String? after,
    int pageSize = 50,
  }) async {
    final query = <String, String>{'pageSize': '$pageSize'};
    if (before != null) query['before'] = before;
    if (after != null) query['after'] = after;
    final response = await _api.get(
      _chatUri(chatId, '/messages').replace(queryParameters: query).toString(),
    );
    return ChatMessagePage.fromJson(
      Map<String, dynamic>.from(
        _data(response.statusCode, response.body) as Map,
      ),
    );
  }

  Future<ChatMessage> send(
    int chatId,
    String content, {
    String? clientMessageId,
    bool attachmentOnly = false,
  }) async {
    final response = await _api.post(
      _chatUri(chatId, '/messages').toString(),
      jsonEncode({
        'clientMessageId': clientMessageId ?? _newClientId(),
        'content': content,
        if (attachmentOnly) 'isAttachmentOnly': true,
      }),
    );
    return ChatMessage.fromJson(
      Map<String, dynamic>.from(
        _data(response.statusCode, response.body) as Map,
      ),
    );
  }

  Future<ChatReadState> readState(int chatId) async {
    final response = await _api.get(_chatUri(chatId, '/read-state').toString());
    return ChatReadState.fromJson(
      Map<String, dynamic>.from(
        _data(response.statusCode, response.body) as Map,
      ),
    );
  }

  Future<ChatReadState> markRead(int chatId, int messageId) async {
    final response = await _api.post(
      _chatUri(chatId, '/messages/$messageId/read').toString(),
      '{}',
    );
    return ChatReadState.fromJson(
      Map<String, dynamic>.from(
        _data(response.statusCode, response.body) as Map,
      ),
    );
  }

  Future<List<MessageReceipt>> acknowledgeDelivered(
    int chatId,
    String installationId,
    List<int> messageIds,
  ) async {
    if (messageIds.isEmpty) return const [];
    final response = await _api.post(
      _chatUri(chatId, '/messages/delivery-receipts').toString(),
      jsonEncode({'installationId': installationId, 'messageIds': messageIds}),
    );
    final value = _data(response.statusCode, response.body) as List;
    return value
        .map(
          (item) =>
              MessageReceipt.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<List<MessageReceipt>> deliveryReceipts(
    int chatId,
    int messageId,
  ) async {
    final response = await _api.get(
      _chatUri(chatId, '/messages/$messageId/delivery-receipts').toString(),
    );
    final value = _data(response.statusCode, response.body) as List;
    return value
        .map(
          (item) =>
              MessageReceipt.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<MessageAttachment> uploadAttachment(
    int chatId,
    int messageId,
    File file, {
    String? fileName,
    String? contentType,
  }) async {
    final uri = _chatUri(chatId, '/messages/$messageId/attachments');
    final providedContentType = contentType?.trim();
    final resolvedContentType =
        (providedContentType == null || providedContentType.isEmpty
                ? lookupMimeType(file.path)
                : providedContentType)
            ?.toLowerCase();
    if (resolvedContentType == null ||
        !const {
          'image/jpeg',
          'image/png',
          'image/webp',
          'application/pdf',
          'video/mp4',
        }.contains(resolvedContentType)) {
      throw ArgumentError('This attachment type is not supported.');
    }
    final request = http.MultipartRequest(
      'POST',
      _api.resolveUrl(uri.toString()),
    )
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          filename: fileName,
          contentType: MediaType.parse(resolvedContentType),
        ),
      );
    final response = await _api.sendMultipart(request, client: _client);
    final body = await response.stream.bytesToString();
    final value = _data(response.statusCode, body, allowBare: true);
    return MessageAttachment.fromJson(Map<String, dynamic>.from(value as Map));
  }

  Future<List<MessageAttachment>> listAttachments(
    int chatId,
    int messageId,
  ) async {
    final response = await _api.get(
      _chatUri(chatId, '/messages/$messageId/attachments').toString(),
    );
    final value =
        _data(response.statusCode, response.body, allowBare: true) as List;
    return value
        .map(
          (item) => MessageAttachment.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  Future<AttachmentReadUrl> attachmentUrl(
    int chatId,
    int messageId,
    int attachmentId,
  ) async {
    final response = await _api.get(
      _chatUri(
        chatId,
        '/messages/$messageId/attachments/$attachmentId',
      ).toString(),
    );
    return AttachmentReadUrl.fromJson(
      Map<String, dynamic>.from(
        _data(response.statusCode, response.body, allowBare: true) as Map,
      ),
    );
  }

  dynamic _data(int status, String body, {bool allowBare = false}) {
    dynamic decoded;
    if (body.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        if (ApiConstants.isSuccessfulStatusCode(status)) rethrow;
        decoded = body.trim();
      }
    }
    if (!ApiConstants.isSuccessfulStatusCode(status)) {
      String? message;
      if (decoded is String && decoded.trim().isNotEmpty) {
        message = decoded;
      } else if (decoded is Map) {
        for (final key in const ['message', 'detail', 'title']) {
          final value = decoded[key];
          if (value is String && value.trim().isNotEmpty) {
            message = value;
            break;
          }
        }
      }
      throw MessagingApiException(
        message ?? 'Messaging request failed (HTTP $status).',
        statusCode: status,
      );
    }
    if (status == 204) return null;
    if (allowBare) {
      if (decoded is Map &&
          decoded['success'] == true &&
          decoded.containsKey('data')) {
        return decoded['data'];
      }
      return decoded;
    }
    if (decoded is! Map ||
        decoded['success'] != true ||
        !decoded.containsKey('data')) {
      throw const FormatException('Invalid messaging API response envelope');
    }
    return decoded['data'];
  }

  String _newClientId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex =
        bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  String newClientMessageId() => _newClientId();
}
