import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'dart:async';
import '../../../controllers/post_controller.dart';
import '../../../models/post_model.dart';
import '../post_components/text_post.dart';
import '../post_components/image_post.dart';
import '../post_components/link_post.dart';

class FeedSearchScreen extends StatefulWidget {
  const FeedSearchScreen({Key? key}) : super(key: key);

  @override
  State<FeedSearchScreen> createState() => _FeedSearchScreenState();
}

class _FeedSearchScreenState extends State<FeedSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _isSearching = false;
  bool _isLoadingSearch = false;
  List<PostModel> _searchResults = [];
  String _searchError = '';
  Timer? _searchDebounce;
  int _searchRequest = 0;
  final PostController _postController =
      Get.isRegistered<PostController>()
          ? Get.find<PostController>()
          : Get.put(PostController());

  // Mock categories for demonstration
  final List<String> _categories = [
    'Campus News',
    'Events',
    'Study Groups',
    'Course Materials',
    'Professors',
    'Sports',
    'Clubs',
    'Roommates',
  ];

  @override
  void initState() {
    super.initState();

    // Check if there are arguments passed from navigation
    Future.delayed(Duration.zero, () {
      final args = Get.arguments;
      if (args != null && args is Map) {
        final searchQuery = args['searchQuery'] as String?;
        final type = args['type'] as String?;

        if (searchQuery != null && searchQuery.isNotEmpty) {
          // Populate search bar with the query
          final prefix =
              type == 'hashtag'
                  ? '#'
                  : type == 'mention'
                  ? '@'
                  : '';
          _searchController.text = '$prefix$searchQuery';

          // Perform search immediately
          _performSearch(_searchController.text);
        }
      }
    });

    // Focus on search field when screen opens
    Future.delayed(const Duration(milliseconds: 300), () {
      _searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _performSearch(String query) {
    _searchRequest++;
    _searchDebounce?.cancel();
    final term = query.trim();
    if (query.trim().isEmpty) {
      setState(() {
        _isSearching = false;
        _isLoadingSearch = false;
        _searchResults = [];
        _searchError = '';
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _isLoadingSearch = true;
      _searchResults = [];
      _searchError = '';
    });
    _searchDebounce = Timer(
      const Duration(milliseconds: 350),
      () => _runSearch(term),
    );
  }

  Future<void> _runSearch(String term) async {
    final request = ++_searchRequest;
    try {
      final posts = await _postController.searchPosts(term);
      if (!mounted || request != _searchRequest) return;
      setState(() {
        _searchResults = posts;
        _isLoadingSearch = false;
      });
    } catch (e) {
      if (!mounted || request != _searchRequest) return;
      setState(() {
        _searchError = e.toString();
        _isLoadingSearch = false;
      });
    }
  }

  Widget _postCard(PostModel post) {
    switch (post.type) {
      case PostType.text:
        return TextPost(post: post);
      case PostType.image:
        return ImagePost(post: post);
      case PostType.link:
        return LinkPost(post: post);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: TextField(
          controller: _searchController,
          focusNode: _searchFocus,
          decoration: InputDecoration(
            hintText: 'Search posts, people, topics...',
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 16),
            border: InputBorder.none,
            suffixIcon:
                _searchController.text.isNotEmpty
                    ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        _performSearch('');
                      },
                    )
                    : null,
          ),
          onChanged: _performSearch,
        ),
      ),
      body: Obx(() {
        _postController.deletedPostIds.length;
        return _isSearching ? _buildSearchResults() : _buildSuggestedContent();
      }),
    );
  }

  Widget _buildSearchResults() {
    if (_searchError.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Unable to search posts. Please try again.',
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => _performSearch(_searchController.text),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }
    final visibleResults =
        _searchResults
            .where((post) => !_postController.deletedPostIds.contains(post.id))
            .toList();
    if (visibleResults.isEmpty) {
      if (_isLoadingSearch) {
        return const Center(child: CircularProgressIndicator());
      }
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/icons/search 02.svg',
              height: 48,
              width: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No results found for "${_searchController.text}"',
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: visibleResults.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _postCard(visibleResults[index]),
        );
      },
    );
  }

  Widget _buildSuggestedContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Browse Categories',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildCategoriesGrid(),

          const SizedBox(height: 32),
          const Text(
            'Trending Topics',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildTrendingTopics(),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.5,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        return InkWell(
          onTap: () {
            _searchController.text = _categories[index];
            _performSearch(_categories[index]);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.primaries[index % Colors.primaries.length]
                  .withOpacity(0.2),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Center(
              child: Text(
                _categories[index],
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.primaries[index % Colors.primaries.length],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrendingTopics() {
    final trendingTopics = [
      'Campus Renovations',
      'Final Exam Schedule',
      'New Course Registration',
      'Student Government Elections',
      'Internship Opportunities',
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: trendingTopics.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: Icon(Icons.trending_up, color: Colors.blue[400]),
          title: Text(trendingTopics[index]),
          trailing: Text(
            '${(index + 1) * 12} posts',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
          onTap: () {
            _searchController.text = trendingTopics[index];
            _performSearch(trendingTopics[index]);
          },
        );
      },
    );
  }
}
