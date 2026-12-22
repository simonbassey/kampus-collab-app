import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkstryq/pages/feed/post_components/comment_item.dart';

CommentModel comment({String? avatar}) => CommentModel(
  id: '1',
  userId: 'user-1',
  userName: 'Comment Author',
  userAvatar: avatar,
  userHandle: 'comment_author',
  content: 'A comment',
  createdAt: DateTime(2026, 12, 20),
);

void main() {
  testWidgets('shows comment author name and username with null-avatar icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: CommentItem(comment: comment()))),
    );

    expect(find.text('Comment Author'), findsOneWidget);
    expect(find.text('comment_author'), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);
  });

  testWidgets('does not show the avatar placeholder for a non-null avatar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: CommentItem(comment: comment(avatar: '')))),
    );

    expect(find.byIcon(Icons.person), findsNothing);
  });
}
