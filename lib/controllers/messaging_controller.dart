import 'dart:async';
import 'dart:io';
import 'package:get/get.dart';
import '../models/messaging_models.dart';
import '../models/people_models.dart';
import '../repositories/messaging_repository.dart';
import '../services/messaging_realtime_service.dart';
import '../services/messaging_installation_service.dart';

enum OutgoingMessageStatus {
  sending,
  sent,
  failed,
  uploadingAttachment,
  attachmentFailed,
}

class _OutgoingMessageState {
  _OutgoingMessageState(
    this.message, {
    this.attachment,
    this.fileName,
    this.contentType,
    required this.attachmentOnly,
  }) : orderAt = message.sentAt;

  ChatMessage message;
  final DateTime orderAt;
  File? attachment;
  final String? fileName;
  final String? contentType;
  final bool attachmentOnly;
  OutgoingMessageStatus status = OutgoingMessageStatus.sending;
  bool inFlight = false;
}

class MessagingController extends GetxController {
  MessagingController({
    MessagingRepository? repository,
    MessagingRealtimeService? realtime,
    MessagingInstallationService? installation,
  }) : _repository = repository ?? MessagingRepository(),
       _realtime = realtime,
       _installation = installation ?? MessagingInstallationService();
  final MessagingRepository _repository;
  final MessagingRealtimeService? _realtime;
  final MessagingInstallationService _installation;
  StreamSubscription? _messageSubscription;
  StreamSubscription? _readSubscription;
  StreamSubscription? _readUpdateSubscription;
  StreamSubscription? _receiptSubscription;
  final messages = <ChatMessage>[].obs;
  final Map<String, _OutgoingMessageState> _outgoingMessages = {};
  int _nextOptimisticMessageId = 0;
  int _activeSends = 0;
  DateTime? _lastOptimisticSentAt;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isSending = false.obs;
  final error = ''.obs;
  final conversationsError = ''.obs;
  final incomingRequests = <MessageRequest>[].obs;
  final outgoingRequests = <MessageRequest>[].obs;
  final pendingRequests = <MessageRequest>[].obs;
  final isLoadingRequests = false.obs;
  final requestsError = ''.obs;
  final isResolvingRequest = <int>{}.obs;
  final blockedUserIds = <String>{}.obs;
  final hasOlder = false.obs;
  final readState = const ChatReadState().obs;
  final conversations = <ConversationListItem>[].obs;
  final isLoadingConversations = false.obs;
  final isLoadingMoreConversations = false.obs;
  final isStartingConversation = false.obs;
  final hasMoreConversations = true.obs;
  final currentUserId = RxnString();
  final deliveryReceiptsByMessage = <int, List<MessageReceipt>>{}.obs;
  int? _chatId;
  String? _olderCursor;
  String? _installationId;
  int _conversationPage = 1;
  static const _conversationPageSize = 20;
  int _generation = 0;
  final Set<String> _createdButUnresolved = {};

  Future<void> loadConversations({bool refresh = false}) async {
    if (isLoadingConversations.value || isLoadingMoreConversations.value)
      return;
    if (refresh) {
      _conversationPage = 1;
      hasMoreConversations.value = true;
      conversations.clear();
      isLoadingConversations.value = true;
    } else if (conversations.isEmpty) {
      isLoadingConversations.value = true;
    } else {
      if (!hasMoreConversations.value) return;
      isLoadingMoreConversations.value = true;
    }
    conversationsError.value = '';
    try {
      currentUserId.value ??= await _installation.currentUserId();
      final page = await _repository.conversations(
        page: _conversationPage,
        pageSize: _conversationPageSize,
      );
      if (_conversationPage == 1)
        conversations.assignAll(page.items);
      else
        conversations.addAll(page.items);
      _conversationPage = page.page + 1;
      hasMoreConversations.value = page.hasMore;
    } catch (e) {
      conversationsError.value = e.toString();
    } finally {
      isLoadingConversations.value = false;
      isLoadingMoreConversations.value = false;
    }
  }

