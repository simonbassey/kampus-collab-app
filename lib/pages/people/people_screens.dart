import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/people_controller.dart';
import '../../models/people_models.dart';
import '../profile/view_profile_page.dart';

class DiscoverPeopleScreen extends StatefulWidget {
  const DiscoverPeopleScreen({super.key});

  @override
  State<DiscoverPeopleScreen> createState() => _DiscoverPeopleScreenState();
}

class _DiscoverPeopleScreenState extends State<DiscoverPeopleScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  late final PeopleController _people;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _people = Get.find<PeopleController>();
    _people.load();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 300) _people.load(reset: false);
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (value.trim().isEmpty || value.trim().length >= 2) {
        _people.load(query: value);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Discover People'),
      actions: [
        IconButton(
          tooltip: 'Message privacy settings',
          onPressed: () => Get.toNamed('/messaging/privacy'),
          icon: const Icon(Icons.shield_outlined),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            key: const Key('people-search'),
            controller: _search,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: 'Search name or username',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _search.clear();
                        _onSearch('');
                      },
                      icon: const Icon(Icons.close),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            if (_people.isLoading.value && _people.people.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_people.error.value.isNotEmpty && _people.people.isEmpty) {
              return _RetryMessage(
                message: _people.error.value,
                onRetry: () => _people.load(query: _search.text),
              );
            }
            if (_search.text.trim().length == 1) {
              return const Center(child: Text('Enter at least two characters.'));
            }
            if (_people.people.isEmpty) {
              return Center(
                child: Text(
                  _search.text.trim().isEmpty
                      ? 'No suggestions right now.'
                      : 'No people found.',
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () => _people.load(query: _search.text),
              child: ListView.separated(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                itemCount: _people.people.length +
                    (_people.isLoadingMore.value ? 1 : 0) +
                    (_people.error.value.isNotEmpty ? 1 : 0),
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  if (index >= _people.people.length) {
                    if (_people.error.value.isNotEmpty) {
                      return TextButton(
                        onPressed: () => _people.load(reset: false),
                        child: const Text('Could not load more. Tap to retry.'),
                      );
                    }
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return _PersonTile(
                    person: _people.people[index],
                    controller: _people,
                  );
                },
              ),
            );
          }),
        ),
      ],
    ),
  );
}

class PeopleListScreen extends StatefulWidget {
  const PeopleListScreen({super.key});

  @override
  State<PeopleListScreen> createState() => _PeopleListScreenState();
}

class _PeopleListScreenState extends State<PeopleListScreen> {
  late final PeopleController _people;
  late final String _kind;
  String? _userId;
  String _title = '';
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _people = Get.find<PeopleController>();
    final args = Get.arguments as Map? ?? const {};
    _kind = args['kind'] == 'followers' ? 'followers' : 'following';
    _userId = args['userId'] as String?;
    _title = args['title'] as String? ??
        (_kind == 'followers' ? 'Followers' : 'Following');
    _people.loadList(kind: _kind, userId: _userId);
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) {
        _people.loadList(kind: _kind, userId: _userId, reset: false);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_title)),
    body: Obx(() {
      if (_people.isListLoading.value && _people.listPeople.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (_people.listError.value.isNotEmpty && _people.listPeople.isEmpty) {
        return _RetryMessage(
          message: _people.listError.value,
          onRetry: () => _people.loadList(kind: _kind, userId: _userId),
        );
      }
      if (_people.listPeople.isEmpty) {
        return Center(child: Text('No ${_kind == 'followers' ? 'followers' : 'people'} yet.'));
      }
      return ListView.separated(
        controller: _scroll,
        itemCount: _people.listPeople.length + (_people.isListLoading.value ? 1 : 0),
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) => index == _people.listPeople.length
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            : _PersonTile(
                person: _people.listPeople[index],
                controller: _people,
                showFollow: true,
              ),
      );
    }),
  );
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.person,
    required this.controller,
    this.showFollow = true,
  });

  final PublicPerson person;
  final PeopleController controller;
  final bool showFollow;

  @override
  Widget build(BuildContext context) => Obx(() {
    final status = controller.statuses[person.userId];
    final busy = controller.busyFollowIds.contains(person.userId);
    final institution = person.institutionName ?? person.institutionAcronym;
    return ListTile(
      key: Key('person-${person.userId}'),
      leading: CircleAvatar(
        backgroundImage: person.profilePhotoUrl?.isNotEmpty == true
            ? NetworkImage(person.profilePhotoUrl!)
            : null,
        child: person.profilePhotoUrl?.isNotEmpty == true
            ? null
            : Text(_initials(person.displayName)),
      ),
      title: Text(person.displayName.isEmpty ? person.userId : person.displayName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (person.username.isNotEmpty) Text('@${person.username.replaceFirst(RegExp(r'^@'), '')}'),
          if (institution?.isNotEmpty == true) Text(institution!),
          if (status != null)
            Text(
              status.isMutual
                  ? 'Mutual following'
                  : status.isFollowing
                  ? 'Following'
                  : status.isFollower
                  ? 'Follows you'
                  : 'Not following',
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ViewProfilePage(
            userId: person.userId,
            userName: person.displayName,
            userAvatar: person.profilePhotoUrl ?? '',
          ),
        ),
      ),
      trailing: showFollow
          ? TextButton(
              onPressed: busy
                  ? null
                  : () async {
                      final succeeded = await controller.setFollowing(
                        person.userId,
                        !(status?.isFollowing ?? false),
                      );
                      if (!context.mounted) return;
                      if (!succeeded) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(controller.error.value)),
                        );
                      }
                    },
              child: busy
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(status?.isFollowing == true ? 'Following' : 'Follow'),
            )
          : null,
    );
  });
}

class _RetryMessage extends StatelessWidget {
  const _RetryMessage({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}

String _initials(String value) {
  final parts = value.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).take(2);
  final result = parts.map((part) => part[0]).join();
  return result.isEmpty ? '?' : result.toUpperCase();
}
