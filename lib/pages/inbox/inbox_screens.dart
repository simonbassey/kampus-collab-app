import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

import '../../controllers/messaging_controller.dart';
import '../../models/messaging_models.dart';
import '../../services/followed_users_api_service.dart';
import '../../services/messaging_realtime_service.dart';
import '../../services/student_profile_service.dart';
import '../../widgets/custom_bottom_navbar.dart';

const _blue = Color(0xFF5796FF);
const _text = Color(0xFF202020);
const _muted = Color(0xFF626262);

Widget _inboxBottomNavigation() => CustomBottomNavBar(
  currentIndex: 1,
  onTap: (index) {
    if (index == 0) Get.offNamed('/feed');
    if (index == 3) Get.offNamed('/vault');
    if (index == 4) Get.toNamed('/chat_ai');
  },
);

class InboxChat {
  final int id;
  final String? installationId;
  final String? currentUserId;
  final int recipientCount;
  final String name;
  final String handle;
  final String preview;
  final String time;
  final int unread;
  final String? profilePhotoUrl;

  const InboxChat({
    this.id = 0,
    this.installationId,
    this.currentUserId,
    this.recipientCount = 1,
    required this.name,
    required this.handle,
    required this.preview,
    required this.time,
    this.unread = 0,
    this.profilePhotoUrl,
  });

  /// Projects a backend conversation into the current user's direct header.
  /// Participant order and the backend's display name are intentionally not
  /// used to choose the other person's identity.
  static InboxChat fromConversation(
    ConversationListItem item, {
    required String? currentUserId,
  }) {
    final others =
        item.participants
            .where((person) => person.id != currentUserId)
            .toList();
    final other = others.length == 1 ? others.single : null;
    final name =
        item.isGroupChat && item.name?.trim().isNotEmpty == true
            ? item.name!.trim()
            : other != null && other.displayName.isNotEmpty
            ? other.displayName
            : 'Conversation ${item.id}';
    final latest = item.latestMessage;
    return InboxChat(
      id: item.id,
      currentUserId: currentUserId,
      recipientCount: others.length,
      name: name,
      profilePhotoUrl: other?.profilePhotoUrl,
      handle: '',
      preview:
          latest == null
              ? ''
              : latest.isDeleted
              ? 'Message deleted'
              : (latest.content ?? ''),
      time:
          item.latestMessageAt == null
              ? ''
              : _formatInboxConversationTime(item.latestMessageAt!),
      unread: item.unreadCount,
    );
  }
}