  Future<ConversationListItem> openOrCreateDirectConversation(
    String participantId,
  ) async {
    final otherUserId = participantId.trim();
    if (otherUserId.isEmpty) {
      throw ArgumentError.value(
        participantId,
        'participantId',
        'Must not be empty',
      );
    }
    if (isStartingConversation.value) {
      throw StateError('Another conversation is already being opened.');
    }

    isStartingConversation.value = true;
    conversationsError.value = '';
    try {
      currentUserId.value ??= await _installation.currentUserId();
      final selfId = currentUserId.value;
      if (selfId == null || selfId.isEmpty) {
        throw StateError('The authenticated user ID is unavailable.');
      }
      if (selfId == otherUserId) {
        throw ArgumentError.value(
          participantId,
          'participantId',
          'Cannot start a conversation with the current user',
        );
      }

      var conversation = await _findDirectConversation(otherUserId, selfId);
      if (conversation != null) {
        _createdButUnresolved.remove(otherUserId);
        return conversation;
      }
      if (_createdButUnresolved.contains(otherUserId)) {
        throw StateError(
          'The previous create request succeeded, but the conversation is not '
          'available in the conversation list yet. Refresh Inbox before trying again.',
        );
      }

      await _repository.createConversation(participantIds: [otherUserId]);
      _createdButUnresolved.add(otherUserId);
      conversation = await _findDirectConversation(otherUserId, selfId);
      if (conversation == null) {
        throw StateError(
          'The conversation was created, but it is not available in the '
          'conversation list yet. Refresh Inbox before trying again.',
        );
      }
      _createdButUnresolved.remove(otherUserId);
      return conversation;
    } catch (exception) {
      conversationsError.value = exception.toString();
      rethrow;
    } finally {
      isStartingConversation.value = false;
    }
  }

  Future<ConversationStart> initiateDirectConversation(
    String participantId, {
    required String initialMessage,
  }) async {
    final otherUserId = participantId.trim();
    if (otherUserId.isEmpty) throw ArgumentError.value(participantId);
    if (isStartingConversation.value) {
      throw StateError('Another conversation is already being opened.');
    }
    isStartingConversation.value = true;
    conversationsError.value = '';
    try {
      currentUserId.value ??= await _installation.currentUserId();
      final selfId = currentUserId.value;
      if (selfId == null || selfId.isEmpty) {
        throw StateError('The authenticated user ID is unavailable.');
      }
      if (selfId == otherUserId) throw ArgumentError('Cannot message yourself.');
      if (initialMessage.trim().isEmpty) {
        throw ArgumentError.value(
          initialMessage,
          'initialMessage',
          'Write a first message to start this conversation or request.',
        );
      }
      return await _repository.initiateConversation(
        participantIds: [otherUserId],
        initialMessage: initialMessage.trim(),
        initialMessageClientId: _repository.newClientMessageId(),
      );
    } catch (exception) {
      conversationsError.value = exception.toString();
      rethrow;
    } finally {
      isStartingConversation.value = false;
    }
  }

  Future<void> loadMessageRequests() async {
    if (isLoadingRequests.value) return;
    isLoadingRequests.value = true;
    requestsError.value = '';
    try {
      currentUserId.value ??= await _installation.currentUserId();
      final pending = <MessageRequest>[];
      var pageNumber = 0;
      var hasMore = true;
      while (hasMore) {
        final page = await _repository.pendingRequests(page: pageNumber);
        pending.addAll(
          page.items.where(
            (request) => request.status == MessageRequestStatus.pending,
          ),
        );
        hasMore = page.hasMore;
        pageNumber++;
      }
      pendingRequests.assignAll(pending);
      incomingRequests.assignAll(
        pending.where((request) => request.recipientId == currentUserId.value),
      );
      outgoingRequests.assignAll(
        pending.where((request) => request.senderId == currentUserId.value),
      );
    } catch (exception) {
      requestsError.value = exception.toString();
    } finally {
      isLoadingRequests.value = false;
    }
  }

