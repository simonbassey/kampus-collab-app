import 'package:get/get.dart';

import '../pages/feed/post_components/comment_item.dart';
import '../services/comment_service.dart';

class CommentController extends GetxController {
  final CommentService _commentService = CommentService();
  static const int pageSize = 20;
  final RxList<CommentModel> comments = <CommentModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxString currentPostId = ''.obs;
  final RxBool hasMore = true.obs;
  final Map<String, RxBool> replyLoading = <String, RxBool>{};
  final Map<String, RxBool> replyHasMore = <String, RxBool>{};
  final Map<String, int> _replyPages = <String, int>{};
  int _page = 0;

  Future<void> loadComments(String postId, {bool refresh = true}) async {
    if (isLoading.value || isLoadingMore.value) return;
    if (!refresh && !hasMore.value) return;
    currentPostId.value = postId;
    final page = refresh ? 0 : _page + 1;
    if (page == 0) {
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }
    error.value = '';
    try {
      final raw = await _commentService.getComments(
        postId,
        page: page,
        pageSize: pageSize,
      );
      final parsed = await _parsePage(raw);
      if (page == 0) {
        comments.assignAll(parsed);
      } else {
        comments.addAll(parsed);
      }
      _page = page;
      hasMore.value = raw.length == pageSize;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<List<CommentModel>> _parsePage(List<Map<String, dynamic>> raw) async {
    return Future.wait(
      raw.map((data) async {
        final comment = _parseCommentData(data);
        try {
          final summary = await _commentService.getCommentReactionSummary(
            comment.id,
          );
          _applyReactionSummary(comment, summary);
        } catch (_) {}
        return comment;
      }),
    );
  }

  CommentModel _parseCommentData(Map<String, dynamic> data) {
    return CommentModel(
      id: data['id']?.toString() ?? '',
      postId: data['postId']?.toString() ?? currentPostId.value,
      userId: (data['authorId'] ?? data['userId'] ?? '').toString(),
      userName:
          (data['authorName'] ?? data['userName'] ?? 'Unknown User').toString(),
      userAvatar:
          data.containsKey('authorAvatar')
              ? data['authorAvatar'] as String?
              : data['userAvatar'] as String?,
      userHandle:
          (data['authorUsername'] ?? data['userHandle'] ?? '').toString(),
      content: (data['content'] ?? '').toString(),
      createdAt:
          DateTime.tryParse(data['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      likes: (data['reactionCount'] as num?)?.toInt() ?? 0,
      replyCount: (data['replyCount'] as num?)?.toInt() ?? 0,
    );
  }

  void _applyReactionSummary(
    CommentModel comment,
    Map<String, dynamic> summary,
  ) {
    comment.likes = (summary['totalCount'] as num?)?.toInt() ?? comment.likes;
    comment.isLiked = summary['myReaction'] != null;
  }

  Future<CommentModel?> addComment({
    required String content,
    String? parentCommentId,
  }) async {
    if (currentPostId.isEmpty) {
      error.value = 'No active post selected';
      return null;
    }
    isLoading.value = true;
    error.value = '';
    try {
      final data = await _commentService.addComment(
        postId: currentPostId.value,
        content: content,
        parentCommentId: parentCommentId,
      );
      final created = _parseCommentData(data);
      if (parentCommentId == null) {
        comments.insert(0, created);
      } else {
        final parent = _findComment(parentCommentId);
        if (parent != null) {
          parent.replies.add(created);
          parent.replyCount++;
          comments.refresh();
        }
      }
      return created;
    } catch (e) {
      error.value = e.toString();
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadReplies(CommentModel parent, {bool refresh = true}) async {
    final loading = replyLoading.putIfAbsent(parent.id, () => false.obs);
    final more = replyHasMore.putIfAbsent(parent.id, () => true.obs);
    if (loading.value || (!refresh && !more.value)) return;
    final page = refresh ? 0 : (_replyPages[parent.id] ?? 0) + 1;
    loading.value = true;
    try {
      final raw = await _commentService.getReplies(
        currentPostId.value,
        parent.id,
        page: page,
        pageSize: pageSize,
      );
      final parsed = await _parsePage(raw);
      if (refresh) {
        parent.replies
          ..clear()
          ..addAll(parsed);
      } else {
        parent.replies.addAll(parsed);
      }
      _replyPages[parent.id] = page;
      more.value = raw.length == pageSize;
      comments.refresh();
    } catch (e) {
      error.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  Future<bool> toggleCommentReaction(CommentModel comment) async {
    try {
      final result = await _commentService.toggleCommentReaction(comment.id);
      final action = result['action']?.toString().toLowerCase();
      if (action == 'created' || action == '1') {
        comment.likes++;
        comment.isLiked = true;
      } else if (action == 'removed' || action == '3') {
        comment.likes = (comment.likes - 1).clamp(0, 1 << 30).toInt();
        comment.isLiked = false;
      }
      comments.refresh();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteComment(String commentId) async {
    try {
      final success = await _commentService.deleteComment(
        currentPostId.value,
        commentId,
      );
      if (!success) return false;
      for (final comment in comments) {
        if (comment.id == commentId) {
          comments.remove(comment);
          break;
        }
        final nestedRemoved = _removeNested(comment, commentId);
        if (nestedRemoved) break;
      }
      comments.refresh();
      return true;
    } catch (_) {
      return false;
    }
  }

  CommentModel? _findComment(String id) {
    for (final comment in comments) {
      if (comment.id == id) return comment;
      for (final reply in comment.replies) {
        final found = _findIn(reply, id);
        if (found != null) return found;
      }
    }
    return null;
  }

  CommentModel? _findIn(CommentModel node, String id) {
    if (node.id == id) return node;
    for (final child in node.replies) {
      final found = _findIn(child, id);
      if (found != null) return found;
    }
    return null;
  }

  bool _removeNested(CommentModel parent, String id) {
    final index = parent.replies.indexWhere((reply) => reply.id == id);
    if (index >= 0) {
      parent.replies.removeAt(index);
      parent.replyCount = (parent.replyCount - 1).clamp(0, 1 << 30).toInt();
      return true;
    }
    for (final reply in parent.replies) {
      if (_removeNested(reply, id)) return true;
    }
    return false;
  }
}
