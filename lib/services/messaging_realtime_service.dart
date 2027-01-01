import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../constants/api.dart';
import '../models/messaging_models.dart';
import 'api_service.dart';
import 'auth_token_store.dart';

/// Small SignalR JSON-protocol client for the backend MessagingHub contract.
/// The caller supplies the installation ID previously registered with /api/devices.
class MessagingRealtimeService {
  MessagingRealtimeService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _heartbeat;
  int _invocationId = 0;
  final _messages = StreamController<ChatMessage>.broadcast();
  final _reads = StreamController<ChatReadState>.broadcast();
  final _readUpdates = StreamController<ConversationReadUpdate>.broadcast();
  final _receipts = StreamController<MessageReceipt>.broadcast();
  Stream<ChatMessage> get messages => _messages.stream;
  Stream<ChatReadState> get readStates => _reads.stream;
  Stream<ConversationReadUpdate> get readUpdates => _readUpdates.stream;
  Stream<MessageReceipt> get receipts => _receipts.stream;

  Future<void> connect({
    required int chatId,
    required String installationId,
  }) async {
    await disconnect();
    final negotiateUri = Uri.parse(
      '${ApiConstants.messagingHub}/negotiate?negotiateVersion=1',
    );
    final response = await _api.post(negotiateUri.toString(), '{}');
    if (!ApiConstants.isSuccessfulStatusCode(response.statusCode)) {
      throw StateError(
        'SignalR negotiation failed (HTTP ${response.statusCode}).',
      );
    }
    final negotiation = jsonDecode(response.body) as Map<String, dynamic>;
    final connectionToken = negotiation['connectionToken'] as String?;
    final token =
        negotiation['accessToken'] as String? ??
        await AuthTokenStore.getAccessToken();
    final negotiatedUrl = negotiation['url'] as String?;
    if ((negotiatedUrl == null && connectionToken == null) ||
        token == null ||
        token.isEmpty)
      throw StateError('SignalR authentication is unavailable.');
    final base = Uri.parse(negotiatedUrl ?? ApiConstants.messagingHub);
    final ws = base.replace(
      scheme: base.scheme == 'https' ? 'wss' : 'ws',
      queryParameters: {
        ...base.queryParameters,
        'access_token': token,
        'installationId': installationId,
        if (negotiatedUrl == null) 'id': connectionToken!,
      },
    );
    final channel = WebSocketChannel.connect(ws);
    _channel = channel;
    await channel.ready;
    channel.sink.add('{"protocol":"json","version":1}\u001e');
    _subscription = channel.stream.listen(
      _handleFrames,
      onError: (Object error) {
        _messages.addError(error);
      },
      onDone: () {},
    );
    _invoke('JoinConversation', [chatId]);
    _heartbeat = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (!identical(_channel, channel)) {
        timer.cancel();
        return;
      }
      _invoke('Heartbeat', const []);
    });
  }

  void _handleFrames(dynamic frame) {
    processServerFrame(frame);
  }

  /// Processes one SignalR JSON protocol WebSocket frame payload.
  void processServerFrame(dynamic frame) {
    for (final part in frame.toString().split('\u001e')) {
      if (part.isEmpty) continue;
      final data = jsonDecode(part);
      if (data is! Map || data['type'] != 1) continue;
      final target = data['target']?.toString().toLowerCase();
      final args = data['arguments'];
      if (args is! List || args.isEmpty || args.first is! Map) continue;
      final payload = Map<String, dynamic>.from(args.first as Map);
      if (target == 'messagereceiptupdated')
        _receipts.add(MessageReceipt.fromJson(payload));
      if (target == 'messagecreated' || target == 'messagedeleted')
        _messages.add(ChatMessage.fromJson(payload));
      if (target == 'readstateupdated' && payload['state'] is Map) {
        final state = ChatReadState.fromJson(
          Map<String, dynamic>.from(payload['state'] as Map),
        );
        _reads.add(state);
        if (payload['chatId'] is num && payload['recipientUserId'] != null) {
          _readUpdates.add(
            ConversationReadUpdate(
              chatId: (payload['chatId'] as num).toInt(),
              recipientUserId: payload['recipientUserId'].toString(),
              state: state,
            ),
          );
        }
      }
    }
  }

  void _invoke(String target, List<Object?> arguments) {
    final channel = _channel;
    if (channel == null) return;
    channel.sink.add(
      '${jsonEncode({'type': 1, 'invocationId': '${++_invocationId}', 'target': target, 'arguments': arguments})}\u001e',
    );
  }

  Future<void> disconnect() async {
    _heartbeat?.cancel();
    _heartbeat = null;
    await _subscription?.cancel();
    _subscription = null;
    final current = _channel;
    _channel = null;
    await current?.sink.close();
  }

  Future<void> dispose() async {
    await disconnect();
    await _messages.close();
    await _reads.close();
    await _readUpdates.close();
    await _receipts.close();
  }
}
