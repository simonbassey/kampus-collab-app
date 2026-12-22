import 'package:get/get.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';

class PostController extends GetxController {
  final PostService _postService = PostService();

  // Observable lists and properties
  RxList<PostModel> posts = <PostModel>[].obs;
  RxList<PostModel> userPosts = <PostModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool isLoadingUserPosts = false.obs;
  RxString error = ''.obs;
  static const int feedPageSize = 20;
  int feedPage = 0;
  bool hasMore = true;
  RxBool isLoadingMore = false.obs;
  final Map<String, PostModel> _locallyInsertedPosts = <String, PostModel>{};
  final Set<String> _mutatingPostIds = <String>{};
  final RxSet<String> deletedPostIds = <String>{}.obs;

  Future<void> loadFeed({bool refresh = false, bool showLoading = true}) async {
    if (isLoading.value || isLoadingMore.value) return;
    if (!refresh && !hasMore && posts.isNotEmpty) return;

    final requestedPage = refresh ? 0 : (posts.isEmpty ? 0 : feedPage + 1);
    if (requestedPage == 0 && showLoading && posts.isEmpty) {
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }
    error.value = '';
    try {
      final result = await _postService.getFeed(
        page: requestedPage,
        pageSize: feedPageSize,
      );
      final fetchedPosts =
          result.posts
              .where((post) => !deletedPostIds.contains(post.id))
              .toList();
      await _hydratePostReactions(fetchedPosts);
      if (refresh || requestedPage == 0) {
        final serverIds = fetchedPosts.map((post) => post.id).toSet();
        _locallyInsertedPosts.removeWhere((id, _) => serverIds.contains(id));
        posts.assignAll([..._locallyInsertedPosts.values, ...fetchedPosts]);
      } else {
        final existingIds = posts.map((post) => post.id).toSet();
        posts.addAll(
          fetchedPosts.where((post) => !existingIds.contains(post.id)),
        );
      }
      feedPage = requestedPage;
      hasMore = result.hasMore;
    } catch (e) {
      error.value = 'API error: $e';
      print('PostController: Error loading feed: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<List<PostModel>> searchPosts(String searchTerm, {int page = 0}) {
    return _postService
        .searchPosts(searchTerm: searchTerm, page: page, pageSize: feedPageSize)
        .then((result) async {
          await _hydratePostReactions(result.posts);
          return result.posts;
        });
  }

  Future<void> _hydratePostReactions(List<PostModel> items) async {
    await Future.wait(
      items.map((post) async {
        if (post.id.isEmpty) return;
        try {
          final summary = await _postService.getPostReactionSummary(post.id);
          post.likes = (summary['totalCount'] as num?)?.toInt() ?? post.likes;
          post.isLiked = summary['myReaction'] != null;
        } catch (_) {}
      }),
    );
  }

  Future<({List<PostModel> posts, bool hasMore})> getRelatedPosts(
    String postId,
    String relation, {
    int page = 0,
  }) async {
    final result = await _postService.getRelatedPosts(
      postId,
      relation,
      page: page,
    );
    await _hydratePostReactions(result.posts);
    return result;
  }

  void adjustCommentCount(String postId, int difference) {
    final post = _findPost(postId);
    if (post == null) return;
    post.comments = (post.comments + difference).clamp(0, 1 << 30).toInt();
    posts.refresh();
    userPosts.refresh();
  }

  Future<bool> createRepost(String postId, {String? quote}) async {
    try {
      await _postService.createRepost(postId, quote: quote);
      final original = _findPost(postId);
      if (original != null && quote == null) {
        original.shares++;
        posts.refresh();
      }
      await loadFeed(refresh: true, showLoading: false);
      return true;
    } catch (e) {
      error.value = e.toString();
      return false;
    }
  }

  Future<bool> editPost(PostModel post, String content) async {
    if (!_mutatingPostIds.add(post.id)) return false;
    try {
      await _postService.updatePost(
        postId: post.id,
        content: content,
        mediaUrls: post.images,
        audience: post.audience,
      );
      post.content = content;
      for (final item in [
        ...posts,
        ...userPosts,
        ..._locallyInsertedPosts.values,
      ]) {
        if (item.id == post.id) item.content = content;
      }
      posts.refresh();
      userPosts.refresh();
      return true;
    } catch (e) {
      error.value = e.toString();
      return false;
    } finally {
      _mutatingPostIds.remove(post.id);
    }
  }

  Future<bool> deletePost(PostModel post) async {
    if (!_mutatingPostIds.add(post.id)) return false;
    try {
      await _postService.deletePost(post.id);
      posts.removeWhere((item) => item.id == post.id);
      userPosts.removeWhere((item) => item.id == post.id);
      deletedPostIds.add(post.id);
      _locallyInsertedPosts.remove(post.id);
      posts.refresh();
      userPosts.refresh();
      return true;
    } catch (e) {
      error.value = e.toString();
      return false;
    } finally {
      _mutatingPostIds.remove(post.id);
    }
  }

  void insertCreatedPost(PostModel post) {
    _locallyInsertedPosts[post.id] = post;
    final existingIndex = posts.indexWhere((item) => item.id == post.id);
    if (existingIndex != -1) posts.removeAt(existingIndex);
    posts.insert(0, post);
  }

  // Load all posts
  Future<void> loadPosts({bool showLoading = true}) async {
    if (showLoading) {
      isLoading.value = true;
    }
    error.value = '';

    try {
      print('PostController: Loading posts...');
      // Try to fetch posts from API
      final fetchedPosts = await _postService.getPosts();
      await _hydratePostReactions(fetchedPosts);

      print(
        'PostController: Received ${fetchedPosts.length} posts from service',
      );

      // Update posts list with fetched data (even if empty)
      posts.value =
          fetchedPosts
              .where((post) => !deletedPostIds.contains(post.id))
              .toList();

      if (fetchedPosts.isEmpty) {
        print('PostController: No posts available - showing empty feed');
        error.value = ''; // Clear error since API call was successful
      } else {
        print(
          'PostController: Successfully loaded ${fetchedPosts.length} posts',
        );
      }
    } catch (e) {
      error.value = 'API error: $e';
      print('PostController: Error loading posts: $e');
      // Don't add mock data - let the UI show error state
    } finally {
      if (showLoading) {
        isLoading.value = false;
      }
    }
  }

  // Load user-specific posts
  Future<void> loadUserPosts(String userId) async {
    isLoadingUserPosts.value = true;
    error.value = '';

    try {
      print('PostController: Loading posts for user: $userId...');

      // Fetch all posts and filter by userId
      final allPosts = await _postService.getPosts();
      final filteredPosts =
          allPosts
              .where(
                (post) =>
                    post.userId == userId && !deletedPostIds.contains(post.id),
              )
              .toList();

      print(
        'PostController: Found ${filteredPosts.length} posts for user $userId',
      );

      // Update userPosts list
      userPosts.value = filteredPosts;

      if (filteredPosts.isEmpty) {
        print('PostController: No posts found for this user');
        error.value = '';
      } else {
        print(
          'PostController: Successfully loaded ${filteredPosts.length} user posts',
        );
      }
    } catch (e) {
      error.value = 'Error loading user posts: $e';
      print('PostController: Error loading user posts: $e');
    } finally {
      isLoadingUserPosts.value = false;
    }
  }

  // Create a new post
  Future<PostModel?> createPost({
    required String content,
    String contentType = 'Text',
    List<String>? mediaUrls,
    String audience = 'Public',
    int? parentId,
    String postType = 'Original',
    List<Map<String, dynamic>> mentions = const [],
  }) async {
    isLoading.value = true;
    error.value = '';

    try {
      // Our PostService will always return something - either from API or locally created
      final newPost = await _postService.createPost(
        content: content,
        contentType: contentType,
        mediaUrls: mediaUrls,
        audience: audience,
        parentId: parentId,
        postType: postType,
        mentions: mentions,
      );

      insertCreatedPost(newPost);

      return newPost;
    } catch (e) {
      error.value = e.toString();
      print('Error creating post: $e');
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  // Get a specific post
  Future<PostModel?> getPostById(int postId) async {
    isLoading.value = true;
    error.value = '';

    try {
      final post = await _postService.getPostById(postId);
      return post;
    } catch (e) {
      error.value = e.toString();
      print('Error getting post: $e');
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  // Like a post
  Future<bool> likePost(String postId) async {
    try {
      final post = _findPost(postId);
      if (post == null) return false;
      return togglePostLike(post);
    } catch (e) {
      print('Error liking post: $e');
      return false;
    }
  }

  // Unlike a post
  Future<bool> unlikePost(String postId) async {
    try {
      final post = _findPost(postId);
      if (post == null) return false;
      return togglePostLike(post);
    } catch (e) {
      print('Error unliking post: $e');
      return false;
    }
  }

  PostModel? _findPost(String id) {
    final post = posts.firstWhereOrNull((item) => item.id == id);
    return post ?? userPosts.firstWhereOrNull((item) => item.id == id);
  }

  Future<bool> togglePostLike(PostModel post) async {
    final result = await _postService.reactToPost(post.id);
    final action = result['action']?.toString().toLowerCase();
    if (action == 'created' || action == '1') {
      post.likes++;
      post.isLiked = true;
    } else if (action == 'removed' || action == '3') {
      post.likes = (post.likes - 1).clamp(0, 1 << 30).toInt();
      post.isLiked = false;
    } else if (action == 'updated' || action == '2') {
      post.isLiked = true;
    }
    posts.refresh();
    userPosts.refresh();
    return true;
  }
}
