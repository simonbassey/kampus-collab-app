import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:get/get.dart';
import '../../../models/post_model.dart';
import '../../../controllers/post_controller.dart';
import '../../../controllers/student_profile_controller.dart';
import '../../../services/image_upload_service.dart';

class PostComposition extends StatefulWidget {
  final Function(PostModel) onPostCreated;

  const PostComposition({Key? key, required this.onPostCreated})
    : super(key: key);

  static Future<void> show(
    BuildContext context,
    Function(PostModel) onPostCreated,
  ) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PostComposition(onPostCreated: onPostCreated),
    );
  }

  @override
  State<PostComposition> createState() => _PostCompositionState();
}

class _PostCompositionState extends State<PostComposition> {
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  List<File> _selectedImages = [];
  bool _isCreatingPost = false;
  bool _showLinkField = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _contentController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildContentField(),
            if (_showLinkField) _buildLinkField(),
            if (_selectedImages.isNotEmpty) _buildImagePreviews(),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const CircleAvatar(
          radius: 20.0,
          backgroundImage: NetworkImage(
            'https://randomuser.me/api/portraits/men/1.jpg',
          ),
        ),
        const SizedBox(width: 12.0),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create Post',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
            ),
            Text(
              'Share your thoughts',
              style: TextStyle(color: Colors.grey, fontSize: 12.0),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildContentField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: TextField(
        controller: _contentController,
        maxLines: 5,
        decoration: const InputDecoration(
          hintText: "What's on your mind?",
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.all(12.0),
        ),
      ),
    );
  }

  Widget _buildLinkField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextField(
        controller: _linkController,
        decoration: const InputDecoration(
          hintText: "Enter a link",
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.all(12.0),
          prefixIcon: Icon(Icons.link),
        ),
      ),
    );
  }

  Widget _buildImagePreviews() {
    return Container(
      height: 100,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _selectedImages.length,
        itemBuilder: (context, index) {
          return Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                margin: const EdgeInsets.only(right: 8.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  image: DecorationImage(
                    image: FileImage(_selectedImages[index]),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 5,
                right: 13,
                child: GestureDetector(
                  onTap: () => _removeImage(index),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 18),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            _buildActionButton(
              icon: Icons.image,
              label: 'Photo',
              onTap: _pickImage,
            ),
            _buildActionButton(
              icon: Icons.link,
              label: 'Link',
              onTap: () {
                setState(() {
                  _showLinkField = !_showLinkField;
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 16.0),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isCreatingPost ? null : _createPost,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              backgroundColor: Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            child:
                _isCreatingPost
                    ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                    : const Text(
                      'Post',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.grey[700]),
              const SizedBox(width: 8.0),
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final List<XFile>? images = await _picker.pickMultiImage();

    if (images != null && images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(
          images.map((image) => File(image.path)).toList(),
        );
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _createPost() async {
    final text = _contentController.text.trim();
    final link = _linkController.text.trim();
    if (text.isEmpty && _selectedImages.isEmpty && link.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add some content to your post')),
      );
      return;
    }
    if (_selectedImages.length > 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A post can contain up to 4 images')),
      );
      return;
    }
    final content =
        link.isEmpty ? text : (text.isEmpty ? link : '$text\n$link');
    if (content.length > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post content cannot exceed 300 characters'),
        ),
      );
      return;
    }

    setState(() {
      _isCreatingPost = true;
    });
    try {
      final mediaUrls = await Future.wait(
        _selectedImages.map(
          (file) => ImageUploadService().upload(file, purpose: 'post'),
        ),
      );
      final contentType =
          link.isNotEmpty ? 'Link' : (mediaUrls.isEmpty ? 'Text' : 'Image');
      final controller =
          Get.isRegistered<PostController>()
              ? Get.find<PostController>()
              : Get.put(PostController());
      final created = await controller.createPost(
        content: content,
        contentType: contentType,
        mediaUrls: mediaUrls,
      );
      if (created == null) {
        throw Exception(controller.error.value);
      }

      final profile =
          Get.isRegistered<StudentProfileController>()
              ? Get.find<StudentProfileController>().studentProfile.value
              : null;
      final post = PostModel(
        id: created.id,
        userId:
            created.userId.isEmpty ? (profile?.userId ?? '') : created.userId,
        userName:
            created.userName.isEmpty
                ? (profile?.fullName ?? '')
                : created.userName,
        userAvatar:
            created.userAvatar.isEmpty
                ? (profile?.profilePhotoUrl ?? '')
                : created.userAvatar,
        userHandle:
            created.userHandle.isEmpty
                ? (profile?.username ?? '')
                : created.userHandle,
        userRole: created.userRole,
        institutionName: created.institutionName,
        institutionAcronym: created.institutionAcronym,
        institutionLogoUrl: created.institutionLogoUrl,
        content: content,
        audience: created.audience,
        images: mediaUrls,
        createdAt: created.createdAt,
        type: created.type,
        link: link.isEmpty ? null : link,
      );
      controller.insertCreatedPost(post);
      widget.onPostCreated(post);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Post created')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not create post: $e')));
      }
    } finally {
      if (mounted) setState(() => _isCreatingPost = false);
    }
  }
}
