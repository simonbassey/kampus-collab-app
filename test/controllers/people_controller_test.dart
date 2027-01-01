import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:inkstryq/controllers/people_controller.dart';
import 'package:inkstryq/models/people_models.dart';
import 'package:inkstryq/repositories/people_repository.dart';

class _PeopleRepository extends PeopleRepository {
  final calls = <String>[];
  final pending = <String, Completer<PeoplePage>>{};
  bool isFollowing = false;

  @override
  Future<PeoplePage> load({String query = '', int page = 0}) {
    calls.add('$query:$page');
    final key = '$query:$page';
    final completer = pending[key];
    if (completer != null) return completer.future;
    return Future.value(PeoplePage(
      items: [PublicPerson(userId: '$query-$page', displayName: query, username: '')],
      page: page,
      pageSize: 1,
      totalCount: 2,
      hasMore: page == 0,
    ));
  }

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
  test('search generation prevents a stale recommendation response replacing results', () async {
    final repository = _PeopleRepository();
    final old = Completer<PeoplePage>();
    repository.pending[':0'] = old;
    final controller = PeopleController(repository: repository);
    final oldLoad = controller.load();
    await controller.load(query: 'casey');
    expect(controller.people.single.userId, 'casey-0');
    old.complete(PeoplePage(
      items: [PublicPerson(userId: 'stale', displayName: 'Stale', username: '')],
      page: 0,
      pageSize: 1,
      totalCount: 1,
      hasMore: false,
    ));
    await oldLoad;
    expect(controller.people.single.userId, 'casey-0');
  });

  test('pagination appends unique results and follow action records target state', () async {
    final controller = PeopleController(repository: _PeopleRepository());
    await controller.load(query: 'alex');
    await controller.load(reset: false);
    expect(controller.people.map((person) => person.userId), ['alex-0', 'alex-1']);
    expect(await controller.setFollowing('alex-0', true), isTrue);
    expect(controller.statuses['alex-0']?.isFollowing, isTrue);
  });
}
