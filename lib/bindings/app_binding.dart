import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/student_profile_controller.dart';
import '../controllers/vault_controller.dart';
import '../controllers/people_controller.dart';
import '../controllers/messaging_controller.dart';
import '../repositories/people_repository.dart';
import '../services/people_api_service.dart';
import '../services/auth_service.dart';
import '../services/followed_users_api_service.dart';
import '../services/social_auth/google_auth_provider.dart';
import '../services/social_auth/social_auth_provider.dart';
import '../services/student_profile_service.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    // Register services first
    Get.lazyPut<AuthService>(() => AuthService());
    Get.lazyPut<SocialAuthProviderAdapter>(() => GoogleAuthProviderAdapter());
    Get.lazyPut<StudentProfileService>(() => StudentProfileService());
    Get.lazyPut<FollowedUsersApiService>(() => FollowedUsersApiService());
    Get.lazyPut<PeopleApiService>(() => PeopleApiService());
    Get.lazyPut<PeopleRepository>(
      () => PeopleRepository(apiService: Get.find<PeopleApiService>()),
    );
    Get.put<PeopleController>(
      PeopleController(repository: Get.find<PeopleRepository>()),
      permanent: true,
    );
    Get.lazyPut<MessagingController>(() => MessagingController());
    // Vault screens are several routes deep and remain alive underneath child
    // routes. Keep their shared controller app-scoped so returning to a route
    // cannot leave its State holding an instance GetX has already disposed.
    Get.put<VaultController>(VaultController(), permanent: true);

    // Register AuthController first and make it immediately available
    Get.put<AuthController>(
      AuthController(
        authService: Get.find<AuthService>(),
        socialAuthProvider: Get.find<SocialAuthProviderAdapter>(),
      ),
    );

    // Then register StudentProfileController that depends on AuthController
    // Using Get.put instead of Get.lazyPut to ensure it's immediately available
    Get.put<StudentProfileController>(StudentProfileController());
  }
}
