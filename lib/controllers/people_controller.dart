import 'dart:async';

import 'package:get/get.dart';

import '../models/people_models.dart';
import '../repositories/people_repository.dart';

class PeopleController extends GetxController {
  PeopleController({PeopleRepository? repository})
    : _repository = repository ?? PeopleRepository();

  final PeopleRepository _repository;
  final people = <PublicPerson>[].obs;
  final listPeople = <PublicPerson>[].obs;
  final statuses = <String, FollowStatus>{}.obs;
  final busyFollowIds = <String>{}.obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isListLoading = false.obs;
  final error = ''.obs;
  final listError = ''.obs;
  final hasMore = false.obs;
  final listHasMore = false.obs;
  String _query = '';
  int _page = 0;
  int _listPage = 1;
  int _generation = 0;
  int _listGeneration = 0;
  final Set<String> _statusLoads = {};

  Future<void> load({String query = '', bool reset = true}) async {
    final normalized = query.trim();
    if (reset) {
      _query = normalized;
      _page = 0;
      final generation = ++_generation;
      people.clear();
      isLoading.value = true;
      isLoadingMore.value = false;
      error.value = '';
      try {
        final result = await _repository.load(query: _query, page: 0);
        if (generation != _generation) return;
        people.assignAll(result.items);
        hasMore.value = result.hasMore;
        _page = result.page;
        isLoading.value = false;
        unawaited(_loadStatuses(result.items));
      } catch (exception) {
        if (generation != _generation) return;
        error.value = exception.toString();
        isLoading.value = false;
      }
      return;
    }
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    final generation = _generation;
    isLoadingMore.value = true;
    error.value = '';
    try {
      final result = await _repository.load(query: _query, page: _page + 1);
      if (generation != _generation) return;
      final ids = people.map((item) => item.userId).toSet();
      people.addAll(result.items.where((item) => ids.add(item.userId)));
      hasMore.value = result.hasMore;
      _page = result.page;
      isLoadingMore.value = false;
      unawaited(_loadStatuses(result.items));
    } catch (exception) {
      if (generation != _generation) return;
      error.value = exception.toString();
      isLoadingMore.value = false;
    }
  }

  Future<void> loadList({required String kind, String? userId, bool reset = true}) async {
    if (reset) {
      final generation = ++_listGeneration;
      _listPage = 1;
      listPeople.clear();
      isListLoading.value = true;
      listError.value = '';
      try {
        final result = await _getList(kind, userId, 1);
        if (generation != _listGeneration) return;
        listPeople.assignAll(result.items);
        listHasMore.value = result.hasMore;
        isListLoading.value = false;
        unawaited(_loadStatuses(result.items));
      } catch (exception) {
        if (generation != _listGeneration) return;
        listError.value = exception.toString();
        isListLoading.value = false;
      }
      return;
    }
    if (isListLoading.value || !listHasMore.value) return;
    final generation = _listGeneration;
    final page = _listPage + 1;
    isListLoading.value = true;
    try {
      final result = await _getList(kind, userId, page);
      if (generation != _listGeneration) return;
      final ids = listPeople.map((item) => item.userId).toSet();
      listPeople.addAll(result.items.where((item) => ids.add(item.userId)));
      _listPage = result.page;
      listHasMore.value = result.hasMore;
      isListLoading.value = false;
      unawaited(_loadStatuses(result.items));
    } catch (exception) {
      if (generation != _listGeneration) return;
      listError.value = exception.toString();
      isListLoading.value = false;
    }
  }

  Future<PeoplePage> _getList(String kind, String? userId, int page) =>
      kind == 'followers'
          ? _repository.followers(userId: userId, page: page)
          : _repository.following(userId: userId, page: page);

  Future<void> _loadStatuses(List<PublicPerson> items) async {
    final users = items
        .where(
          (person) =>
              !statuses.containsKey(person.userId) &&
              _statusLoads.add(person.userId),
        )
        .toList();
    await Future.wait(users.map((person) async {
      try {
        statuses[person.userId] = await _repository.followStatus(person.userId);
      } catch (_) {
        // The list is still usable when an optional per-person badge fails.
      } finally {
        _statusLoads.remove(person.userId);
      }
    }));
  }

  Future<bool> setFollowing(String userId, bool value) async {
    if (!busyFollowIds.add(userId)) return false;
    busyFollowIds.refresh();
    try {
      final status = await _repository.setFollowing(userId, value);
      statuses[userId] = status;
      return status.isFollowing == value;
    } catch (exception) {
      error.value = exception.toString();
      return false;
    } finally {
      busyFollowIds.remove(userId);
      busyFollowIds.refresh();
    }
  }
}
