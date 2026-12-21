import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/comment_controller.dart';
import '../../../controllers/post_controller.dart';
import '../../../controllers/student_profile_controller.dart';
import '../../../models/post_model.dart';
import 'text_post.dart';
import 'image_post.dart';
import 'link_post.dart';
import 'comment_item.dart';
import '../../../utils/profile_image_provider.dart';

class PostDetailScreen extends StatefulWidget {
  final PostModel post;
  final bool focusCommentInput;

  const PostDetailScreen({
    Key? key,
    required this.post,
    this.focusCommentInput = false,
  }) : super(key: key);

  static void show(
    BuildContext context,
    PostModel post, {
    bool focusCommentInput = false,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => PostDetailScreen(
              post: post,
              focusCommentInput: focusCommentInput,
            ),
      ),
    );
  }

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  late PostModel post;
  final TextEditingController _commentTextController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  bool _isSubmittingComment = false;
  bool _isSavingPost = false;
  late CommentController _commentsController;
  CommentModel? _replyingTo;
  String? get _currentUserId =>
      Get.isRegistered<StudentProfileController>()
          ? Get.find<StudentProfileController>().studentProfile.value?.userId
          : null;
  bool get _isAuthor => _currentUserId == post.userId;

  void _adjustPostCommentCount(int difference) {
    if (Get.isRegistered<PostController>()) {
      Get.find<PostController>().adjustCommentCount(post.id, difference);
    } else {
      post.comments = (post.comments + difference).clamp(0, 1 << 30).toInt();
    }
  }

  @override
  void initState() {
    super.initState();
    post = widget.post;
    _commentsController =
        Get.isRegistered<CommentController>()
            ? Get.find<CommentController>()
            : Get.put(CommentController());
    _commentsController.loadComments(post.id);

    // Focus on comment input if requested (after small delay for animation)
    if (widget.focusCommentInput) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _commentFocusNode.requestFocus();
        });
      });
    }
  }

  @override
  void dispose() {
    _commentTextController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Post', style: TextStyle(color: Colors.black)),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: _showPostOptions,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildPost(),
                  ),
                  const Divider(height: 1),
                  _buildCommentsList(),
                ],
              ),
            ),
          ),
          _buildCommentInput(),
        ],
      ),
    );
  }

  Widget _buildPost() {
    switch (post.type) {
      case PostType.text:
        return TextPost(
          post: post,
          isInDetailScreen: true, // Flag to prevent navigation loop
        );
      case PostType.image:
        return ImagePost(
          post: post,
          contextOverride: context, // Pass the context for image viewer
          isInDetailScreen: true, // Flag to prevent navigation loop
        );
      case PostType.link:
        return LinkPost(
          post: post,
          contextOverride: context, // Pass the context for image viewer
          isInDetailScreen: true, // Flag to prevent navigation loop
        );
    }
  }

  Widget _buildCommentsList() {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Comments',
                  style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8.0),
                Text(
                  '(${_commentsController.comments.length})',
                  style: TextStyle(fontSize: 16.0, color: Colors.grey[600]),
                ),
                const Spacer(),
                if (_replyingTo != null)
                  GestureDetector(
                    onTap: () => setState(() => _replyingTo = null),
                    child: Text(
                      'Cancel Reply',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
            if (_replyingTo != null) ...[
              const SizedBox(height: 8.0),
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Replying to ${_replyingTo!.userName}',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16.0),
                      onPressed: () => setState(() => _replyingTo = null),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16.0),
            if (_commentsController.isLoading.value &&
                _commentsController.comments.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_commentsController.error.value.isNotEmpty &&
                _commentsController.comments.isEmpty)
              Center(
                child: Column(
                  children: [
                    Text(
                      'Could not load comments.',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    TextButton(
                      onPressed:
                          () => _commentsController.loadComments(post.id),
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              )
            else if (_commentsController.comments.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: Text(
                    'No comments yet',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ),
            ..._commentsController.comments
                .map(
                  (comment) => CommentItem(
                    comment: comment,
                    onReply: (comment) {
                      setState(() {
                        _replyingTo = comment;
                      });
                      // Focus the comment input with a short delay
                      Future.delayed(const Duration(milliseconds: 100), () {
                        _commentFocusNode.requestFocus();
                      });
                    },
                    showReplies: true,
                    onLoadReplies: (comment) async {
                      await _commentsController.loadReplies(
                        comment,
                        refresh: comment.replies.isEmpty,
                      );
                      if (_commentsController.error.value.isNotEmpty &&
                          mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not load replies'),
                          ),
                        );
                      }
                    },
                    onLike: (comment) async {
                      final success = await _commentsController
                          .toggleCommentReaction(comment);
                      if (!success && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Failed to update reaction'),
                          ),
                        );
                      }
                    },
                    onDelete:
                        comment.userId == _currentUserId
                            ? (comment) async {
                              final deleted = await _commentsController
                                  .deleteComment(comment.id);
                              if (!deleted && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Could not delete comment'),
                                  ),
                                );
                              } else if (deleted) {
                                _adjustPostCommentCount(-1);
                              }
                            }
                            : null,
                  ),
                )
                .toList(),
            if (_commentsController.hasMore.value)
              Center(
                child: TextButton(
                  onPressed:
                      _commentsController.isLoadingMore.value
                          ? null
                          : () => _commentsController.loadComments(
                            post.id,
                            refresh: false,
                          ),
                  child:
                      _commentsController.isLoadingMore.value
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Text('Load more comments'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: const EdgeInsets.all(12.0),
      margin: const EdgeInsets.only(bottom: 20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5.0,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        children: [
          Builder(builder: (context) {
            final profile = Get.isRegistered<StudentProfileController>()
                ? Get.find<StudentProfileController>().studentProfile.value
                : null;
            final image = buildProfileImageProvider(profile?.profilePhotoUrl);
            return CircleAvatar(
              radius: 16,
              backgroundImage: image,
              child: image == null ? const Icon(Icons.person, size: 18) : null,
            );
          }),
          const SizedBox(width: 12.0),
          Expanded(
            child: TextField(
              controller: _commentTextController,
              focusNode: _commentFocusNode,
              decoration: const InputDecoration(
                hintText: 'Add a comment...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(24.0)),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 8.0),
          IconButton(
            icon:
                _isSubmittingComment
                    ? const SizedBox(
                      width: 20.0,
                      height: 20.0,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                    )
                    : Icon(Icons.send, color: Theme.of(context).primaryColor),
            onPressed: _isSubmittingComment ? null : _submitComment,
          ),
        ],
      ),
    );
  }

  void _showPostOptions() {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => Container(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.share),
                  title: const Text('Repost'),
                  onTap: () {
                    Navigator.pop(context);
                    _createRepost();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.format_quote),
                  title: const Text('Quote post'),
                  onTap: () {
                    Navigator.pop(context);
                    _quotePost();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.repeat),
                  title: const Text('View reposts'),
                  onTap: () {
                    Navigator.pop(context);
                    _showRelatedPosts('reposts');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.format_quote_outlined),
                  title: const Text('View quotes'),
                  onTap: () {
                    Navigator.pop(context);
                    _showRelatedPosts('quotes');
                  },
                ),
                if (_isAuthor) ...[
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('Edit post'),
                    onTap: () {
                      Navigator.pop(context);
                      _editPost();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_outline),
                    title: const Text('Delete post'),
                    onTap: () {
                      Navigator.pop(context);
                      _deletePost();
                    },
                  ),
                ],
              ],
            ),
          ),
    );
  }

  Future<void> _editPost() async {
    if (_isSavingPost) return;
    final editor = TextEditingController(text: post.content);
    final content = await showDialog<String>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Edit post'),
            content: TextField(
              controller: editor,
              autofocus: true,
              maxLength: 300,
              maxLines: 5,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed:
                    () => Navigator.pop(dialogContext, editor.text.trim()),
                child: const Text('Save'),
              ),
            ],
          ),
    );
    editor.dispose();
    if (content == null || content.isEmpty || content == post.content) return;
    final controller =
        Get.isRegistered<PostController>()
            ? Get.find<PostController>()
            : Get.put(PostController());
    setState(() => _isSavingPost = true);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Updating post...')));
    final success = await controller.editPost(post, content);
    if (!mounted) return;
    setState(() => _isSavingPost = false);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Post updated' : 'Could not update post'),
      ),
    );
  }

  Future<void> _deletePost() async {
    if (_isSavingPost) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Delete post?'),
            content: const Text('This post will be removed from the feed.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;
    final controller =
        Get.isRegistered<PostController>()
            ? Get.find<PostController>()
            : Get.put(PostController());
    setState(() => _isSavingPost = true);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Deleting post...')));
    final success = await controller.deletePost(post);
    if (!mounted) return;
    setState(() => _isSavingPost = false);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Post deleted' : 'Could not delete post'),
      ),
    );
    if (success && Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  Future<void> _createRepost({String? quote}) async {
    final controller =
        Get.isRegistered<PostController>()
            ? Get.find<PostController>()
            : Get.put(PostController());
    final success = await controller.createRepost(post.id, quote: quote);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (quote == null ? 'Post reposted' : 'Quote posted')
              : 'Could not create post',
        ),
      ),
    );
  }

  Future<void> _quotePost() async {
    final quoteController = TextEditingController();
    final quote = await showDialog<String>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Quote post'),
            content: TextField(
              controller: quoteController,
              autofocus: true,
              maxLength: 300,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Add your thoughts'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed:
                    () => Navigator.pop(
                      dialogContext,
                      quoteController.text.trim(),
                    ),
                child: const Text('Post quote'),
              ),
            ],
          ),
    );
    quoteController.dispose();
    if (quote != null && quote.isNotEmpty) await _createRepost(quote: quote);
  }

  Future<void> _showRelatedPosts(String relation) async {
    final controller =
        Get.isRegistered<PostController>()
            ? Get.find<PostController>()
            : Get.put(PostController());
    final firstPage = controller.getRelatedPosts(post.id, relation);
    final additionalItems = <PostModel>[];
    var page = 0;
    var hasMore = false;
    var initialApplied = false;
    var loadingMore = false;
    String? loadError;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder:
          (sheetContext) => StatefulBuilder(
            builder:
                (context, setSheetState) => FutureBuilder(
                  future: firstPage,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done &&
                        snapshot.data != null &&
                        !initialApplied) {
                      hasMore = snapshot.data!.hasMore;
                      initialApplied = true;
                    }
                    final items = [
                      ...?snapshot.data?.posts,
                      ...additionalItems,
                    ];
                    Widget child;
                    if (snapshot.hasError) {
                      child = Center(child: Text('Could not load $relation'));
                    } else if (snapshot.connectionState !=
                        ConnectionState.done) {
                      child = const Center(child: CircularProgressIndicator());
                    } else if (items.isEmpty) {
                      child = Center(child: Text('No $relation yet'));
                    } else {
                      child = ListView.separated(
                        itemCount: items.length + (hasMore ? 1 : 0),
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          if (index == items.length) {
                            return Center(
                              child: TextButton(
                                onPressed:
                                    loadingMore
                                        ? null
                                        : () async {
                                          setSheetState(() {
                                            loadingMore = true;
                                            loadError = null;
                                          });
                                          try {
                                            final result = await controller
                                                .getRelatedPosts(
                                                  post.id,
                                                  relation,
                                                  page: page + 1,
                                                );
                                            setSheetState(() {
                                              page++;
                                              additionalItems.addAll(
                                                result.posts,
                                              );
                                              hasMore = result.hasMore;
                                              loadingMore = false;
                                            });
                                          } catch (_) {
                                            setSheetState(() {
                                              loadError =
                                                  'Could not load more $relation';
                                              loadingMore = false;
                                            });
                                          }
                                        },
                                child:
                                    loadingMore
                                        ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                        : Text(loadError ?? 'Load more'),
                              ),
                            );
                          }
                          final item = items[index];
                          return ListTile(
                            title: Text(item.userName),
                            subtitle: Text(
                              item.content,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              Navigator.pop(sheetContext);
                              PostDetailScreen.show(context, item);
                            },
                          );
                        },
                      );
                    }
                    return SafeArea(
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.65,
                        child: child,
                      ),
                    );
                  },
                ),
          ),
    );
  }

  Future<void> _submitComment() async {
    final commentText = _commentTextController.text.trim();

    if (commentText.isEmpty) {
      return;
    }

    setState(() {
      _isSubmittingComment = true;
    });

    final created = await _commentsController.addComment(
      content: commentText,
      parentCommentId: _replyingTo?.id,
    );
    if (!mounted) return;
    setState(() {
      _isSubmittingComment = false;
      if (created != null) {
        _adjustPostCommentCount(1);
        _commentsController.comments.refresh();
        _replyingTo = null;
        _commentTextController.clear();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          created == null ? 'Failed to add comment' : 'Comment added',
        ),
      ),
    );
  }
}
