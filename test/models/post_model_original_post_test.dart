import 'package:flutter_test/flutter_test.dart';
import 'package:inkstryq/models/post_model.dart';

void main() {
  test('parses original post fields and counts from the API DTO', () {
    final post = PostModel.fromJson({
      'id': 11,
      'creatorName': 'Reposter',
      'creatorUsername': 'reposter',
      'postType': 'Repost',
      'parentId': 9,
      'originalPostUnavailable': false,
      'originalPost': {
        'id': 9,
        'creatorId': 'author-id',
        'creatorName': 'Original author',
        'creatorUsername': 'original_author',
        'creatorAvatar': 'https://example.com/avatar.png',
        'institutionName': 'Example University',
        'institutionAcronym': 'EXU',
        'institutionLogoUrl': 'https://example.com/logo.png',
        'content': 'Original content',
        'contentType': 'Text',
        'mediaUrls': ['https://example.com/image.png'],
        'createdAt': '2026-12-20T10:00:00Z',
        'commentCount': 2,
        'reactionCount': 3,
        'repostCount': 4,
        'quoteCount': 5,
      },
    });

    expect(post.postType, ApiPostType.Repost);
    expect(post.parentId, '9');
    expect(post.originalPostUnavailable, isFalse);
    expect(post.parentPost?.userName, 'Original author');
    expect(post.parentPost?.userHandle, 'original_author');
    expect(post.parentPost?.institutionName, 'Example University');
    expect(post.parentPost?.institutionAcronym, 'EXU');
    expect(post.parentPost?.institutionLogoUrl, 'https://example.com/logo.png');
    expect(post.parentPost?.images, ['https://example.com/image.png']);
    expect(post.parentPost?.comments, 2);
    expect(post.parentPost?.likes, 3);
    expect(post.parentPost?.shares, 4);
    expect(post.parentPost?.quotes, 5);
  });

  test('preserves original post unavailable state', () {
    final post = PostModel.fromJson({
      'id': 11,
      'postType': 'Quote',
      'originalPostUnavailable': true,
    });

    expect(post.originalPostUnavailable, isTrue);
    expect(post.parentPost, isNull);
  });
}
