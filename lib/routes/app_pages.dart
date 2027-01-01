import 'package:get/get.dart';
import 'package:inkstryq/pages/feed/feed_screen.dart';
import 'package:inkstryq/pages/feed/_pages/feed_search_screen.dart';
import 'package:inkstryq/pages/chat_ai/chat_ai_page.dart';
import 'package:inkstryq/pages/onboarding/academic_details_screen.dart';
import 'package:inkstryq/pages/auth/create_account_flow/create_account_screen.dart';
import 'package:inkstryq/pages/auth/create_account_flow/create_account_otp_screen.dart';
import 'package:inkstryq/pages/auth/forgot_password_flow/create_new_password_screen.dart';
import 'package:inkstryq/pages/auth/forgot_password_flow/forgot_password_otp_screen.dart';
import 'package:inkstryq/pages/auth/forgot_password_flow/forgot_password_screen.dart';
import 'package:inkstryq/pages/auth/forgot_password_flow/password_reset_success_screen.dart';
import 'package:inkstryq/pages/profile/profile_setup_screen.dart';
import 'package:inkstryq/pages/profile/profile_page.dart';
import 'package:inkstryq/pages/profile/edit_profile_page.dart';
import 'package:inkstryq/pages/profile/edit_student_details_page.dart';
import '../pages/splash_screen.dart';
import '../pages/first_screen.dart';
import '../pages/auth/login_screen.dart';
import '../pages/auth/signup_screen.dart';
import '../pages/vault/vault_screens.dart';
import '../pages/vault/vault_add_past_question_screen.dart';
import '../pages/vault/vault_books_screens.dart';
import '../pages/inbox/inbox_screens.dart';
import '../pages/people/people_screens.dart';
import '../pages/profile/view_profile_page.dart';

class AppPages {
  static const initial = '/splash';

  static final routes = [
    GetPage(name: '/splash', page: () => const SplashScreen()),
    GetPage(name: '/first', page: () => const FirstScreen()),
    GetPage(name: '/login', page: () => const LoginScreen()),
    GetPage(name: '/signup', page: () => const SignupScreen()),
    GetPage(name: '/forgot-password', page: () => const ForgotPasswordScreen()),
    GetPage(
      name: '/forgot-password-otp',
      page: () => const ForgotPasswordOtpScreen(),
    ),
    GetPage(
      name: '/create-new-password',
      page: () => const CreateNewPasswordScreen(),
    ),
    GetPage(
      name: '/password-reset-success',
      page: () => const PasswordResetSuccessScreen(),
    ),
    GetPage(name: '/create-account', page: () => const CreateAccountScreen()),
    GetPage(
      name: '/create-account-otp',
      page: () => const CreateAccountOtpScreen(),
    ),
    GetPage(
      name: '/academic-details',
      page: () => const AcademicDetailsScreen(),
    ),
    GetPage(name: '/feed', page: () => const FeedScreen()),
    GetPage(name: '/profile-setup', page: () => const ProfileSetupScreen()),
    GetPage(name: '/profile', page: () => const ProfilePage()),
    GetPage(
      name: '/profile/view',
      page: () {
        final args = Get.arguments as Map? ?? const {};
        return ViewProfilePage(
          userId: '${args['userId'] ?? ''}',
          userName: '${args['userName'] ?? 'User'}',
          userAvatar: '${args['userAvatar'] ?? ''}',
        );
      },
    ),
    GetPage(name: '/chat_ai', page: () => const ChatAIPage()),
    GetPage(name: '/feed-search', page: () => const FeedSearchScreen()),
    GetPage(name: '/edit-profile', page: () => const EditProfilePage()),
    GetPage(
      name: '/edit-student-details',
      page: () => const EditStudentDetailsPage(),
    ),
    GetPage(name: '/vault', page: () => const VaultEntryScreen()),
    GetPage(name: '/vault/books', page: () => const VaultBooksLandingScreen()),
    GetPage(
      name: '/vault/books/search',
      page: () => const VaultBookSearchScreen(),
    ),
    GetPage(
      name: '/vault/books/library',
      page: () => const VaultMyLibraryScreen(),
    ),
    GetPage(
      name: '/vault/books/shelf',
      page: () => const VaultBookShelfScreen(),
    ),
    GetPage(
      name: '/vault/books/popular',
      page: () => const VaultPopularBooksScreen(),
    ),
    GetPage(
      name: '/vault/books/details',
      page: () => const VaultBookDetailsScreen(),
    ),
    GetPage(name: '/vault/levels', page: () => const VaultLevelScreen()),
    GetPage(
      name: '/vault/add-past-question',
      page: () => const VaultAddPastQuestionScreen(),
    ),
    GetPage(name: '/vault/downloads', page: () => const VaultDownloadsScreen()),
    GetPage(name: '/vault/courses', page: () => const VaultCourseScreen(), preventDuplicates: false),
    GetPage(
      name: '/vault/past-questions',
      page: () => const VaultPastQuestionsScreen(),
      preventDuplicates: false,
    ),
    GetPage(
      name: '/vault/search-past-questions',
      page: () => const VaultSearchPastQuestionsScreen(),
    ),
    GetPage(name: '/vault/preview', page: () => const VaultPdfPreviewScreen()),
    GetPage(name: '/inbox', page: () => const InboxScreen()),
    GetPage(name: '/people/discover', page: () => const DiscoverPeopleScreen()),
    GetPage(name: '/people/list', page: () => const PeopleListScreen()),
    GetPage(name: '/messaging/privacy', page: () => const MessagingPrivacyScreen()),
    GetPage(name: '/inbox/requests', page: () => const MessageRequestsScreen()),
    GetPage(
      name: '/inbox/conversation',
      page: () => const ConversationScreen(),
    ),
    GetPage(
      name: '/inbox/new-conversation',
      page: () => const NewConversationScreen(),
    ),
  ];
}
