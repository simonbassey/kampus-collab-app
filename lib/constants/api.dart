/// API Constants for Kampus Collab Application
///
/// To run against your local dev server, launch with:
///   flutter run --dart-define=API_BASE_URL=http://localhost:5000
///
/// For Android emulator use http://10.0.2.2:5000 instead of localhost.
/// Without --dart-define, the remote Azure server is used.
class ApiConstants {
  static bool isSuccessfulStatusCode(int statusCode) =>
      statusCode >= 200 && statusCode < 300;
  // Base API URL — override with --dart-define=API_BASE_URL=http://localhost:5000
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue:
        'https://kampus-collab-btbxgab6b4fddje7.westeurope-01.azurewebsites.net',
  );
  static const String apiPrefix = '$baseUrl/api';

  // Auth endpoints
  static const String token = '$apiPrefix/auth/Token';
  static const String login =
      '$apiPrefix/auth/login'; // From development constants
  static const String register =
      '$apiPrefix/auth/register'; // From development constants
  static const String currentUser =
      '$apiPrefix/auth/me'; // From development constants
  static const String refreshToken = '$apiPrefix/auth/refresh';
  static const String socialAuth = '$apiPrefix/auth/social';

  // Onboarding endpoints
  static const String initiateOnboarding = '$apiPrefix/onboarding/initiate';
  static const String completeOnboarding =
      '$apiPrefix/onboarding/{email}/complete';

  // OTP endpoints
  static const String verifyOtp = '$apiPrefix/otp/verify';
  static const String resendOtp = '$apiPrefix/otp/resend/{recipientEmail}';

  // User endpoints
  static const String getUserById = '$apiPrefix/users/{id}';
  static const String getAllUsers = '$apiPrefix/users';
  static const String getUserFollowers = '$apiPrefix/users/{userId}/followers';
  static const String getUserFollowing = '$apiPrefix/users/{userId}/following';
  static const String setUsername = '$apiPrefix/users/usernames/{username}/set';
  static const String followUser = '$apiPrefix/users/{userId}/follow';
  static const String peopleRecommendations =
      '$apiPrefix/people/recommendations';
  static const String peopleSearch = '$apiPrefix/people/search';
  static const String unfollowUser = '$apiPrefix/users/{userId}/unfollow';

  // Post endpoints
  static const String getPosts = '$apiPrefix/posts';
  static const String createPost = '$apiPrefix/posts';
  static const String getPostById = '$apiPrefix/posts/{id}';
  static const String postsFeed = '$apiPrefix/posts/feed';
  static const String searchPosts = '$apiPrefix/posts/search';

  // Vault resource endpoints
  static const String vaultResources = '$apiPrefix/vault/resources';
  static const String vaultResourceById = '$apiPrefix/vault/resources/{id}';
  static const String vaultFileAccess =
      '$apiPrefix/vault/resources/{id}/file-access';

  // Messaging endpoints implemented by Core-Service.
  static const String chats = '$apiPrefix/chats';
  static const String devices = '$apiPrefix/devices';
  static const String deliveryReceipts =
      '$apiPrefix/chats/{chatId}/messages/delivery-receipts';
  static const String messageDeliveryReceipts =
      '$apiPrefix/chats/{chatId}/messages/{messageId}/delivery-receipts';
  static const String chatMessages = '$apiPrefix/chats/{chatId}/messages';
  static const String chatReadState = '$apiPrefix/chats/{chatId}/read-state';
  static const String chatMessageRead =
      '$apiPrefix/chats/{chatId}/messages/{messageId}/read';
  static const String messagingHub = '$baseUrl/hubs/messaging';

  // Student Profile endpoints
  static const String createStudentProfile =
      '$apiPrefix/StudentProfiles/create';
  static const String getStudentProfileById = '$apiPrefix/StudentProfiles/{id}';
  // Removed deprecated endpoint: getAllStudentProfiles
  static const String updateStudentProfile =
      '$apiPrefix/StudentProfiles/update/{id}';
  static const String deleteStudentProfile =
      '$apiPrefix/StudentProfiles/delete/{id}';

  // New Profile endpoints
  static const String getCurrentUserProfile = '$apiPrefix/profile/me';
  static const String currentUserFollowing = '$apiPrefix/following/me';
  static const String currentUserFollowers = '$apiPrefix/followers/me';
  static const String getUserProfileById = '$apiPrefix/profile/{userId}';
  static const String createAcademicProfile = '$apiPrefix/profile/me/academic';
  static const String profiles =
      '$apiPrefix/profiles'; // Generic profiles endpoint from development constants

  // Institution endpoints
  static const String createInstitution = '$apiPrefix/institutions/create';
  static const String getInstitutionById = '$apiPrefix/institutions/{id}';
  static const String updateInstitution = '$apiPrefix/institutions/{id}';
  static const String deleteInstitution = '$apiPrefix/institutions/{id}';
  static const String getAllInstitutions = '$apiPrefix/institutions';

  // Faculty endpoints
  static const String addFaculty =
      '$apiPrefix/institutions/{institutionId}/faculties/add';
  static const String getFaculties =
      '$apiPrefix/institutions/{institutionId}/faculties';
  static const String getFacultyById =
      '$apiPrefix/institutions/{institutionId}/faculties/{facultyId}';
  static const String updateFaculty =
      '$apiPrefix/institutions/{institutionId}/faculties/{facultyId}';
  static const String deleteFaculty =
      '$apiPrefix/institutions/{institutionId}/faculties/{facultyId}';

  // Program endpoints
  static const String createProgram =
      '$apiPrefix/institutions/{institutionId}/faculties/{facultyId}/programs';
  static const String getPrograms =
      '$apiPrefix/institutions/{institutionId}/faculties/{facultyId}/programs';
  static const String getProgramById =
      '$apiPrefix/institutions/{institutionId}/faculties/{facultyId}/programs/{programId}';
  static const String updateProgram =
      '$apiPrefix/institutions/{institutionId}/faculties/{facultyId}/programs/{programId}';
  static const String deleteProgram =
      '$apiPrefix/institutions/{institutionId}/faculties/{facultyId}/programs/{programId}';

  // Institution Contact endpoints
  static const String createInstitutionContact =
      '$apiPrefix/InstitutionContact';
  static const String getInstitutionContactById =
      '$apiPrefix/InstitutionContact/{id}';
  static const String updateInstitutionContact =
      '$apiPrefix/InstitutionContact/{id}';
  static const String deleteInstitutionContact =
      '$apiPrefix/InstitutionContact/{id}';
  static const String getInstitutionContactsByInstitutionId =
      '$apiPrefix/InstitutionContact/institution/{institutionId}';

  // Default timeout durations (imported from development constants)
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
}
