import 'dart:io';
import '../models/messaging_models.dart';
import '../models/people_models.dart';
import '../services/messaging_api_service.dart';

class MessagingRepository {
  MessagingRepository({MessagingApiService? apiService})
    : _api = apiService ?? MessagingApiService();
  final MessagingApiService _api;
  Future<ConversationPage> conversations({int page = 1, int pageSize = 20}) =>
      _api.conversations(page: page, pageSize: pageSize);
  Future<void> createConversation({
    required List<String> participantIds,
    String? title,
  }) => _api.createConversation(participantIds: participantIds, title: title);
  Future<ConversationStart> initiateConversation({
    required List<String> participantIds,
    String? title,
    String? initialMessage,
    String? initialMessageClientId,
  }) => _api.initiateConversation(
    participantIds: participantIds,
    title: title,
    initialMessage: initialMessage,
    initialMessageClientId: initialMessageClientId,
  );
  Future<MessageRequestPage> incomingRequests({int page = 0}) =>
      _api.incomingRequests(page: page);
  Future<MessageRequestPage> outgoingRequests({int page = 0}) =>
      _api.outgoingRequests(page: page);
  Future<MessageRequestPage> pendingRequests({int page = 0}) =>
      _api.pendingRequests(page: page);
  Future<MessageRequest> resolveRequest(int id, String action) =>
      _api.resolveRequest(id, action);
  Future<MessagingPrivacySettings> messagingPrivacy() => _api.messagingPrivacy();
  Future<MessagingPrivacySettings> updateMessagingPrivacy(String value) =>
      _api.updateMessagingPrivacy(value);
  Future<void> blockUser(String userId) => _api.blockUser(userId);
  Future<void> unblockUser(String userId) => _api.unblockUser(userId);
  Future<RegisteredDevice> registerDevice({
    required String installationId,
    required String token,
    required bool isIos,
  }) => _api.registerDevice(
    installationId: installationId,
    token: token,
    isIos: isIos,
  );
  Future<ChatMessagePage> history(
    int chatId, {
    String? before,
    String? after,
    int pageSize = 50,
  }) => _api.history(chatId, before: before, after: after, pageSize: pageSize);
  Future<ChatMessage> send(
    int chatId,
    String content, {
    String? clientMessageId,
    bool attachmentOnly = false,
  }) => _api.send(
    chatId,
    content,
    clientMessageId: clientMessageId,
    attachmentOnly: attachmentOnly,
  );
  String newClientMessageId() => _api.newClientMessageId();
  Future<ChatReadState> readState(int chatId) => _api.readState(chatId);
  Future<ChatReadState> markRead(int chatId, int messageId) =>
      _api.markRead(chatId, messageId);
  Future<List<MessageReceipt>> acknowledgeDelivered(
    int chatId,
    String installationId,
    List<int> messageIds,
  ) => _api.acknowledgeDelivered(chatId, installationId, messageIds);
  Future<List<MessageReceipt>> deliveryReceipts(int chatId, int messageId) =>
      _api.deliveryReceipts(chatId, messageId);
  Future<MessageAttachment> uploadAttachment(
    int chatId,
    int messageId,
    File file, {
    String? fileName,
    String? contentType,
  }) => _api.uploadAttachment(
    chatId,
    messageId,
    file,
    fileName: fileName,
    contentType: contentType,
  );
  Future<List<MessageAttachment>> listAttachments(int chatId, int messageId) =>
      _api.listAttachments(chatId, messageId);
  Future<AttachmentReadUrl> attachmentUrl(
    int chatId,
    int messageId,
    int attachmentId,
  ) => _api.attachmentUrl(chatId, messageId, attachmentId);
}
