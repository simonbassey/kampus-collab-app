class FollowedUserModel {
  const FollowedUserModel({required this.userId, this.profilePhotoUrl});

  final String userId;
  final String? profilePhotoUrl;

  factory FollowedUserModel.fromJson(Map<String, dynamic> json) {
    final userId = json['userId'];
    final profilePhotoUrl = json['profilePhotoUrl'];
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
    );
  }
}
