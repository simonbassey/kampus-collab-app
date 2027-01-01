import 'package:flutter_test/flutter_test.dart';
import 'package:inkstryq/models/messaging_models.dart';
import 'package:inkstryq/repositories/messaging_repository.dart';
import 'package:inkstryq/services/messaging_api_service.dart';

class _Api extends MessagingApiService {
  int? chat;
  @override
  Future<ChatMessagePage> history(
    int chatId, {
    String? before,
    String? after,
    int pageSize = 50,
  }) async {
    chat = chatId;
    return const ChatMessagePage(
      messages: [],
      olderCursor: null,
      newerCursor: null,
      hasOlder: false,
      hasNewer: false,
    );
  }
}

void main() {
  test('repository forwards conversation history request', () async {
    final api = _Api();
    final result = await MessagingRepository(
      apiService: api,
    ).history(21, before: 'cursor');
    expect(api.chat, 21);
    expect(result.messages, isEmpty);
  });
}