String _formatInboxConversationTime(DateTime value) {
  final local = value.toLocal();
  final now = DateTime.now();
  if (local.year == now.year &&
      local.month == now.month &&
      local.day == now.day) {
    return DateFormat.jm().format(local);
  }
  return DateFormat.MMMd().format(local);
}

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final _searchController = TextEditingController();
  late final MessagingController _messaging;
  bool _menuOpen = false;
  String _selectedView = 'Inbox';

  @override
  void initState() {
    super.initState();
    _messaging =
        Get.isRegistered<MessagingController>()
            ? Get.find<MessagingController>()
            : Get.put(
              MessagingController(realtime: MessagingRealtimeService()),
            );
    _messaging.loadConversations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<InboxChat> get _filteredChats {
    final query = _searchController.text.trim().toLowerCase();
    return _messaging.conversations
        .map(_toInboxChat)
        .where(
          (chat) =>
              query.isEmpty ||
              chat.name.toLowerCase().contains(query) ||
              chat.preview.toLowerCase().contains(query),
        )
        .toList();
  }

  InboxChat _toInboxChat(ConversationListItem item) {
    return InboxChat.fromConversation(
      item,
      currentUserId: _messaging.currentUserId.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 20, 32, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Inbox',
                          key: const Key('inbox-title'),
                          style: Theme.of(
                            context,
                          ).textTheme.headlineMedium?.copyWith(
                            color: _text,
                            fontFamily: 'Monda',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('inbox-new-conversation'),
                        tooltip: 'New Conversation',
                        onPressed: () => Get.toNamed('/inbox/new-conversation'),
                        icon: const Icon(
                          Icons.edit_square,
                          size: 26,
                          color: Color(0xFF151515),
                        ),
                      ),
                      IconButton(
                        key: const Key('inbox-overflow'),
                        onPressed: () => setState(() => _menuOpen = !_menuOpen),
                        icon: const Icon(Icons.more_vert, size: 30),
                        color: const Color(0xFF151515),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: SizedBox(
                    height: 80,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search',
                        hintStyle: const TextStyle(
                          color: Color(0xFFA4A4A4),
                          fontSize: 28,
                          fontWeight: FontWeight.w400,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFF9A9A9A),
                          size: 32,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E0E0),
                            width: 2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: _blue, width: 2),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Obx(() {
                    if (_messaging.isLoadingConversations.value &&
                        _messaging.conversations.isEmpty)
                      return const Center(child: CircularProgressIndicator());
                    if (_messaging.conversationsError.value.isNotEmpty &&
                        _messaging.conversations.isEmpty)
                      return Center(
                        child: TextButton(
                          onPressed:
                              () => _messaging.loadConversations(refresh: true),
                          child: Text(_messaging.conversationsError.value),
                        ),
                      );
                    final chats = _filteredChats;
                    if (chats.isEmpty) return _buildEmptyState();
                    return NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.pixels >=
                                notification.metrics.maxScrollExtent - 80 &&
                            _messaging.hasMoreConversations.value)
                          _messaging.loadConversations();
                        return false;
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
                        itemCount:
                            chats.length +
                            (_messaging.isLoadingMoreConversations.value
                                ? 1
                                : 0),
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          if (index >= chats.length)
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          return _ChatRow(chat: chats[index]);
                        },
                      ),
                    );
                  }),
                ),
              ],
            ),
            if (_menuOpen)
              Positioned(
                top: 76,
                right: 28,
                child: _InboxMenu(
                  selectedView: _selectedView,
                  onSelected: (view) {
                    setState(() {
                      _selectedView = view;
                      _menuOpen = false;
                    });
                  },
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: _inboxBottomNavigation(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              child: SvgPicture.asset(
                'assets/icons/inbox.svg',
                width: 72,
                height: 72,
                colorFilter: const ColorFilter.mode(
                  Color(0xFF151515),
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No chats yet',
              style: TextStyle(
                color: _text,
                fontSize: 34,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Your conversations will appear here',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 26,
                height: 1.25,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NewConversationScreen extends StatefulWidget {
  const NewConversationScreen({super.key});

  @override
  State<NewConversationScreen> createState() => _NewConversationScreenState();
}

class _NewConversationScreenState extends State<NewConversationScreen> {
  final _searchController = TextEditingController();
  late final MessagingController _messaging;
  late final FollowedUsersApiService _followingService;
  late final StudentProfileService _studentProfiles;
  List<_FollowedUserOption> _users = const [];
  String _search = '';
  String? _error;
  String? _selectedUserId;
  int _usersWithoutProfileNames = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _messaging =
        Get.isRegistered<MessagingController>()
            ? Get.find<MessagingController>()
            : Get.put(
              MessagingController(realtime: MessagingRealtimeService()),
            );
    _followingService =
        Get.isRegistered<FollowedUsersApiService>()
            ? Get.find<FollowedUsersApiService>()
            : FollowedUsersApiService();
    _studentProfiles =
        Get.isRegistered<StudentProfileService>()
            ? Get.find<StudentProfileService>()
            : StudentProfileService();
    _loadFollowedUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFollowedUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final following = await _followingService.getCurrentUserFollowing();
      var usersWithoutNames = 0;
      final users = await Future.wait(
        following.map((person) async {
          try {
            final profile = await _studentProfiles.getUserProfileById(
              person.userId,
            );
            final fullName = profile.fullName?.trim() ?? '';
            final username = profile.username?.trim() ?? '';
            final displayName =
                fullName.isNotEmpty
                    ? fullName
                    : username.isNotEmpty
                    ? username
                    : person.userId;
            if (displayName == person.userId) usersWithoutNames++;
            return _FollowedUserOption(
              userId: person.userId,
              displayName: displayName,
              username: username,
              profilePhotoUrl:
                  profile.profilePhotoUrl ?? person.profilePhotoUrl,
              usesIdAsName: displayName == person.userId,
            );
          } on Exception {
            usersWithoutNames++;
            return _FollowedUserOption(
              userId: person.userId,
              displayName: person.userId,
              username: '',
              profilePhotoUrl: person.profilePhotoUrl,
              usesIdAsName: true,
            );
          }
        }),
      );
      if (!mounted) return;
      setState(() {
        _users = users;
        _usersWithoutProfileNames = usersWithoutNames;
        _isLoading = false;
      });
    } on Exception catch (exception) {
      if (!mounted) return;
      setState(() {
        _error = exception.toString();
        _isLoading = false;
      });
    }
  }

  List<_FollowedUserOption> get _filteredUsers {
    final query = _search.trim().toLowerCase();
    if (query.isEmpty) return _users;
    return _users
        .where(
          (user) =>
              user.displayName.toLowerCase().contains(query) ||
              user.username.toLowerCase().contains(query) ||
              user.userId.toLowerCase().contains(query),
        )
        .toList();
  }

  Future<void> _selectUser(_FollowedUserOption user) async {
    if (_selectedUserId != null) return;
    setState(() {
      _selectedUserId = user.userId;
      _error = null;
    });
    try {
      final conversation = await _messaging.openOrCreateDirectConversation(
        user.userId,
      );
      if (!mounted) return;
      final currentUserId = _messaging.currentUserId.value;
      final handle =
          user.username.isEmpty
              ? ''
              : '@${user.username.replaceFirst(RegExp(r'^@'), '')}';
      final chat = InboxChat(
        id: conversation.id,
        currentUserId: currentUserId,
        recipientCount:
            conversation.participants
                .where((participant) => participant.id != currentUserId)
                .length,
        name: user.displayName,
        profilePhotoUrl: user.profilePhotoUrl,
        handle: handle,
        preview: conversation.latestMessage?.content ?? '',
        time: '',
        unread: conversation.unreadCount,
      );
      await Get.toNamed('/inbox/conversation', arguments: chat);
    } on Exception catch (exception) {
      if (mounted) setState(() => _error = exception.toString());
    } finally {
      if (mounted) setState(() => _selectedUserId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = _filteredUsers;
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _inboxBottomNavigation(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back to Inbox',
                    onPressed: () => Get.back(),
                    icon: const Icon(
                      Icons.chevron_left,
                      color: _blue,
                      size: 34,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'New Conversation',
                      key: Key('new-conversation-title'),
                      style: TextStyle(
                        color: _text,
                        fontFamily: 'Monda',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                key: const Key('new-conversation-search'),
                controller: _searchController,
                onChanged: (value) => setState(() => _search = value),
                decoration: InputDecoration(
                  hintText: 'Search followed users',
                  prefixIcon: const Icon(Icons.search, color: _muted),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null && _users.isEmpty
                      ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: _muted),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: _loadFollowedUsers,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                      : _users.isEmpty
                      ? const Center(
                        child: Text("You aren't following anyone yet."),
                      )
                      : users.isEmpty
                      ? const Center(
                        child: Text('No followed users match your search.'),
                      )
                      : Column(
                        children: [
                          if (_usersWithoutProfileNames > 0)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                              child: Text(
                                'Some profile names could not be loaded; those users are shown by ID.',
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 6,
                              ),
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                              itemCount: users.length,
                              separatorBuilder:
                                  (_, __) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final user = users[index];
                                final isSelected =
                                    _selectedUserId == user.userId;
                                final photoUrl =
                                    user.profilePhotoUrl?.trim() ?? '';
                                return ListTile(
                                  key: Key('followed-user-${user.userId}'),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 4,
                                  ),
                                  leading: CircleAvatar(
                                    radius: 26,
                                    backgroundColor: const Color(0xFFF2F2F2),
                                    backgroundImage:
                                        photoUrl.isEmpty
                                            ? null
                                            : NetworkImage(photoUrl),
                                    child:
                                        photoUrl.isNotEmpty
                                            ? null
                                            : Text(
                                              _avatarInitials(user.displayName),
                                              style: const TextStyle(
                                                color: _text,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                  ),
                                  title: Text(
                                    user.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle:
                                      user.username.isNotEmpty &&
                                              user.username != user.displayName
                                          ? Text(
                                            '@${user.username.replaceFirst(RegExp(r'^@'), '')}',
                                          )
                                          : user.usesIdAsName
                                          ? const Text(
                                            'Profile name unavailable',
                                          )
                                          : null,
                                  trailing:
                                      isSelected
                                          ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                          : const Icon(
                                            Icons.chevron_right,
                                            color: _blue,
                                          ),
                                  onTap:
                                      _selectedUserId == null
                                          ? () => _selectUser(user)
                                          : null,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowedUserOption {
  const _FollowedUserOption({
    required this.userId,
    required this.displayName,
    required this.username,
    required this.profilePhotoUrl,
    required this.usesIdAsName,
  });

  final String userId;
  final String displayName;
  final String username;
  final String? profilePhotoUrl;
  final bool usesIdAsName;
}

String _avatarInitials(String name) =>
    name.trim().isEmpty
        ? '?'
        : name
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((part) => part[0])
            .join();

class _InboxMenu extends StatelessWidget {
  final String selectedView;
  final ValueChanged<String> onSelected;

  const _InboxMenu({required this.selectedView, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 10,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: 274,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _MenuItem(
              label: 'Inbox',
              selected: selectedView == 'Inbox',
              onTap: () => onSelected('Inbox'),
            ),
            _MenuItem(
              label: 'Projects',
              selected: selectedView == 'Projects',
              onTap: () => onSelected('Projects'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MenuItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 86,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: _text,
                    fontSize: 28,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              if (selected)
                const Icon(Icons.check, color: Color(0xFF38A169), size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  final InboxChat chat;

  const _ChatRow({required this.chat});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Get.toNamed('/inbox/conversation', arguments: chat),
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 92,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _Avatar(name: chat.name, imageUrl: chat.profilePhotoUrl, size: 72),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _text,
                      fontSize: 24,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    chat.preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 20,
                      height: 1.1,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 112,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    chat.time,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (chat.unread > 0) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: _blue,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${chat.unread}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final double size;
  final String? imageUrl;

  const _Avatar({required this.name, this.size = 72, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final initials =
        name.isNotEmpty
            ? name
                .trim()
                .split(RegExp(r'\s+'))
                .take(2)
                .map((part) => part[0])
                .join()
            : '?';
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFF2F2F2),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child:
          imageUrl?.trim().isNotEmpty == true
              ? ClipOval(
                child: Image.network(
                  imageUrl!,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) => Text(
                        initials,
                        style: TextStyle(
                          color: const Color(0xFF151515),
                          fontSize: size * 0.28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                ),
              )
              : Text(
                initials,
                style: TextStyle(
                  color: const Color(0xFF151515),
                  fontSize: size * 0.28,
                  fontWeight: FontWeight.w700,
                ),
              ),
    );
  }
}

typedef ConversationFilePicker = Future<XFile?> Function();

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    this.chat,
    this.imagePicker,
    this.documentPicker,
  });

  final InboxChat? chat;
  final ConversationFilePicker? imagePicker;
  final ConversationFilePicker? documentPicker;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _showAttachments = false;
  bool _showMenu = false;
  XFile? _pendingAttachment;
  int? _pendingAttachmentMessageId;
  String? _pendingClientMessageId;
  bool _isSendingComposer = false;
  bool _isUploadingAttachment = false;
  String? _attachmentError;
  late final MessagingController _messaging;

  @override
  void initState() {
    super.initState();
    _messaging =
        Get.isRegistered<MessagingController>()
            ? Get.find<MessagingController>()
            : Get.put(
              MessagingController(realtime: MessagingRealtimeService()),
            );
    final chat = _chat;
    if (chat.id > 0)
      _messaging.openChat(chat.id, installationId: chat.installationId);
  }

  InboxChat get _chat {
    if (widget.chat != null) return widget.chat!;
    final argument = Get.arguments;
    if (argument is InboxChat) return argument;
    return const InboxChat(
      name: 'Precious Eyo',
      handle: '@Precious_Eyo',
      preview: '',
      time: '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    final attachment = _pendingAttachment;
    if (_chat.id <= 0 ||
        _isSendingComposer ||
        (text.isEmpty && attachment == null)) {
      return;
    }

    if (attachment != null && _pendingAttachmentMessageId != null) {
      await _uploadPendingAttachment(attachment);
      return;
    }

    setState(() => _isSendingComposer = true);
    _pendingClientMessageId ??= _messaging.newClientMessageId();
    final message = await _messaging.sendMessage(
      text,
      clientMessageId: _pendingClientMessageId!,
      attachmentOnly: text.isEmpty && attachment != null,
    );
    if (!mounted) return;
    if (message == null) {
      setState(() => _isSendingComposer = false);
      return;
    }

    _pendingClientMessageId = null;
    if (attachment == null) {
      setState(() {
        _controller.clear();
        _showAttachments = false;
        _isSendingComposer = false;
      });
      return;
    }
    _pendingAttachmentMessageId = message.id;
    await _uploadPendingAttachment(attachment);
  }

  Future<void> _uploadPendingAttachment(XFile attachment) async {
    final messageId = _pendingAttachmentMessageId;
    if (messageId == null || _isUploadingAttachment) return;
    setState(() {
      _isSendingComposer = true;
      _isUploadingAttachment = true;
      _attachmentError = null;
    });
    final uploaded = await _messaging.upload(
      messageId,
      File(attachment.path),
      fileName: attachment.name,
      contentType: attachment.mimeType,
    );
    if (!mounted) return;
    setState(() {
      _isSendingComposer = false;
      _isUploadingAttachment = false;
      if (uploaded == null) {
        _attachmentError = _messaging.error.value;
      } else {
        _controller.clear();
        _pendingAttachment = null;
        _pendingAttachmentMessageId = null;
        _showAttachments = false;
        _attachmentError = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chat = _chat;
    final canSend =
        _controller.text.trim().isNotEmpty || _pendingAttachment != null;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                Container(
                  height: 112,
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFEFEFEF)),
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(
                          Icons.chevron_left,
                          color: _blue,
                          size: 34,
                        ),
                      ),
                      _Avatar(
                        name: chat.name,
                        imageUrl: chat.profilePhotoUrl,
                        size: 72,
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (chat.handle.isNotEmpty)
                              Text(
                                chat.handle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _text,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w500,
                                ),
                              )
                            else
                              Text(
                                chat.name,
                                style: const TextStyle(
                                  color: _text,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Text(
                                  'UNICROSS',
                                  style: TextStyle(color: _muted, fontSize: 16),
                                ),
                                if (chat.handle.isNotEmpty) ...[
                                  const SizedBox(width: 12),
                                  const Text(
                                    '•',
                                    style: TextStyle(
                                      color: _muted,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Active',
                                    style: TextStyle(
                                      color: Color(0xFF38C66C),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const Key('conversation-overflow'),
                        onPressed: () => setState(() => _showMenu = !_showMenu),
                        icon: const Icon(Icons.more_vert, size: 30),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Obx(() {
                    if (_messaging.isLoading.value)
                      return const Center(child: CircularProgressIndicator());
                    if (_messaging.error.value.isNotEmpty &&
                        _messaging.messages.isEmpty) {
                      return Center(
                        child: TextButton(
                          onPressed: () {
                            if (_chat.id > 0)
                              _messaging.openChat(
                                _chat.id,
                                installationId: _chat.installationId,
                              );
                          },
                          child: Text(_messaging.error.value),
                        ),
                      );
                    }
                    if (_chat.id <= 0)
                      return const Center(
                        child: Text('Open a conversation from your inbox.'),
                      );
                    if (_messaging.messages.isEmpty)
                      return const Center(child: Text('No messages yet'));
                    return NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.pixels >=
                                notification.metrics.maxScrollExtent - 40 &&
                            _messaging.hasOlder.value)
                          _messaging.loadOlder();
                        return false;
                      },
                      child: ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(32, 24, 32, 18),
                        itemCount:
                            _messaging.messages.length +
                            (_messaging.isLoadingMore.value ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (_messaging.isLoadingMore.value &&
                              index == _messaging.messages.length)
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          final message =
                              _messaging.messages[_messaging.messages.length -
                                  1 -
                                  index];
                          final outgoing =
                              _chat.currentUserId != null &&
                              message.senderId == _chat.currentUserId;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: _MessageBubble(
                              text:
                                  message.isDeleted
                                      ? 'Message deleted'
                                      : (message.content ?? ''),
                              isOutgoing: outgoing,
                              time: DateFormat.jm().format(
                                message.sentAt.toLocal(),
                              ),
                              status:
                                  outgoing
                                      ? (message.id ==
                                              _pendingAttachmentMessageId
                                          ? (_attachmentError != null
                                              ? 'Attachment failed'
                                              : 'Uploading attachment')
                                          : _messaging.messageStatus(
                                            message.id,
                                            recipientCount: chat.recipientCount,
                                          ))
                                      : null,
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(32, 10, 32, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_pendingAttachment != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              _attachmentPreview(_pendingAttachment!),
                              IconButton(
                                key: const Key(
                                  'conversation-remove-attachment',
                                ),
                                onPressed:
                                    () => setState(
                                      () => _pendingAttachment = null,
                                    ),
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_attachmentError?.isNotEmpty == true)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Attachment failed: $_attachmentError. Tap send to retry.',
                            key: const Key('conversation-attachment-error'),
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      if (_showAttachments) ...[
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _AttachmentButton(
                              icon: Icons.description_outlined,
                              onTap: _pickDocument,
                            ),
                            const SizedBox(width: 38),
                            _AttachmentButton(
                              icon: Icons.location_on_outlined,
                              onTap:
                                  () => Get.snackbar(
                                    'Attachment',
                                    'Location attachments are not supported by the messaging API.',
                                  ),
                            ),
                            const SizedBox(width: 38),
                            _AttachmentButton(
                              icon: Icons.photo_library_outlined,
                              onTap: _pickImage,
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                      ],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed:
                                () => setState(() => _showAttachments = false),
                            icon: const Icon(
                              Icons.sentiment_satisfied_alt_outlined,
                              size: 32,
                              color: _text,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              key: const Key('conversation-message'),
                              controller: _controller,
                              focusNode: _focusNode,
                              minLines: 1,
                              maxLines: 3,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                hintText: 'Message',
                                hintStyle: TextStyle(
                                  color: _muted,
                                  fontSize: 22,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            key: const Key('conversation-add'),
                            onPressed:
                                () => setState(() {
                                  _showAttachments = !_showAttachments;
                                  _focusNode.unfocus();
                                }),
                            icon: const Icon(Icons.add, size: 34, color: _text),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            key: const Key('conversation-send'),
                            onTap:
                                canSend && !_isSendingComposer ? _send : null,
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: 72,
                              height: 72,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color:
                                    _controller.text.trim().isEmpty
                                        ? _blue
                                        : _blue,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child:
                                  _isSendingComposer
                                      ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                      : Icon(
                                        canSend ? Icons.send : Icons.mic,
                                        color: Colors.white,
                                        size: 34,
                                      ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_showMenu)
              Positioned(
                top: 96,
                right: 28,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 220,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text('Conversation info'),
                          onTap: () => setState(() => _showMenu = false),
                        ),
                        ListTile(
                          title: const Text('Mute notifications'),
                          onTap: () => setState(() => _showMenu = false),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final image =
        await (widget.imagePicker ??
            () => ImagePicker().pickImage(source: ImageSource.gallery))();
    if (image == null) return;
    if (mounted) {
      setState(() {
        _pendingAttachment = image;
        _showAttachments = false;
      });
    }
  }

  Future<void> _pickDocument() async {
    final file = await (widget.documentPicker ?? _pickDocumentFile)();
    if (file == null) return;
    if (mounted) {
      setState(() {
        _pendingAttachment = file;
        _showAttachments = false;
      });
    }
  }

  Future<XFile?> _pickDocumentFile() async {
    final file = await FilePicker.pickFile();
    return file?.path == null ? null : XFile(file!.path!, name: file.name);
  }

  Widget _attachmentPreview(XFile file) {
    final extension = file.name.split('.').last.toLowerCase();
    if (const {'jpg', 'jpeg', 'png', 'webp', 'gif'}.contains(extension)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(file.path),
          key: const Key('conversation-attachment-preview'),
          width: 120,
          height: 100,
          fit: BoxFit.cover,
        ),
      );
    }
    return Container(
      key: const Key('conversation-attachment-preview'),
      width: 200,
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E7F0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.description_outlined, color: _blue, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              file.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isOutgoing;
  final String time;
  final String? status;

  const _MessageBubble({
    required this.text,
    required this.isOutgoing,
    required this.time,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.78,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: isOutgoing ? Colors.white : const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(18),
        border:
            isOutgoing
                ? Border.all(color: _blue, width: 3)
                : Border.all(color: const Color(0xFFE6E6E6)),
      ),
      child: Text(
        text,
        style: const TextStyle(color: _text, fontSize: 22, height: 1.25),
      ),
    );

    return Align(
      alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
            isOutgoing ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          bubble,
          const SizedBox(height: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (status != null) ...[
                Text(
                  status!,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
              ],
              Text(
                time,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttachmentButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _AttachmentButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 80,
        height: 80,
        decoration: const BoxDecoration(
          color: Color(0xFFE5EEFF),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: _blue, size: 38),
      ),
    );
  }
}
