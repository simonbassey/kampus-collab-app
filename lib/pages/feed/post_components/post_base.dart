import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../models/post_model.dart';
import '../../../controllers/post_controller.dart';
import '../../../controllers/student_profile_controller.dart';
import '../../../widgets/rich_text_content.dart';
import '../../../widgets/url_link_preview.dart';
import '../../../widgets/safe_network_image.dart';
import 'post_detail_screen.dart';
import 'post_composition.dart';
import '../../../pages/profile/view_profile_page.dart';

class PostBase extends StatefulWidget {
  final PostModel post;
  final Widget? contentWidget;
  final bool isInDetailScreen;

  const PostBase({
    Key? key,
    required this.post,
    this.contentWidget,
    this.isInDetailScreen = false,
  }) : super(key: key);

  @override
  State<PostBase> createState() => _PostBaseState();
}

class _PostBaseState extends State<PostBase> {
  late PostModel post;
  late PostController _postController;
  String? _detectedUrl;
  bool _isSavingPost = false;

  bool get _isAuthor =>
      Get.isRegistered<StudentProfileController>() &&
      Get.find<StudentProfileController>().studentProfile.value?.userId ==
          post.userId;

  @override
  void initState() {
    super.initState();
    post = widget.post;
    // Get the post controller
    _postController = Get.find<PostController>();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Only navigate to detail screen if not already in detail screen
        if (!widget.isInDetailScreen) {
          PostDetailScreen.show(context, post);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            if (post.postType == ApiPostType.Repost) ...[
              const SizedBox(height: 12),
              _buildAttribution(),
              const SizedBox(height: 12),
              _buildOriginalOrUnavailable(),
              const SizedBox(height: 12),
            ] else ...[
              const SizedBox(height: 12.0),
              Padding(
                padding: const EdgeInsets.only(left: 55.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichTextContent(
                      content: post.content,
                      style: const TextStyle(
                        fontSize: 14.0,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                      onUrlDetected: (url) {
                        if (_detectedUrl != url) {
                          setState(() => _detectedUrl = url);
                        }
                      },
                    ),
                    if (_detectedUrl != null)
                      UrlLinkPreview(url: _detectedUrl!),
                    if (widget.contentWidget != null) ...[
                      const SizedBox(height: 12.0),
                      widget.contentWidget!,
                    ],
                    if (post.postType == ApiPostType.Quote) ...[
                      const SizedBox(height: 12),
                      _buildOriginalOrUnavailable(),
                    ],
                    const SizedBox(height: 16.0),
                  ],
                ),
              ),
            ],
            _buildInteractionBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmbeddedOriginal(PostModel original) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => ViewProfilePage.showProfile(context, original),
              child: Text(
                '${original.userName}  @${original.userHandle.replaceFirst(RegExp(r'^@'), '')}',
                style: TextStyle(color: Colors.grey[700], fontSize: 12),
              ),
            ),
            const SizedBox(height: 6),
            if (original.content.isNotEmpty)
              RichTextContent(
                content: original.content,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
            if (original.images.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final media in original.images)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: media.startsWith('http')
                        ? Image.network(
                            media,
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            media,
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAttribution() {
    final original = post.parentPost;
    if (original == null) return const SizedBox.shrink();
    final handle =
        original.userHandle.startsWith('@')
            ? original.userHandle
            : '@${original.userHandle}';
    return Padding(
      padding: const EdgeInsets.only(left: 55),
      child: InkWell(
        onTap: () => ViewProfilePage.showProfile(context, original),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Reposted from ',
                style: TextStyle(color: Colors.grey[600]),
              ),
              TextSpan(text: handle, style: TextStyle(color: Colors.grey[700])),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOriginalOrUnavailable() {
    final original = post.parentPost;
    if (post.originalPostUnavailable || original == null) {
      return const Padding(
        padding: EdgeInsets.only(left: 55, right: 12, bottom: 12),
        child: Text(
          'This post is unavailable',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return _buildEmbeddedOriginal(original);
  }

  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => _navigateToUserProfile(),
          child: SafeNetworkAvatar(
            imageUrl:
                post.userAvatar.isNotEmpty && post.userAvatar.startsWith('http')
                    ? post.userAvatar
                    : null,
            radius: 20.0,
            backgroundColor: const Color(0xFFEEF5FF),
            fallbackIcon: Icons.person,
            fallbackIconColor: const Color(0xFF5796FF),
            fallbackIconSize: 24,
          ),
        ),
        const SizedBox(width: 12.0),
        Expanded(
          child: GestureDetector(
            onTap: () => _navigateToUserProfile(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        post.userName,
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.normal,
                          fontSize: 16.0,
                          letterSpacing: 0.0,
                          color: Color(0xff333333),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Flexible(
                      child: Text(
                        post.userHandle,
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.normal,
                          fontSize: 12.0,
                          letterSpacing: 0.0,
                          color: Color(0xff333333),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      _formatPostTime(post.createdAt),
                      style: TextStyle(color: Colors.grey[500], fontSize: 12.0),
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(child: _buildInstitutionBadge()),
                  ],
                ),
              ],
            ),
          ),
        ),

        IconButton(
          icon: const Icon(Icons.more_horiz),
          color: const Color(0xff28303F),
          onPressed: _showPostOptions,
          splashRadius: 20.0,
        ),
      ],
    );
  }

  Widget _buildInteractionBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _wrapWithContainer(
          _buildInteractionButton(
            post.isLiked ? Icons.favorite : Icons.favorite_border,
            post.likes.toString(),
            iconColor: post.isLiked ? Colors.red : null,
            onTap: _handleLike,
          ),
        ),
        SizedBox(width: 20),
        _wrapWithContainer(
          _buildInteractionButton(
            Icons.comment_outlined,
            post.comments.toString(),
            onTap: _handleComment,
          ),
        ),
        SizedBox(width: 20),
        _wrapWithContainer(
          _buildInteractionButton(
            Icons.repeat,
            post.shares.toString(),
            onTap: _handleShare,
          ),
        ),
      ],
    );
  }

