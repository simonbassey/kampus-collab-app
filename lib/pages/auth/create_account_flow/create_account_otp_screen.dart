import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../controllers/auth_controller.dart';

class CreateAccountOtpScreen extends StatefulWidget {
  const CreateAccountOtpScreen({super.key});

  @override
  State<CreateAccountOtpScreen> createState() => _CreateAccountOtpScreenState();
}

class _CreateAccountOtpScreenState extends State<CreateAccountOtpScreen> {
  final AuthController _authController = Get.find<AuthController>();
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();

  String? _email;
  bool _isOtpValid = true;
  bool _isOtpCorrect = false;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocusNode.requestFocus();
    });

    // Get email from arguments if available
    if (Get.arguments != null && Get.arguments['email'] != null) {
      _email = Get.arguments['email'];

      // Store the email in the controller for further API calls
      _authController.currentEmail.value = _email!;

      // An unverified login needs a fresh code. Signup already sent one during
      // initiation, so that flow must not automatically send another.
      if (Get.arguments['resendOnOpen'] == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // Trigger OTP resend and show notification
          _authController.resendOtp().then((success) {
            if (!mounted) return;
            String message =
                success
                    ? 'A verification code has been sent to your email'
                    : (_authController.errorMessage.value.isNotEmpty
                        ? _authController.errorMessage.value
                        : 'Failed to send verification code. Try using the resend button.');

            Get.snackbar(
              success ? 'Code Sent' : 'Error',
              message,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: success ? Colors.blue[100] : Colors.red[100],
              colorText: success ? Colors.blue[900] : Colors.red[900],
              margin: const EdgeInsets.all(16),
            );
          });
        });
      }
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  Future<void> _resendCode() async {
    final success = await _authController.resendOtp();
    if (!mounted) return;
    if (success) {
      _otpController.clear();
      setState(() {
        _isOtpValid = true;
        _isOtpCorrect = false;
      });
    }
    Get.snackbar(
      success ? 'Success' : 'Error',
      success
          ? 'OTP code has been resent to your email'
          : (_authController.errorMessage.value.isNotEmpty
              ? _authController.errorMessage.value
              : 'Failed to resend the code.'),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: success ? Colors.green[100] : Colors.red[100],
      colorText: success ? Colors.green[900] : Colors.red[900],
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text;
    if (!RegExp(r'^\d{6}$').hasMatch(otp) || _isVerifying) return;
    setState(() => _isVerifying = true);
    try {
      final success = await _authController.completeSignup(otp);
      if (!mounted) return;

      if (success) {
        setState(() {
          _isOtpValid = true;
          _isOtpCorrect = true;
        });

        // Verify token is available from auth controller
        final authToken = await _authController.getAuthToken();
        if (authToken == null || authToken.isEmpty) {
          // Token wasn't saved properly
          Get.snackbar(
            'Error',
            'Failed to save authentication token. Please try again.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red[100],
            colorText: Colors.red[900],
            margin: const EdgeInsets.all(16),
          );
          return;
        }

        // Show success message
        Get.snackbar(
          'Success',
          'Account created successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[900],
          margin: const EdgeInsets.all(16),
        );

        // Wait a moment to show the green borders before navigating
        Future.delayed(const Duration(milliseconds: 1000), () {
          // Navigate to success screen or home screen with token
          Get.offAllNamed('/academic-details', arguments: {'token': authToken});
        });
      } else {
        setState(() {
          _isOtpValid = false;
          _isOtpCorrect = false;
        });

        final serverError = _authController.errorMessage.value;
        final errorText =
            serverError.isNotEmpty ? serverError : 'Could not verify the code.';
        final message = "$errorText\nTap 'Resend code' to get a new code.";

        Get.snackbar(
          'Error',
          message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900],
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('OTP verification failed: $error\n$stackTrace');
      if (mounted) {
        setState(() => _isOtpValid = false);
        Get.snackbar(
          'Error',
          "${_authController.errorMessage.value.isNotEmpty ? _authController.errorMessage.value : error}\nTap 'Resend code' to get a new code.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900],
          margin: const EdgeInsets.all(16),
        );
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

                // Header with back button and logo
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Get.back(),
                    ),
                    const Spacer(),
                    Text(
                      'QOLLEDGE',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        fontSize: 20,
                      ),
                    ),
                    const Spacer(),
                    // Empty space to balance the back button
                    const SizedBox(width: 48),
                  ],
                ),

                const SizedBox(height: 40),

                // Title
                Text(
                  'Enter the code',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 24,
                    color: const Color(0xFF333333),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16.0),

                // Email info
                Text(
                  'A code was sent to ${_email ?? "your email"}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                    color: const Color(0xFF4A4A4A),
                  ),
                  textAlign: TextAlign.center,
                ),
                // Email info
                Text(
                  'Check your spam mail just also',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: const Color(0xFF5796FF),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 48.0),

                // OTP Input Fields
                Center(
                  child: SizedBox(
                    width: 312,
                    height: 60,
                    child: Stack(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (index) {
                            final code = _otpController.text;
                            final hasDigit = index < code.length;
                            final isActive = index == code.length.clamp(0, 5);
                            return Container(
                              width: 46,
                              height: 60,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color:
                                      !_isOtpValid
                                          ? const Color.fromARGB(
                                            255,
                                            245,
                                            117,
                                            117,
                                          )
                                          : _isOtpCorrect
                                          ? const Color(0xFF57C696)
                                          : isActive
                                          ? const Color(0xFF5796FF)
                                          : const Color(0xFFE8E8E8),
                                  width:
                                      isActive || !_isOtpValid || _isOtpCorrect
                                          ? 2
                                          : 1,
                                ),
                              ),
                              child: Text(
                                hasDigit ? code[index] : '',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                  fontFamily: GoogleFonts.inter().fontFamily,
                                ),
                              ),
                            );
                          }),
                        ),
                        TextField(
                          controller: _otpController,
                          focusNode: _otpFocusNode,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          maxLength: 6,
                          style: const TextStyle(color: Colors.transparent),
                          cursorColor: Colors.transparent,
                          decoration: const InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          onTap: () {
                            final end = _otpController.text.length;
                            _otpController.selection = TextSelection.collapsed(
                              offset: end,
                            );
                          },
                          onChanged: (value) {
                            setState(() {
                              _isOtpValid = true;
                              _isOtpCorrect = false;
                            });
                            if (value.length == 6) _verifyOtp();
                          },
                          onSubmitted: (_) => _verifyOtp(),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                Text(
                  'Code is valid for 1 hour.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),

                const SizedBox(height: 32.0),

                // Resend remains available; only the in-flight request disables it.
                Obx(
                  () => GestureDetector(
                    onTap:
                        _authController.isResendingOtp.value
                            ? null
                            : _resendCode,
                    child:
                        _authController.isResendingOtp.value
                            ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: const Color(0xFF5796FF),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Resending...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF5796FF),
                                    fontFamily: GoogleFonts.inter().fontFamily,
                                  ),
                                ),
                              ],
                            )
                            : Text(
                              'Resend code',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF5796FF),
                                fontFamily: GoogleFonts.inter().fontFamily,
                              ),
                            ),
                  ),
                ),

                const SizedBox(height: 40.0),

                // Verify Button
                Obx(
                  () => ElevatedButton(
                    onPressed:
                        _authController.isCompletingSignup.value ||
                                _isVerifying ||
                                _otpController.text.length != 6
                            ? null
                            : _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5796FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child:
                        _authController.isCompletingSignup.value
                            ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : Text(
                              'Verify',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                fontFamily: GoogleFonts.inter().fontFamily,
                              ),
                            ),
                  ),
                ),

                const SizedBox(height: 20.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
