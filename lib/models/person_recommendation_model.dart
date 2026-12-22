class PersonRecommendationModel {
  final String userId;
  final String displayName;
  final String username;
  final String? profilePhotoUrl;
  final int? institutionId;
  final String? institutionName;
  final String? institutionAcronym;

  const PersonRecommendationModel({
    required this.userId,
    required this.displayName,
    required this.username,
    this.profilePhotoUrl,
    this.institutionId,
    this.institutionName,
    this.institutionAcronym,
  });

  factory PersonRecommendationModel.fromJson(Map<String, dynamic> json) =>
      PersonRecommendationModel(
        userId: '${json['userId'] ?? ''}',
        displayName: '${json['displayName'] ?? json['username'] ?? ''}',
        username: '${json['username'] ?? ''}',
        profilePhotoUrl: json['profilePhotoUrl'] as String?,
        institutionId: json['institutionId'] as int?,
        institutionName: json['institutionName'] as String?,
        institutionAcronym: json['institutionAcronym'] as String?,
      );
}