  Widget _wrapWithContainer(Widget child) {
    return Container(
      width: 85,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        color: const Color(0xffF0F0F0).withValues(alpha: 0.7),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: child,
      ),
    );
  }

  void _handleLike() async {
    try {
      final success = await _postController.togglePostLike(post);
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update reaction')),
        );
      } else if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Error handling like: $e');
    }
  }

  void _handleComment() {
    // Navigate to post details screen where comments can be made
    // Set focusCommentInput to true to trigger keyboard automatically
    if (!widget.isInDetailScreen) {
      PostDetailScreen.show(context, post, focusCommentInput: true);
    }
  }

  Future<void> _handleShare() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder:
          (sheetContext) => SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.repeat),
                  title: const Text('Repost'),
                  onTap: () => Navigator.pop(sheetContext, 'repost'),
                ),
                ListTile(
                  leading: const Icon(Icons.format_quote),
                  title: const Text('Quote'),
                  onTap: () => Navigator.pop(sheetContext, 'quote'),
                ),
              ],
            ),
          ),
    );
    if (!mounted || action == null) return;
    if (action == 'quote') {
      await PostComposition.show(context, (_) {}, quotePost: post);
      return;
    }
    final success = await _postController.createRepost(post.id);
    if (!mounted) return;
    if (success) setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Post reposted' : 'Could not repost post'),
      ),
    );
  }

  void _navigateToUserProfile() {
    // Navigate to the user profile screen
    ViewProfilePage.showProfile(context, post);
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
                  leading: const Icon(Icons.person_outline),
                  title: Text('View ${post.userName}\'s profile'),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToUserProfile();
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
    setState(() => _isSavingPost = true);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Updating post...')));
    final success = await _postController.editPost(post, content);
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
    setState(() => _isSavingPost = true);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Deleting post...')));
    final success = await _postController.deletePost(post);
    if (!mounted) return;
    setState(() => _isSavingPost = false);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Post deleted' : 'Could not delete post'),
      ),
    );
    if (success && widget.isInDetailScreen && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildInteractionButton(
    IconData icon,
    String count, {
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(icon, size: 20.0, color: iconColor),
            onPressed: onTap,
            splashRadius: 20.0,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 2.0),
          Text(
            count,
            style: TextStyle(
              color: iconColor ?? Colors.grey[600],
              fontSize: 14.0,
            ),
          ),
          const SizedBox(width: 2.0), // Add space at the end as well
        ],
      ),
    );
  }

  Widget _buildInstitutionBadge() {
    final acronym = post.institutionAcronym?.trim() ?? '';
    final institutionName = post.institutionName?.trim() ?? '';
    final label = acronym.isNotEmpty ? acronym : institutionName;
    final logoUrl = post.institutionLogoUrl?.trim() ?? '';
    if (label.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (logoUrl.isNotEmpty) ...[
          SafeNetworkImage(
            imageUrl: logoUrl,
            width: 15,
            height: 15,
            fit: BoxFit.contain,
            placeholder: const SizedBox(width: 15, height: 15),
            errorWidget: const SizedBox.shrink(),
          ),
          const SizedBox(width: 4),
        ],
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12.0,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  String _formatPostTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }
}
