import 'package:shared_preferences/shared_preferences.dart';

class SignInPreferences {
  static const String rememberedEmailKey = 'remembered_sign_in_email';

  static Future<String?> getRememberedEmail() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(rememberedEmailKey);
  }

  static Future<void> saveRememberedEmail(String email) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(rememberedEmailKey, email);
  }

  static Future<void> clearRememberedEmail() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(rememberedEmailKey);
  }
}
