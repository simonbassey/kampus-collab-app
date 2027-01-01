import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:inkstryq/controllers/people_controller.dart';
import 'package:inkstryq/models/people_models.dart';
import 'package:inkstryq/pages/people/people_screens.dart';
import 'package:inkstryq/repositories/people_repository.dart';

class _PeopleRepository extends PeopleRepository {
  bool isFollowing = false;

  @override
  Future<PeoplePage> following({String? userId, int page = 1}) async =>
      PeoplePage(
        items: const [
          PublicPerson(
            userId: 'person-1',
            displayName: 'Taylor Student',
            username: 'taylor',
          ),
        ],
        page: page,
        pageSize: 20,
        totalCount: 1,
        hasMore: false,
      );

  @override
  Future<PeoplePage> followers({String? userId, int page = 1}) =>
      following(userId: userId, page: page);

  @override
  Future<PeoplePage> load({String query = '', int page = 0}) async => PeoplePage(
    items: query.isEmpty
        ? [
            const PublicPerson(
              userId: 'person-1',
              displayName: 'Taylor Student',
              username: 'taylor',
              institutionName: 'North University',
            ),
          ]
        : [
            PublicPerson(
              userId: 'search-$query',
              displayName: 'Search $query',
              username: query,
            ),
          ],
    page: page,
    pageSize: 10,
    totalCount: 1,
    hasMore: false,
  );

  @override
  Future<FollowStatus> followStatus(String userId) async => FollowStatus(
    isFollowing: isFollowing,
    isFollower: false,
    isMutual: false,
  );

  @override
  Future<FollowStatus> setFollowing(String userId, bool value) async {
    isFollowing = value;
    return FollowStatus(isFollowing: value, isFollower: false, isMutual: false);
  }
}

void main() {
  tearDown(Get.reset);

  testWidgets('discover people shows profile details and follows a person', (tester) async {
    final repository = _PeopleRepository();
    Get.put(PeopleController(repository: repository));
    await tester.pumpWidget(const GetMaterialApp(home: DiscoverPeopleScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Taylor Student'), findsOneWidget);
    expect(find.text('@taylor'), findsOneWidget);
    expect(find.text('North University'), findsOneWidget);
    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(repository.isFollowing, isTrue);
    expect(find.text('Following'), findsNWidgets(2));
  });

  testWidgets('following list uses its route arguments and renders status actions', (tester) async {
    Get.put(PeopleController(repository: _PeopleRepository()));
    await tester.pumpWidget(
      GetMaterialApp(
        home: const PeopleListScreen(),
        getPages: [
          GetPage(name: '/', page: () => const PeopleListScreen()),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Following'), findsOneWidget);
  });
}
