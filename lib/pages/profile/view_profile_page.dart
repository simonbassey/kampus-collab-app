import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/student_profile_controller.dart';
import '../../controllers/messaging_controller.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../widgets/profile_photo_viewer.dart';
import '../../models/post_model.dart';
import '../../utils/profile_image_provider.dart';

class ViewProfilePage extends StatefulWidget {
  final String userId;
  final String userName;
  final String userAvatar;
  final bool isCurrentUser;

  const ViewProfilePage({
    super.key,
    required this.userId,
    required this.userName,
    this.userAvatar = '',
    this.isCurrentUser = false,
  });

  static void showProfile(BuildContext context, PostModel post) {
    // Navigate to profile view using the post data
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => ViewProfilePage(
              userId: post.userId,
              userName: post.userName,
              userAvatar: post.userAvatar,
              isCurrentUser:
                  false, // Assume it's not the current user when coming from a post
            ),
      ),
    );
  }

  @override
  State<ViewProfilePage> createState() => _ViewProfilePageState();
}

class _ViewProfilePageState extends State<ViewProfilePage>
    with SingleTickerProviderStateMixin {
  // Get the controllers if needed
  StudentProfileController? _profileController;
  late TabController _tabController;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  // User data
  String userName = '';
  String userHandle = '';
  String userEmail = '';
  String userAvatar = '';
  String userBio = '';
  int followerCount = 0;
  int followingCount = 0;
  bool _isFollowing = false;
  bool _isBlocked = false;
  bool _isFollowLoading = false;
  String _academicLabel = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    if (Get.isRegistered<MessagingController>()) {
      _isBlocked = Get.find<MessagingController>().blockedUserIds.contains(widget.userId);
    }

    // If it's the current user, get data from the profile controller
    if (widget.isCurrentUser) {
      _profileController = Get.find<StudentProfileController>();
      _fetchCurrentUserProfile();
    } else {
      // For other users, use the data provided in the widget or fetch from API
      _fetchUserProfile();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _fetchCurrentUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _profileController!.fetchCurrentUserProfile();

      setState(() {
        _isLoading = false;
        userName = _profileController!.studentProfile.value?.fullName ?? 'User';
        userEmail = _profileController!.studentProfile.value?.email ?? '';
        userBio =
            _profileController!.studentProfile.value?.shortBio ??
            'No bio available';
        // Get follower and following counts from the profile if available
        followerCount =
            _profileController!.studentProfile.value?.followerCount ?? 0;
        followingCount =
            _profileController!.studentProfile.value?.followingCount ?? 0;
        // userAvatar is from profile controller
      });
    } catch (error) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = error.toString();
      });
    }
  }

  Future<void> _fetchUserProfile() async {
    setState(() { _isLoading = true; _hasError = false; });
    try {
      final controller = Get.find<StudentProfileController>();
      final profile = await controller.getUserProfile(widget.userId);
      if (!mounted) return;
      setState(() {
        userName = profile.fullName ?? widget.userName;
        userHandle = profile.username ?? '';
        userEmail = profile.email;
        userAvatar = profile.profilePhotoUrl ?? widget.userAvatar;
        userBio = profile.shortBio ?? '';
        followerCount = profile.followerCount;
        followingCount = profile.followingCount;
        _isFollowing = profile.isFollowing;
        final academic = profile.academicDetails;
        _academicLabel = academic == null ? '' : [academic.institutionName, academic.departmentOrProgramName].where((value) => value.trim().isNotEmpty).join(' · ');
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() { _isLoading = false; _hasError = true; _errorMessage = error.toString(); });
    }
  }

  Future<void> _toggleFollow() async {
    if (_isFollowLoading || widget.isCurrentUser) return;
    setState(() => _isFollowLoading = true);
    final wasFollowing = _isFollowing;
    final controller = Get.find<StudentProfileController>();
    final succeeded = wasFollowing
        ? await controller.unfollowUser(widget.userId)
        : await controller.followUser(widget.userId);
    if (!mounted) return;
    if (succeeded) await _fetchUserProfile();
    if (mounted) setState(() => _isFollowLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          succeeded
              ? (wasFollowing ? 'Unfollowed $userName' : 'Following $userName')
              : 'Could not update follow status. Please try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (!widget.isCurrentUser)
            PopupMenuButton<String>(
              tooltip: _isBlocked ? 'Blocked user actions' : 'Messaging actions',
              onSelected: _setBlocked,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'block', child: Text('Block user')),
                PopupMenuItem(value: 'unblock', child: Text('Unblock user')),
              ],
            ),
        ],
        leading: Row(
          children: [
            const SizedBox(width: 16),
            Container(
              height: 32,
              width: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF5FF),
                borderRadius: BorderRadius.circular(1000),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 16,
                  color: Color(0xff5796FF),
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
      body:
          _isLoading
              ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF5796FF)),
                    SizedBox(height: 16),
                    Text('Loading profile...'),
                  ],
                ),
              )
              : _hasError
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error: $_errorMessage',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed:
                          widget.isCurrentUser
                              ? _fetchCurrentUserProfile
                              : _fetchUserProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5796FF),
                      ),
                      child: const Text(
                        'Retry',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              )
              : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildProfileHeader(),
                      const SizedBox(height: 24),
                      _buildFollowSection(),
                      const SizedBox(height: 50),
                      _buildTabBar(),
                      _buildTabContent(),
                    ],
                  ),
                ),
              ),
    );
  }

  Future<void> _setBlocked(String action) async {
    try {
      final messaging = Get.find<MessagingController>();
      if (action == 'block') {
        await messaging.blockUser(widget.userId);
      } else {
        await messaging.unblockUser(widget.userId);
      }
      if (!mounted) return;
      setState(() => _isBlocked = action == 'block');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(action == 'block' ? 'User blocked.' : 'User unblocked.')),
      );
    } on Exception catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(exception.toString())),
      );
    }
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        // Profile avatar
        GestureDetector(
          onTap: () {
            _showExpandedProfilePhoto();
          },
          child: Hero(
            tag: 'profile-photo-hero-${widget.userId}',
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF5796FF), width: 3),
                image:
                    widget.isCurrentUser &&
                            _profileController
                                    ?.studentProfile
                                    .value
                                    ?.profilePhotoUrl !=
                                null
                        ? DecorationImage(
                          image: buildProfileImageProvider(_profileController!.studentProfile.value!.profilePhotoUrl)!,
                          fit: BoxFit.cover,
                        )
                        : widget.userAvatar.isNotEmpty
                        ? DecorationImage(
                          image: NetworkImage(widget.userAvatar),
                          fit: BoxFit.cover,
                        )
                        : const DecorationImage(
                          image: AssetImage('assets/images/Group 13.png'),
                          fit: BoxFit.cover,
                        ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              userName,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.normal,
                letterSpacing: -0.41,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(width: 4),
            Text(
              '@$userHandle',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.normal,
                letterSpacing: -0.41,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          userBio,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontStyle: FontStyle.normal,
            fontSize: 14,
            letterSpacing: -0.41,
            color: Color(0xFF4A4A4A),
          ),
          textAlign: TextAlign.center,
        ),
        if (!widget.isCurrentUser && _academicLabel.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(_academicLabel, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF666666))),
        ],
        if (!widget.isCurrentUser) ...[
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _isFollowLoading ? null : _toggleFollow,
            child: _isFollowLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isFollowing ? 'Unfollow' : 'Follow'),
          ),
        ],
      ],
    );
  }


  // Method to show expanded profile photo
  void _showExpandedProfilePhoto() {
    if (widget.isCurrentUser &&
        _profileController?.studentProfile.value?.profilePhotoUrl != null) {
      showDialog(
        context: context,
        builder:
            (context) =>
                ProfilePhotoViewer(photoData: buildProfileImageProvider(_profileController!.studentProfile.value!.profilePhotoUrl), isAssetImage: false),
      );
    } else if (widget.userAvatar.isNotEmpty) {
      // For network images, we just show a larger version in a dialog
      showDialog(
        context: context,
        builder:
            (context) => Dialog(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.width * 0.8,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(widget.userAvatar),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
      );
    } else {
      // Show the default avatar
      showDialog(
        context: context,
        builder:
            (context) => ProfilePhotoViewer(
              photoData: 'assets/images/Group 13.png',
              isAssetImage: true,
            ),
      );
    }
  }

  Widget _buildFollowSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
          _buildFollowColumn('Following', followingCount.toString(), 'following'),
        Container(
          height: 24,
          width: 1,
          color: Colors.grey[300],
          margin: const EdgeInsets.symmetric(horizontal: 32),
        ),
          _buildFollowColumn('Followers', followerCount.toString(), 'followers'),
      ],
    );
  }

  Widget _buildFollowColumn(String label, String count, String kind) {
    return InkWell(
      key: Key('profile-$kind-list'),
      onTap: () => Get.toNamed(
        '/people/list',
        arguments: {'kind': kind, 'userId': widget.userId, 'title': label},
      ),
      child: Column(
      children: [
        Text(
          count,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
      ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[300]!, width: 1)),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: const Color(0xFF5796FF),
        unselectedLabelColor: Colors.grey,
        indicatorColor: const Color(0xFF5796FF),
        indicatorWeight: 3,
        labelStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          fontFamily: 'Inter',
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          fontFamily: 'Inter',
        ),
        tabs: const [
          Tab(text: 'Blog Posts'),
          Tab(text: 'Saved'),
          Tab(text: 'Projects'),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 60, // Space for tab content
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildBlogPostsTab(),
              _buildSavedTab(),
              _buildProjectsTab(),
            ],
          ),
        ),
        const SizedBox(height: 30),
        _buildEducationSection(),
        const SizedBox(height: 30),
        _buildSkillsSection(),
      ],
    );
  }

  Widget _buildBlogPostsTab() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(
          '0 post',
          style: TextStyle(fontSize: 15, color: Colors.grey[600]),
        ),
      ),
    );
  }

  Widget _buildSavedTab() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(
          'No saved items',
          style: TextStyle(fontSize: 15, color: Colors.grey[600]),
        ),
      ),
    );
  }

  Widget _buildProjectsTab() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(
          'No projects',
          style: TextStyle(fontSize: 15, color: Colors.grey[600]),
        ),
      ),
    );
  }

  Widget _buildEducationSection() {
    // For the view profile, we'll just show placeholder since we don't have the data
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Education',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w500,
            fontStyle: FontStyle.normal,
            letterSpacing: -0.41,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 12),
        _buildEducationItem(
          institution: 'University Information Not Available',
          field: 'Program/Department Not Available',
          institutionSvg: 'assets/icons/flaculty.svg',
          fieldSvg: 'assets/icons/department.svg',
          fieldIconFallback: Icons.school_outlined,
          institutionIconFallback: Icons.school_outlined,
        ),
      ],
    );
  }

  Widget _buildEducationItem({
    required String institution,
    required String field,
    String? institutionSvg,
    String? fieldSvg,
    IconData institutionIconFallback = Icons.school,
    IconData fieldIconFallback = Icons.subject,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Institution with icon
          Row(
            children: [
              institutionSvg != null
                  ? SvgPicture.asset(institutionSvg, width: 18, height: 18)
                  : Icon(
                    institutionIconFallback,
                    color: Colors.grey[600],
                    size: 18,
                  ),
              const SizedBox(width: 12),
              Text(
                institution,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                  fontSize: 14,
                  height: 22 / 14,
                  letterSpacing: -0.41,
                  color: Color(0xFF606060),
                ),
              ),
            ],
          ),

          // Program with icon
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                fieldSvg != null
                    ? SvgPicture.asset(fieldSvg, width: 16, height: 16)
                    : Icon(
                      fieldIconFallback,
                      color: Colors.grey[600],
                      size: 18,
                    ),
                const SizedBox(width: 12),
                Text(
                  field,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.normal,
                    fontSize: 14,
                    height: 22 / 14,
                    letterSpacing: -0.41,
                    color: Color(0xFF606060),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsSection() {
    // For the view profile, we'll just show placeholder skills
    List<String> skills = ['Not Available']; // Placeholder skills

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Skill as a service',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w500,
            fontStyle: FontStyle.normal,
            letterSpacing: -0.41,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 12),
        ...skills.map(
          (skill) => _buildSkillItem(
            skill: skill,
            skillSvg: 'assets/icons/service.svg',
          ),
        ),
      ],
    );
  }

  Widget _buildSkillItem({
    required String skill,
    String? skillSvg,
    IconData iconFallback = Icons.check_circle_outline,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          skillSvg != null
              ? SvgPicture.asset(skillSvg, width: 18, height: 18)
              : Icon(iconFallback, color: Colors.grey[600], size: 18),
          const SizedBox(width: 12),
          Text(
            skill,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              fontStyle: FontStyle.normal,
              fontSize: 14,
              height: 22 / 14,
              letterSpacing: -0.41,
              color: Color(0xFF606060),
            ),
          ),
        ],
      ),
    );
  }
}

