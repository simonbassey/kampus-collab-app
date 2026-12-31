import 'package:inkstryq/models/vault_resource_model.dart';
import 'package:inkstryq/services/vault_api_service.dart';

class VaultRepository {
  VaultRepository({VaultApiService? apiService})
    : _apiService = apiService ?? VaultApiService();

  final VaultApiService _apiService;

  Future<VaultPagedResources> listResources({
    String? search,
    String? category,
    String? courseCode,
    int? examYear,
    int? programmeId,
    String? academicSession,
    String? tag,
    int page = 0,
    int pageSize = 20,
  }) => _apiService.listResources(
    search: search,
    category: category,
    courseCode: courseCode,
    examYear: examYear,
    programmeId: programmeId,
    academicSession: academicSession,
    tag: tag,
    page: page,
    pageSize: pageSize,
  );

  Future<VaultResourceModel> getResource(int id) => _apiService.getResource(id);

  Future<VaultFileAccessModel> getFileAccess(int id) =>
      _apiService.getFileAccess(id);
}
