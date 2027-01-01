import 'package:get/get.dart';
import 'package:inkstryq/models/vault_resource_model.dart';
import 'package:inkstryq/repositories/vault_repository.dart';

class VaultController extends GetxController {
  VaultController({VaultRepository? repository})
    : _repository = repository ?? VaultRepository();

  final VaultRepository _repository;
  final resources = <VaultResourceModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final error = ''.obs;
  final hasMore = true.obs;
  final totalCount = 0.obs;
  final availableExamYears = <int>[].obs;

  String? _search;
  String? _category;
  String? _courseCode;
  int? _examYear;
  int? _programmeId;
  String? _academicSession;
  String? _tag;
  int _nextPage = 0;
  int _requestGeneration = 0;
  static const int _pageSize = 20;

  Future<void> loadResources({
    String? search,
    String? category,
    String? courseCode,
    int? examYear,
    int? programmeId,
    String? academicSession,
    String? tag,
  }) async {
    final generation = ++_requestGeneration;
    final courseChanged = courseCode != _courseCode;
    _search = search;
    _category = category;
    _courseCode = courseCode;
    _examYear = examYear;
    _programmeId = programmeId;
    _academicSession = academicSession;
    _tag = tag;
    _nextPage = 0;
    hasMore.value = true;
    isLoading.value = true;
    isLoadingMore.value = false;
    resources.clear();
    totalCount.value = 0;
    error.value = '';
    // Keep the unfiltered year choices while a year filter is active. The
    // past questions header still needs those options for the next selection.
    if (examYear == null && courseChanged) {
      availableExamYears.clear();
    }
    try {
      final result = await _repository.listResources(
        search: _search,
        category: _category,
        courseCode: _courseCode,
        examYear: _examYear,
        programmeId: _programmeId,
        academicSession: _academicSession,
        tag: _tag,
        page: 0,
        pageSize: _pageSize,
      );
      if (generation != _requestGeneration) return;
      resources.assignAll(result.items);
      _collectYears(result.items, examYear);
      totalCount.value = result.totalCount;
      hasMore.value = result.hasMore;
      _nextPage = result.page + 1;
    } catch (exception) {
      if (generation != _requestGeneration) return;
      resources.clear();
      error.value = exception.toString();
    } finally {
      if (generation == _requestGeneration) isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    error.value = '';
    final generation = _requestGeneration;
    try {
      final result = await _repository.listResources(
        search: _search,
        category: _category,
        courseCode: _courseCode,
        examYear: _examYear,
        programmeId: _programmeId,
        academicSession: _academicSession,
        tag: _tag,
        page: _nextPage,
        pageSize: _pageSize,
      );
      if (generation != _requestGeneration) return;
      resources.addAll(result.items);
      _collectYears(result.items, _examYear);
      totalCount.value = result.totalCount;
      hasMore.value = result.hasMore;
      _nextPage = result.page + 1;
    } catch (exception) {
      if (generation != _requestGeneration) return;
      error.value = exception.toString();
    } finally {
      if (generation == _requestGeneration) isLoadingMore.value = false;
    }
  }

  void _collectYears(List<VaultResourceModel> items, int? requestedYear) {
    if (requestedYear != null) return;
    final years =
        items
            .where((resource) => resource.isQuestionPaper)
            .map((resource) => resource.examYear)
            .whereType<int>();
    availableExamYears.addAll(
      years.where((year) => !availableExamYears.contains(year)),
    );
    availableExamYears.sort((a, b) => b.compareTo(a));
  }

  Future<VaultResourceModel?> getResource(int id) async {
    error.value = '';
    try {
      return await _repository.getResource(id);
    } catch (exception) {
      error.value = exception.toString();
      return null;
    }
  }

  Future<VaultFileAccessModel?> getFileAccess(int id) async {
    error.value = '';
    try {
      return await _repository.getFileAccess(id);
    } catch (exception) {
      error.value = exception.toString();
      return null;
    }
  }
}
