import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkstryq/services/messaging_realtime_service.dart';

void main() {
  test(
    'parses MessageReceiptUpdated with nullable receipt timestamps intact',
    () async {
      final realtime = MessagingRealtimeService();
      final received = realtime.receipts.first;
      realtime.processServerFrame(
        '${jsonEncode({
              'type': 1,
              'target': 'MessageReceiptUpdated',
              'arguments': [
                {
                  'chatId': 12,
                  'messageId': 31,
                  'recipientUserId': 'peer',
                  'deliveredAt': null,
                  'readAt': null,
                  'isDelivered': true,
                  'isRead': false,
                },
              ],
            })}\u001e',
      );
      final receipt = await received;
      expect(receipt.chatId, 12);
      expect(receipt.messageId, 31);
      expect(receipt.deliveredAt, isNull);
      expect(receipt.readAt, isNull);
      expect(receipt.isDelivered, true);
      expect(receipt.isRead, false);
      await realtime.dispose();
    },
  );
}
