class InstitutionModel {
  final int id;
  final String name;
  final String domain;
  final String? acronym;
  final String? location;
  final String collegeType;
  final String verificationStatus;
  final String accountStatus;
  final String createdAt;
  final String? updatedAt;
  final int contactCount;
  final int facultyCount;

  String get displayName {
    final value = acronym?.trim();
    if (value == null ||
        value.isEmpty ||
        name.toUpperCase().contains('(${value.toUpperCase()})')) {
      return name;
    }
    return '$name ($value)';
  }

  InstitutionModel({
    required this.id,
    required this.name,
    required this.domain,
    this.acronym,
    this.location,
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
      acronym: json['acronym'] as String?,
      location: json['location'] as String?,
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
      'acronym': acronym,
      'location': location,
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
