class InstitutionModel {
  final int id;
  final String name;
  final String domain;
  final String collegeType;
  final String verificationStatus;
  final String accountStatus;
  final String createdAt;
  final String? updatedAt;
  final int contactCount;
  final int facultyCount;

  InstitutionModel({
    required this.id,
    required this.name,
    required this.domain,
    required this.collegeType,
    required this.verificationStatus,
    required this.accountStatus,
    required this.createdAt,
    this.updatedAt,
    required this.contactCount,
    required this.facultyCount,
  });

  factory InstitutionModel.fromJson(Map<String, dynamic> json) {
    return InstitutionModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? 'Unnamed institution',
      domain: json['domain'] as String? ?? '',
      collegeType: json['collegeType'] as String? ?? '',
      verificationStatus: json['verificationStatus']?.toString() ?? '',
      accountStatus: json['accountStatus']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString(),
      contactCount: (json['contactCount'] as num?)?.toInt() ?? 0,
      facultyCount: (json['facultyCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'domain': domain,
      'collegeType': collegeType,
      'verificationStatus': verificationStatus,
      'accountStatus': accountStatus,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'contactCount': contactCount,
      'facultyCount': facultyCount,
    };
  }
}