  Future<MessageRequest> resolveMessageRequest(int id, String action) async {
    if (!isResolvingRequest.add(id)) {
      throw StateError('This message request is already being updated.');
    }
    isResolvingRequest.refresh();
    try {
      final result = await _repository.resolveRequest(id, action);
      await loadMessageRequests();
      return result;
    } finally {
      isResolvingRequest.remove(id);
      isResolvingRequest.refresh();
    }
  }

  Future<MessagingPrivacySettings> getMessagingPrivacy() =>
      _repository.messagingPrivacy();

  Future<MessagingPrivacySettings> setMessagingPrivacy(String value) =>
      _repository.updateMessagingPrivacy(value);

  Future<void> blockUser(String userId) async {
    await _repository.blockUser(userId);
    blockedUserIds.add(userId);
    blockedUserIds.refresh();
  }

  Future<void> unblockUser(String userId) async {
    await _repository.unblockUser(userId);
    blockedUserIds.remove(userId);
    blockedUserIds.refresh();
  }

  Future<ConversationListItem?> _findDirectConversation(
    String otherUserId,
    String selfId,
  ) async {
    final items = <ConversationListItem>[];
    var pageNumber = 1;
    while (true) {
      final page = await _repository.conversations(
        page: pageNumber,
        pageSize: _conversationPageSize,
      );
      items.addAll(page.items);
      conversations.assignAll(items);
      _conversationPage = page.page + 1;
      hasMoreConversations.value = page.hasMore;

      for (final item in page.items) {
        final participantIds =
            item.participants.map((participant) => participant.id).toSet();
        if (!item.isGroupChat &&
            participantIds.contains(selfId) &&
            participantIds.contains(otherUserId)) {
          return item;
        }
      }

      if (!page.hasMore) return null;
      if (page.items.isEmpty || page.page < pageNumber) {
        throw const FormatException(
          'Conversation pagination did not advance as expected.',
        );
      }
      pageNumber = page.page + 1;
    }
  }

  Future<RegisteredDevice> registerInstallation({
    required String platformToken,
    required bool isIos,
  }) async {
    final device = await _installation.register(
      token: platformToken,
      isIos: isIos,
    );
    _installationId =
        device.installationId ?? await _installation.installationId();
    return device;
  }

  Future<void> openChat(int chatId, {String? installationId}) async {
    if (chatId <= 0) {
      error.value = 'Conversation is unavailable.';
      return;
    }
    final generation = ++_generation;
    _chatId = chatId;
    isLoading.value = true;
    error.value = '';
    messages.clear();
    try {
      currentUserId.value ??= await _installation.currentUserId();
      _installationId =
          installationId ?? await _installation.registeredInstallationId();
    } catch (e) {
      error.value = 'Device installation could not be loaded: $e';
      _installationId = null;
    }
    deliveryReceiptsByMessage.clear();
    await _messageSubscription?.cancel();
    await _readSubscription?.cancel();
    await _readUpdateSubscription?.cancel();
    await _receiptSubscription?.cancel();
    if (_installationId != null && _realtime != null) {
      try {
        await _realtime.connect(
          chatId: chatId,
          installationId: _installationId!,
        );
        _messageSubscription = _realtime.messages.listen(
          _handleRealtimeMessage,
          onError: (Object e) => error.value = e.toString(),
        );
        _readSubscription = _realtime.readStates.listen(
          applyReadState,
          onError: (Object e) => error.value = e.toString(),
        );
        _readUpdateSubscription = _realtime.readUpdates.listen(
          _applyReadUpdate,
          onError: (Object e) => error.value = e.toString(),
        );
        _receiptSubscription = _realtime.receipts.listen(
          _applyReceipt,
          onError: (Object e) => error.value = e.toString(),
        );
      } catch (e) {
        error.value = 'Live updates unavailable: $e';
      }
    }
    try {
      final results = await Future.wait([
        _repository.history(chatId),
        _repository.readState(chatId),
      ]);
      if (generation != _generation) return;
      final page = results[0] as ChatMessagePage;
      final reconciled =
          <int, ChatMessage>{
              for (final message in page.messages) message.id: message,
              for (final message in messages.where(
                (message) => message.chatId == chatId,
              ))
                message.id: message,
              for (final state in _outgoingMessages.values.where(
                (state) => state.message.chatId == chatId,
              ))
                state.message.id: state.message,
            }.values.toList()
            ..sort((a, b) {
              final byTime = _orderingTimestamp(a).compareTo(
                _orderingTimestamp(b),
              );
              return byTime != 0 ? byTime : a.id.compareTo(b.id);
            });
      messages.assignAll(reconciled);
      _olderCursor = page.olderCursor;
      hasOlder.value = page.hasOlder;
      readState.value = results[1] as ChatReadState;
      final incoming =
          currentUserId.value == null
              ? <ChatMessage>[]
              : messages
                  .where((message) => message.senderId != currentUserId.value)
                  .toList();
      final newest = incoming.isNotEmpty ? incoming.last : null;
      if (newest != null &&
          newest.id > (readState.value.lastReadMessageId ?? 0))
        await markRead(newest.id);
      await _acknowledgeReceived(reconciled);
      unawaited(_refreshOutgoingReceipts(reconciled));
    } catch (e) {
      if (generation == _generation) error.value = e.toString();
    } finally {
      if (generation == _generation) isLoading.value = false;
    }
  }

