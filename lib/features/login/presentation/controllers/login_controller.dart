import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/routes/app_routes.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nudge/features/login/data/source/login_remote_source.dart';

class LoginController extends GetxController {
  final LoginRemoteSource remoteSource;
  final AuthController authController = Get.find<AuthController>();

  LoginController({required this.remoteSource});

  // Form key

  // Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Focus nodes
  final emailFocusNode = FocusNode();
  final passwordFocusNode = FocusNode();

  // Reactive UI states
  final showEmailPrefixIcon = true.obs;
  final showPassword = true.obs;
  final showPasswordPrefixIcon = true.obs;
  final showPasswordSuffixIcon = false.obs;

  // Toggle password visibility
  void togglePasswordVisibility() {
    showPassword.value = !showPassword.value;
  }

  // Update visibility of email prefix icon
  void _updateEmailPrefixIconVisibility() {
    showEmailPrefixIcon.value =
        !emailFocusNode.hasFocus && emailController.text.isEmpty;
  }

  // Update visibility of password prefix and suffix icons
  void _updatePasswordIconVisibility() {
    showPasswordPrefixIcon.value =
        !passwordFocusNode.hasFocus && passwordController.text.isEmpty;

    showPasswordSuffixIcon.value = passwordController.text.isNotEmpty;
  }

  @override
  void onInit() {
    super.onInit();

    // Add listeners
    emailFocusNode.addListener(_updateEmailPrefixIconVisibility);
    emailController.addListener(_updateEmailPrefixIconVisibility);

    passwordFocusNode.addListener(_updatePasswordIconVisibility);
    passwordController.addListener(_updatePasswordIconVisibility);
  }

  // Login method using Supabase
  Future<void> login() async {
    // Validate fields
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    
    print('Login attempt - Email: $email, Password length: ${password.length}'); // للتصحيح
    
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill in all fields',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Validate email format
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      Get.snackbar(
        'Error',
        'Please enter a valid email address',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final success = await authController.signIn(
      email: email.toLowerCase(),
      password: password,
    );

    if (success) {
      // Clear fields for security
      emailController.clear();
      passwordController.clear();
      
      // Show success message
      Get.snackbar(
        'Welcome Back!',
        'Login successful',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
      );

      // Wait a bit to show the message
      await Future.delayed(const Duration(milliseconds: 500));

      // Navigate to home (Dashboard with bottom navigation)
      Get.offAllNamed(AppRoutes.bottomNav);
    } else {
      Get.snackbar(
        'Login Failed',
        authController.errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  void onClose() {
    // emailFocusNode.dispose();
    // passwordFocusNode.dispose();
    super.onClose();
  }
}
