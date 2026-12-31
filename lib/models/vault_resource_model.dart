class VaultResourceModel {
  const VaultResourceModel({
    required this.id,
    required this.resourceType,
    required this.title,
    this.description,
    required this.fileName,
    required this.fileSizeBytes,
    required this.uploadedAt,
    required this.moderationState,
    this.institutionId,
    this.academicProgramId,
    this.courseCode,
    this.courseTitle,
    this.academicSession,
    this.examYear,
    this.category,
    this.tags = const [],
    this.rejectionReason,
  });

  final int id;
  final String resourceType;
  final String title;
  final String? description;
  final String fileName;
  final int fileSizeBytes;
  final DateTime uploadedAt;
  final String moderationState;
  final int? institutionId;
  final int? academicProgramId;
  final String? courseCode;
  final String? courseTitle;
  final String? academicSession;
  final int? examYear;
  final String? category;
  final List<String> tags;
  final String? rejectionReason;

  bool get isQuestionPaper => resourceType == 'question_paper';
  bool get isAcademicMaterial => resourceType == 'academic_material';

  factory VaultResourceModel.fromJson(Map<String, dynamic> json) {
    return VaultResourceModel(
      id: _requiredInt(json, 'id'),
      resourceType: _requiredString(json, 'resourceType'),
      title: _requiredString(json, 'title'),
      description: json['description'] as String?,
      fileName: _requiredString(json, 'fileName'),
      fileSizeBytes: _requiredInt(json, 'fileSizeBytes'),
      uploadedAt: DateTime.parse(_requiredString(json, 'uploadedAt')),
      moderationState: _requiredString(json, 'moderationState'),
      institutionId: _optionalInt(json['institutionId']),
      academicProgramId: _optionalInt(json['academicProgramId']),
      courseCode: json['courseCode'] as String?,
      courseTitle: json['courseTitle'] as String?,
      academicSession: json['academicSession'] as String?,
      examYear: _optionalInt(json['examYear']),
      category: json['category'] as String?,
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((value) => value as String)
          .toList(growable: false),
      rejectionReason: json['rejectionReason'] as String?,
    );
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) throw FormatException('Vault $key must be a string');
    return value;
  }

  static int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    final parsed = _optionalInt(value);
    if (parsed == null) throw FormatException('Vault $key must be an integer');
    return parsed;
  }

  static int? _optionalInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num && value == value.toInt()) return value.toInt();
    if (value is String) return int.tryParse(value);
    throw const FormatException('Vault numeric field has an invalid type');
  }
}

class VaultPagedResources {
  const VaultPagedResources({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  final List<VaultResourceModel> items;
  final int totalCount;
  final int page;
  final int pageSize;
  final bool hasMore;

  factory VaultPagedResources.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    if (items is! List) {
      throw const FormatException('Vault items must be a list');
    }
    return VaultPagedResources(
      items: items
          .map(
            (item) => VaultResourceModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false),
      totalCount: VaultResourceModel._requiredInt(json, 'totalCount'),
      page: VaultResourceModel._requiredInt(json, 'page'),
      pageSize: VaultResourceModel._requiredInt(json, 'pageSize'),
      hasMore: json['hasMore'] == true,
    );
  }
}

class VaultFileAccessModel {
  const VaultFileAccessModel({required this.url, required this.expiresAt});

  final Uri url;
  final DateTime expiresAt;

  factory VaultFileAccessModel.fromJson(Map<String, dynamic> json) {
    final url = json['url'];
    final expiresAt = json['expiresAt'];
    if (url is! String || expiresAt is! String) {
      throw const FormatException('Invalid Vault file-access response');
    }
    final parsedUrl = Uri.tryParse(url);
    if (parsedUrl == null || !parsedUrl.hasScheme || parsedUrl.host.isEmpty) {
      throw const FormatException('Vault file-access URL is invalid');
    }
    return VaultFileAccessModel(
      url: parsedUrl,
      expiresAt: DateTime.parse(expiresAt),
    );
  }
}
