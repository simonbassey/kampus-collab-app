import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../widgets/custom_bottom_navbar.dart';

const _blue = Color(0xFF5796FF);
const _text = Color(0xFF202020);
const _muted = Color(0xFF626262);

class InboxChat {
  final String name;
  final String handle;
  final String preview;
  final String time;
  final int unread;

  const InboxChat({
    required this.name,
    required this.handle,
    required this.preview,
    required this.time,
    this.unread = 0,
  });
}

const _chats = <InboxChat>[
  InboxChat(
    name: 'Precious Eyo',
    handle: '@Precious_Eyo',
    preview: "Good day, what's the price?",
    time: '1:32 PM',
  ),
  InboxChat(
    name: 'Mary Okon',
    handle: '@MaryOkon',
    preview: "Good day, what's the price?",
    time: '1:32 PM',
    unread: 2,
  ),
  InboxChat(
    name: 'Precious Eyo',
    handle: '@Precious_Eyo',
    preview: "Good day, what's the price?",
    time: '1:32 PM',
  ),
  InboxChat(
    name: 'Precious Eyo',
    handle: '@Precious_Eyo',
    preview: "Good day, what's the price?",
    time: 'Yesterday',
  ),
  InboxChat(
    name: 'Precious Eyo',
    handle: '@Precious_Eyo',
    preview: "Good day, what's the price?",
    time: '1:32 PM',
  ),
  InboxChat(
    name: 'Precious Eyo',
    handle: '@Precious_Eyo',
    preview: "Good day, what's the price?",
    time: '12/23/2024',
  ),
];

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final _searchController = TextEditingController();
  bool _menuOpen = false;
  String _selectedView = 'Inbox';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<InboxChat> get _filteredChats {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _chats;
    return _chats
        .where(
          (chat) =>
              chat.name.toLowerCase().contains(query) ||
              chat.preview.toLowerCase().contains(query),
        )
        .toList();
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
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: _text,
                                fontFamily: 'Monda',
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      IconButton(
                        key: const Key('inbox-overflow'),
                        onPressed: () =>
                            setState(() => _menuOpen = !_menuOpen),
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
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 20),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E0E0),
                            width: 2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: _blue,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _filteredChats.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
                          itemCount: _filteredChats.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 6),
                          itemBuilder: (context, index) {
                            final chat = _filteredChats[index];
                            return _ChatRow(chat: chat);
                          },
                        ),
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
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) Get.offNamed('/feed');
          if (index == 3) Get.offNamed('/vault');
          if (index == 4) Get.toNamed('/chat_ai');
        },
      ),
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
              'No chats yet. Start chatting\nwith your friends',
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

class _InboxMenu extends StatelessWidget {
  final String selectedView;
  final ValueChanged<String> onSelected;

  const _InboxMenu({
    required this.selectedView,
    required this.onSelected,
  });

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
            _Avatar(name: chat.name, size: 72),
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

  const _Avatar({required this.name, this.size = 72});

  @override
  Widget build(BuildContext context) {
    final initials = name.isNotEmpty
        ? name.trim().split(RegExp(r'\s+')).take(2).map((part) => part[0]).join()
        : '?';
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFF2F2F2),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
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

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _showAttachments = false;
  bool _showMenu = false;
  final _sentMessages = <String>[];

  InboxChat get _chat {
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

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _sentMessages.add(text);
      _controller.clear();
      _showAttachments = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final chat = _chat;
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
                      _Avatar(name: chat.name, size: 72),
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
                                  style: TextStyle(
                                    color: _muted,
                                    fontSize: 16,
                                  ),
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
                  child: SingleChildScrollView(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(32, 24, 32, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_sentMessages.isEmpty) ...[
                          _MessageBubble(
                            text: 'Hello Isaiah',
                            isOutgoing: false,
                            time: '1:53 PM',
                          ),
                          const SizedBox(height: 18),
                          _MessageBubble(
                            text: 'Good afternoon Precious, how\nmay I help you',
                            isOutgoing: true,
                            time: '1:53 PM',
                            status: 'Delivered',
                          ),
                          const SizedBox(height: 18),
                          _MessageBubble(
                            text:
                                'I would like to see the pictures of\nyour available brass and the prices',
                            isOutgoing: false,
                            time: '1:53 PM',
                          ),
                          const SizedBox(height: 18),
                          _MessageBubble(
                            text: 'Good afternoon Precious, how\nmay I help you',
                            isOutgoing: true,
                            time: '1:53 PM',
                            status: 'Pending',
                          ),
                        ] else ...[
                          for (final message in _sentMessages)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: _MessageBubble(
                                text: message,
                                isOutgoing: true,
                                time: 'Now',
                                status: 'Pending',
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(32, 10, 32, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_showAttachments) ...[
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _AttachmentButton(
                              icon: Icons.description_outlined,
                              onTap: () => Get.snackbar(
                                'Attachment',
                                'Document attachment is UI-only.',
                              ),
                            ),
                            const SizedBox(width: 38),
                            _AttachmentButton(
                              icon: Icons.location_on_outlined,
                              onTap: () => Get.snackbar(
                                'Attachment',
                                'Location attachment is UI-only.',
                              ),
                            ),
                            const SizedBox(width: 38),
                            _AttachmentButton(
                              icon: Icons.photo_library_outlined,
                              onTap: () => Get.snackbar(
                                'Attachment',
                                'Image attachment is UI-only.',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                      ],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: () =>
                                setState(() => _showAttachments = false),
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
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          IconButton(
                            key: const Key('conversation-add'),
                            onPressed: () => setState(() {
                              _showAttachments = !_showAttachments;
                              _focusNode.unfocus();
                            }),
                            icon: const Icon(
                              Icons.add,
                              size: 34,
                              color: _text,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: _controller.text.trim().isEmpty
                                ? () => setState(() {
                                    _showAttachments = false;
                                    _focusNode.requestFocus();
                                  })
                                : _send,
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: 72,
                              height: 72,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _controller.text.trim().isEmpty
                                    ? _blue
                                    : _blue,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                _controller.text.trim().isEmpty
                                    ? Icons.mic
                                    : Icons.send,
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
        border: isOutgoing
            ? Border.all(color: _blue, width: 3)
            : Border.all(color: const Color(0xFFE6E6E6)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _text,
          fontSize: 22,
          height: 1.25,
        ),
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
                const SizedBox(width: 50),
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
