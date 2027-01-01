import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:inkstryq/pages/vault/vault_books_screens.dart';
import 'package:inkstryq/pages/vault/vault_screens.dart';
import 'package:inkstryq/widgets/custom_bottom_navbar.dart';

void main() {
  setUp(Get.reset);
  tearDown(Get.reset);

  testWidgets('Books entry opens landing and its depicted destinations', (
    tester,
  ) async {
    await tester.pumpWidget(_vaultApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Books'));
    await tester.pumpAndSettle();

    expect(find.text('Currently reading'), findsOneWidget);
    expect(find.text('Popular'), findsOneWidget);
    expect(find.text('Gifted Hands'), findsNothing);
    expect(find.text('Think Big'), findsNothing);
    expect(find.byType(CustomBottomNavBar), findsOneWidget);

    await tester.tap(find.text('See more'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Popular books cannot be loaded because no book catalogue API is available.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('My Library'), findsOneWidget);
    expect(find.textContaining('Shelf data is unavailable'), findsOneWidget);
    expect(find.byKey(const Key('vault-add-shelf')), findsOneWidget);
  });

  testWidgets('Books landing shared navigation opens Ask AI', (tester) async {
    await tester.pumpWidget(_vaultApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Books'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask AI'));
    await tester.pumpAndSettle();

    expect(find.text('Ask AI destination'), findsOneWidget);
  });

  testWidgets('Books search opens an honest unavailable results state', (
    tester,
  ) async {
    await tester.pumpWidget(_vaultApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Books'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('vault-books-search')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('vault-book-search-query')), findsOneWidget);
    expect(find.text('Book results unavailable'), findsOneWidget);
    expect(find.text('Gifted Hands'), findsNothing);
    expect(find.text('Think Big'), findsNothing);
  });

  testWidgets('Author, Genre, and Title filters are selectable states', (
    tester,
  ) async {
    await tester.pumpWidget(
      const GetMaterialApp(home: VaultBookSearchScreen()),
    );
    await tester.enterText(
      find.byKey(const Key('vault-book-search-query')),
      'fiction',
    );

    for (final filter in ['Author', 'Genre', 'Title']) {
      await tester.tap(find.byKey(const Key('vault-book-search-filter')));
      await tester.pumpAndSettle();
      expect(find.text('Author'), findsOneWidget);
      expect(find.text('Genre'), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
      await tester.tap(find.text(filter).last);
      await tester.pumpAndSettle();
      expect(find.text('Filter: $filter'), findsOneWidget);
      expect(find.text('Book results unavailable'), findsOneWidget);
    }
  });

  testWidgets('Add shelf does not create or persist fake library data', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: VaultMyLibraryScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('vault-add-shelf')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Shelves cannot be created or saved until a library API is available.',
      ),
      findsOneWidget,
    );
    expect(find.text('Books of wisdom'), findsNothing);
  });

  testWidgets('shelf and detail routes show unavailable states without data', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: VaultBookShelfScreen()));
    expect(find.text('Shelf'), findsOneWidget);
    expect(
      find.text('Books in this shelf cannot be loaded without a library API.'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      const GetMaterialApp(home: VaultBookDetailsScreen()),
    );
    expect(find.text('Book details'), findsOneWidget);
    expect(
      find.text(
        'Book details are unavailable without a confirmed book catalogue.',
      ),
      findsOneWidget,
    );
  });
}

GetMaterialApp _vaultApp() => GetMaterialApp(
  getPages: [
    GetPage(name: '/vault', page: () => const VaultEntryScreen()),
    GetPage(name: '/vault/books', page: () => const VaultBooksLandingScreen()),
    GetPage(
      name: '/vault/books/search',
      page: () => const VaultBookSearchScreen(),
    ),
    GetPage(
      name: '/vault/books/library',
      page: () => const VaultMyLibraryScreen(),
    ),
    GetPage(
      name: '/vault/books/shelf',
      page: () => const VaultBookShelfScreen(),
    ),
    GetPage(
      name: '/vault/books/popular',
      page: () => const VaultPopularBooksScreen(),
    ),
    GetPage(
      name: '/vault/books/details',
      page: () => const VaultBookDetailsScreen(),
    ),
    GetPage(
      name: '/feed',
      page: () => const Scaffold(body: Text('Home destination')),
    ),
    GetPage(
      name: '/inbox',
      page: () => const Scaffold(body: Text('Inbox destination')),
    ),
    GetPage(
      name: '/chat_ai',
      page: () => const Scaffold(body: Text('Ask AI destination')),
    ),
  ],
  initialRoute: '/vault',
);