  Future<void> loadOlder() async {
    final chatId = _chatId;
    if (chatId == null ||
        !hasOlder.value ||
        isLoadingMore.value ||
        _olderCursor == null)
      return;
    isLoadingMore.value = true;
    try {
      final page = await _repository.history(chatId, before: _olderCursor);
      messages.insertAll(
        0,
        page.messages.where((m) => !messages.any((old) => old.id == m.id)),
      );
      _olderCursor = page.olderCursor;
      hasOlder.value = page.hasOlder;
      await _acknowledgeReceived(page.messages);
      unawaited(_refreshOutgoingReceipts(page.messages));
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<bool> send(String text) async {
    return await sendMessage(text, clientMessageId: newClientMessageId()) !=
        null;
  }

  String newClientMessageId() => _repository.newClientMessageId();

  Future<ChatMessage?> sendMessage(
    String text, {
    required String clientMessageId,
    bool attachmentOnly = false,
    File? attachment,
    String? fileName,
    String? contentType,
  }) async {
    final chatId = _chatId;
    if (chatId == null ||
        (text.trim().isEmpty && !attachmentOnly) ||
        clientMessageId.trim().isEmpty) {
      return null;
    }
    final clientId = clientMessageId.trim();
    final existing = _outgoingMessages[clientId];
    if (existing != null) return existing.message;
    final optimistic = ChatMessage(
      id: --_nextOptimisticMessageId,
      chatId: chatId,
      senderId: currentUserId.value,
      clientMessageId: clientId,
      content: text.trim(),
      sentAt: _nextOptimisticTimestamp(),
      isDeleted: false,
    );
    final state = _OutgoingMessageState(
      optimistic,
      attachment: attachment,
      fileName: _attachmentFileName(fileName),
      contentType: contentType,
      attachmentOnly: attachmentOnly,
    );
    _outgoingMessages[clientId] = state;
    messages.add(optimistic);
    state.status = OutgoingMessageStatus.sending;
    error.value = '';
    messages.refresh();
    return _transmitOutgoing(state);
  }

  Future<ChatMessage?> _transmitOutgoing(_OutgoingMessageState state) async {
    if (state.inFlight) return state.message;
    state.inFlight = true;
    _activeSends++;
    isSending.value = true;
    try {
      if (state.message.id < 0) {
        final message = await _repository.send(
          state.message.chatId,
          state.message.content ?? '',
          clientMessageId: state.message.clientMessageId,
          attachmentOnly: state.attachmentOnly,
        );
        _replaceOutgoingMessage(state, message);
        unawaited(_refreshOutgoingReceipts([message]));
      }

      final attachment = state.attachment;
      if (attachment != null) {
        state.status = OutgoingMessageStatus.uploadingAttachment;
        messages.refresh();
        try {
          await _repository.uploadAttachment(
            state.message.chatId,
            state.message.id,
            attachment,
            fileName: state.fileName,
            contentType: state.contentType,
          );
          state.attachment = null;
        } catch (exception) {
          error.value = exception.toString();
          state.status = OutgoingMessageStatus.attachmentFailed;
          messages.refresh();
          return state.message;
        }
      }

      state.status = OutgoingMessageStatus.sent;
      state.inFlight = false;
      messages.refresh();
      return state.message;
    } catch (e) {
      error.value = e.toString();
      state.status = OutgoingMessageStatus.failed;
      messages.refresh();
      return null;
    } finally {
      state.inFlight = false;
      _activeSends--;
      isSending.value = _activeSends > 0;
    }
  }

  OutgoingMessageStatus? outgoingStatus(ChatMessage message) =>
      message.clientMessageId == null
          ? null
          : _outgoingMessages[message.clientMessageId]?.status;

  String? outgoingAttachmentName(ChatMessage message) =>
      message.clientMessageId == null
          ? null
          : _outgoingMessages[message.clientMessageId]?.fileName;

  Future<void> retryMessage(ChatMessage message) async {
    final clientId = message.clientMessageId;
    if (clientId == null) return;
    final state = _outgoingMessages[clientId];
    if (state == null ||
        state.inFlight ||
        (state.status != OutgoingMessageStatus.failed &&
            state.status != OutgoingMessageStatus.attachmentFailed)) {
      return;
    }
    if (state.status == OutgoingMessageStatus.attachmentFailed &&
        state.message.id > 0) {
      state.status = OutgoingMessageStatus.uploadingAttachment;
      messages.refresh();
      state.inFlight = true;
      _activeSends++;
      isSending.value = true;
      try {
        await _repository.uploadAttachment(
          state.message.chatId,
          state.message.id,
          state.attachment!,
          fileName: state.fileName,
          contentType: state.contentType,
        );
        state.attachment = null;
        state.status = OutgoingMessageStatus.sent;
      } catch (exception) {
        error.value = exception.toString();
        state.status = OutgoingMessageStatus.attachmentFailed;
      } finally {
        state.inFlight = false;
        _activeSends--;
        isSending.value = _activeSends > 0;
        messages.refresh();
      }
      return;
    }
    state.status = OutgoingMessageStatus.sending;
    messages.refresh();
    await _transmitOutgoing(state);
  }

  void _replaceOutgoingMessage(
    _OutgoingMessageState state,
    ChatMessage message,
  ) {
    final optimisticId = state.message.id;
    final existingIndex = messages.indexWhere(
      (item) =>
          item.clientMessageId == state.message.clientMessageId ||
          item.id == optimisticId ||
          item.id == message.id,
    );
    state.message = message;
    if (existingIndex >= 0) {
      messages[existingIndex] = message;
    } else {
      messages.add(message);
    }
    messages.refresh();
  }

  String? _attachmentFileName(String? value) =>
      value?.split(RegExp(r'[/\\]')).last;

  DateTime _nextOptimisticTimestamp() {
    final now = DateTime.now();
    final previous = _lastOptimisticSentAt;
    final next =
        previous != null && !now.isAfter(previous)
            ? previous.add(const Duration(microseconds: 1))
            : now;
    _lastOptimisticSentAt = next;
    return next;
  }

  DateTime _orderingTimestamp(ChatMessage message) =>
      _outgoingMessages[message.clientMessageId]?.orderAt ?? message.sentAt;

  Future<MessageAttachment?> upload(
    int messageId,
    File file, {
    String? fileName,
    String? contentType,
  }) async {
    final chatId = _chatId;
    if (chatId == null || messageId <= 0) return null;
    try {
      return await _repository.uploadAttachment(
        chatId,
        messageId,
        file,
        fileName: fileName,
        contentType: contentType,
      );
    } catch (e) {
      error.value = e.toString();
      return null;
    }
  }

  Future<void> markRead(int messageId) async {
    final chatId = _chatId;
    if (chatId == null) return;
    try {
      readState.value = await _repository.markRead(chatId, messageId);
    } catch (e) {
      error.value = e.toString();
    }
  }

  void addRealtimeMessage(ChatMessage message) {
    if (message.chatId != _chatId) return;
    final outgoing =
        message.clientMessageId == null
            ? null
            : _outgoingMessages[message.clientMessageId];
    if (outgoing != null) {
      _replaceOutgoingMessage(outgoing, message);
      return;
    }
    final index = messages.indexWhere(
      (item) =>
          item.id == message.id ||
          (message.clientMessageId != null &&
              item.clientMessageId == message.clientMessageId),
    );
    if (index >= 0) {
      messages[index] = message;
      return;
    }
    messages.add(message);
  }

  Future<void> _handleRealtimeMessage(ChatMessage message) async {
    addRealtimeMessage(message);
    await _acknowledgeReceived([message]);
    if (message.senderId == currentUserId.value)
      unawaited(_refreshOutgoingReceipts([message]));
  }

  Future<void> _acknowledgeReceived(List<ChatMessage> received) async {
    final chatId = _chatId;
    final installationId = _installationId;
    final userId = currentUserId.value;
    if (chatId == null || installationId == null || userId == null) return;
    final ids =
        received
            .where((message) => message.senderId != userId)
            .map((message) => message.id)
            .toSet()
            .toList();
    if (ids.isEmpty) return;
    try {
      for (var start = 0; start < ids.length; start += 100) {
        final end = start + 100 < ids.length ? start + 100 : ids.length;
        for (final receipt in await _repository.acknowledgeDelivered(
          chatId,
          installationId,
          ids.sublist(start, end),
        )) {
          _applyReceipt(receipt);
        }
      }
    } catch (e) {
      error.value = e.toString();
    }
  }

  Future<void> _refreshOutgoingReceipts(List<ChatMessage> items) async {
    final chatId = _chatId;
    final userId = currentUserId.value;
    if (chatId == null ||
        userId == null ||
        items.any((message) => message.chatId != chatId)) {
      return;
    }
    for (final message in items.where(
      (message) => message.senderId == userId,
    )) {
      try {
        for (final receipt in await _repository.deliveryReceipts(
          chatId,
          message.id,
        )) {
          _applyReceipt(receipt);
        }
      } catch (e) {
        error.value = e.toString();
      }
    }
  }

  void _applyReceipt(MessageReceipt receipt) {
    final existing =
        deliveryReceiptsByMessage[receipt.messageId] ??
        const <MessageReceipt>[];
    final updated = [
      ...existing.where(
        (item) => item.recipientUserId != receipt.recipientUserId,
      ),
      receipt,
    ];
    deliveryReceiptsByMessage[receipt.messageId] = updated;
  }

  void _applyReadUpdate(ConversationReadUpdate update) {
    if (update.chatId != _chatId || update.state.lastReadMessageId == null)
      return;
    for (final message in messages.where(
      (item) =>
          item.senderId == currentUserId.value &&
          item.id <= update.state.lastReadMessageId!,
    )) {
      _applyReceipt(
        MessageReceipt(
          chatId: update.chatId,
          messageId: message.id,
          recipientUserId: update.recipientUserId,
          deliveredAt: null,
          readAt: update.state.lastReadAt,
          isDelivered: true,
          isRead: true,
        ),
      );
    }
  }

  String? messageStatus(int messageId, {required int recipientCount}) {
    final receipts =
        deliveryReceiptsByMessage[messageId] ?? const <MessageReceipt>[];
    if (receipts.isEmpty) return 'Sent';
    final read = receipts.where((receipt) => receipt.isRead).length;
    if (recipientCount > 0 && read >= recipientCount) return 'Read';
    final delivered = receipts.where((receipt) => receipt.isDelivered).length;
    if (recipientCount > 0 && delivered >= recipientCount) return 'Delivered';
    return 'Sent';
  }

  void applyReadState(ChatReadState state) => readState.value = state;

  @override
  void onClose() {
    _messageSubscription?.cancel();
    _readSubscription?.cancel();
    _readUpdateSubscription?.cancel();
    _receiptSubscription?.cancel();
    _realtime?.dispose();
    super.onClose();
  }
}
