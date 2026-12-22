import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:inkstryq/controllers/post_controller.dart';
import 'package:inkstryq/models/post_model.dart';
import 'package:inkstryq/pages/feed/post_components/post_base.dart';

void main() {
  testWidgets('share opens repost choices and quote composer preview', (
    tester,
  ) async {
    Get.testMode = true;
    Get.put(PostController());
    addTearDown(Get.reset);

    final post = PostModel(
      id: '42',
      userId: 'author-1',
      userName: 'Original Author',
      userAvatar: '',
      userHandle: 'original_author',
      userRole: '',
      content: 'Original post content',
      createdAt: DateTime(2026, 12, 20),
      type: PostType.text,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: PostBase(post: post)),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.share_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Repost'), findsOneWidget);
    expect(find.text('Quote'), findsOneWidget);

    await tester.tap(find.text('Quote'));
    await tester.pumpAndSettle();
    expect(find.text('Add your thoughts to this post'), findsOneWidget);
    expect(find.text('Original post content'), findsOneWidget);
  });
}
