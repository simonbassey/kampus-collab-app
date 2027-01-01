class FollowedUserModel {
  const FollowedUserModel({
    required this.userId,
    this.profilePhotoUrl,
    this.displayName = '',
    this.username = '',
    this.institutionName,
  });

  final String userId;
  final String? profilePhotoUrl;
  final String displayName;
  final String username;
  final String? institutionName;

  factory FollowedUserModel.fromJson(Map<String, dynamic> json) {
    final userId = json['userId'];
    final profilePhotoUrl = json['profilePhotoUrl'] ?? json['avatarUrl'];
    if (userId is! String || userId.trim().isEmpty) {
      throw const FormatException('Followed-user response has no userId.');
    }
    if (profilePhotoUrl != null && profilePhotoUrl is! String) {
      throw const FormatException(
        'Followed-user response has an invalid profilePhotoUrl.',
      );
    }
    return FollowedUserModel(
      userId: userId,
      profilePhotoUrl: profilePhotoUrl as String?,
      displayName: '${json['displayName'] ?? ''}',
      username: '${json['username'] ?? ''}',
      institutionName: json['institutionName'] as String?,
    );
  }
}
