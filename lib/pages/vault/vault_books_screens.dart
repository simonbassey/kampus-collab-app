import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'vault_screens.dart';

class VaultBooksLandingScreen extends StatelessWidget {
  const VaultBooksLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.screenLight,
      bottomNavigationBar: vaultBottomNavigation(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(
              children: [
                _SearchIconButton(
                  onPressed: () => Get.toNamed('/vault/books/search'),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => Get.toNamed('/vault/books/library'),
                  iconAlignment: IconAlignment.end,
                  label: const Text('Library'),
                  icon: const Icon(Icons.north_east_rounded, size: 19),
                  style: TextButton.styleFrom(
                    foregroundColor: VaultColors.blue500,
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Currently reading',
              style: TextStyle(
                color: VaultColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            const _UnavailablePanel(
              message:
                  'Reading activity is unavailable because Vault has no book catalogue or library API.',
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                const Text(
                  'Popular',
                  style: TextStyle(
                    color: VaultColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Get.toNamed('/vault/books/popular'),
                  child: const Text('See more'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const _UnavailablePanel(
              message:
                  'Popular books cannot be loaded without a confirmed book catalogue.',
            ),
            const SizedBox(height: 10),
            const Text(
              'Adding books to a library is unavailable until the catalogue and library APIs are supported.',
              style: TextStyle(
                color: VaultColors.neutral700,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VaultBookSearchScreen extends StatefulWidget {
  const VaultBookSearchScreen({super.key});

  @override
  State<VaultBookSearchScreen> createState() => _VaultBookSearchScreenState();
}

class _VaultBookSearchScreenState extends State<VaultBookSearchScreen> {
  static const _filters = ['Author', 'Genre', 'Title'];

  String? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('vault-book-search-query'),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Explore books by title, author, genre',
                      hintStyle: const TextStyle(
                        color: VaultColors.neutral700,
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: VaultColors.neutral700,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(color: VaultColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(
                          color: VaultColors.blue500,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  key: const Key('vault-book-search-filter'),
                  tooltip: 'Filter books',
                  icon: const Icon(Icons.tune_rounded, size: 22),
                  offset: const Offset(0, 48),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (filter) {
                    setState(() => _selectedFilter = filter);
                  },
                  itemBuilder:
                      (context) =>
                          _filters
                              .map(
                                (filter) => PopupMenuItem(
                                  value: filter,
                                  child: Row(
                                    children: [
                                      Expanded(child: Text(filter)),
                                      if (_selectedFilter == filter)
                                        const Icon(
                                          Icons.check_rounded,
                                          size: 18,
                                          color: VaultColors.blue500,
                                        ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                ),
              ],
            ),
            if (_selectedFilter != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text('Filter: $_selectedFilter'),
                  backgroundColor: VaultColors.blue50,
                  side: BorderSide.none,
                  labelStyle: const TextStyle(
                    color: VaultColors.blue700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            const _SearchUnavailableState(),
          ],
        ),
      ),
    );
  }
}

class VaultMyLibraryScreen extends StatefulWidget {
  const VaultMyLibraryScreen({super.key});

  @override
  State<VaultMyLibraryScreen> createState() => _VaultMyLibraryScreenState();
}

class _VaultMyLibraryScreenState extends State<VaultMyLibraryScreen> {
  String? _actionNotice;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const _BooksHeader(title: 'My Library'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  const _BookSearchField(hint: 'Explore books library'),
                  const SizedBox(height: 30),
                  const _UnavailablePanel(
                    message:
                        'Shelf data is unavailable. Vault does not provide a library or shelf API.',
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    key: const Key('vault-add-shelf'),
                    onPressed: () {
                      setState(
                        () =>
                            _actionNotice =
                                'Shelves cannot be created or saved until a library API is available.',
                      );
                    },
                    icon: const Icon(Icons.add_rounded, size: 22),
                    label: const Text('Add shelf'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      foregroundColor: VaultColors.text,
                      side: const BorderSide(color: VaultColors.border),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (_actionNotice != null) ...[
                    const SizedBox(height: 10),
                    _ActionNotice(message: _actionNotice!),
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

class VaultBookShelfScreen extends StatelessWidget {
  const VaultBookShelfScreen({super.key});

  String get _shelfName {
    final arguments = Get.arguments;
    if (arguments is Map<String, dynamic>) {
      final name = arguments['shelfName'];
      if (name is String && name.trim().isNotEmpty) return name.trim();
    }
    return 'Shelf';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _BooksHeader(title: _shelfName),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  const _BookSearchField(hint: 'Search for books'),
                  const SizedBox(height: 28),
                  const _UnavailablePanel(
                    message:
                        'Books in this shelf cannot be loaded without a library API.',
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

class VaultPopularBooksScreen extends StatelessWidget {
  const VaultPopularBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const _BooksHeader(title: 'Popular'),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 18, 16, 24),
                children: [
                  _UnavailablePanel(
                    message:
                        'Popular books cannot be loaded because no book catalogue API is available.',
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Book details and Add to library actions need catalogue and library data.',
                    style: TextStyle(
                      color: VaultColors.neutral700,
                      fontSize: 12,
                      height: 1.4,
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

class VaultBookDetailsScreen extends StatelessWidget {
  const VaultBookDetailsScreen({super.key});

  Map<String, String> get _bookDetails {
    final arguments = Get.arguments;
    if (arguments is! Map<String, dynamic>) return const {};
    return {
      for (final field in const ['title', 'author', 'description'])
        if (arguments[field] is String &&
            (arguments[field] as String).trim().isNotEmpty)
          field: (arguments[field] as String).trim(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final details = _bookDetails;
    final title = details['title'];
    final author = details['author'];
    final description = details['description'];
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _BooksHeader(title: title ?? 'Book details'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                children: [
                  if (author != null) ...[
                    Text(
                      author,
                      style: const TextStyle(
                        color: VaultColors.neutral800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (description != null)
                    Text(
                      description,
                      style: const TextStyle(
                        color: VaultColors.text,
                        fontSize: 16,
                        height: 1.6,
                      ),
                    )
                  else
                    const _UnavailablePanel(
                      message:
                          'Book details are unavailable without a confirmed book catalogue.',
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

class _BooksHeader extends StatelessWidget {
  const _BooksHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Back',
                onPressed: Get.back,
                icon: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: VaultColors.blue50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: VaultColors.blue500,
                    size: 16,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: VaultColors.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookSearchField extends StatelessWidget {
  const _BookSearchField({required this.hint});

  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: VaultColors.neutral700),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: VaultColors.neutral700,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: VaultColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: VaultColors.blue500),
        ),
      ),
    );
  }
}

class _SearchIconButton extends StatelessWidget {
  const _SearchIconButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('vault-books-search'),
      tooltip: 'Search books',
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFFF0F0F0),
        foregroundColor: VaultColors.text,
        fixedSize: const Size(48, 48),
      ),
      icon: const Icon(Icons.search_rounded, size: 22),
    );
  }
}

class _UnavailablePanel extends StatelessWidget {
  const _UnavailablePanel({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: VaultColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.menu_book_outlined,
            color: VaultColors.blue500,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: VaultColors.neutral800,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionNotice extends StatelessWidget {
  const _ActionNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: const TextStyle(
        color: VaultColors.neutral800,
        fontSize: 12,
        height: 1.4,
      ),
    );
  }
}

class _SearchUnavailableState extends StatelessWidget {
  const _SearchUnavailableState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: VaultColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.search_off_rounded, color: VaultColors.blue500, size: 22),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Book results unavailable',
                  style: TextStyle(
                    color: VaultColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Vault has no confirmed book catalogue API. Search results and Add to library are unavailable; no sample books are shown.',
                  style: TextStyle(
                    color: VaultColors.neutral800,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
