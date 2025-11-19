import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/core/routes/app_routes.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';

class AuthCheckerScreen extends StatefulWidget {
  const AuthCheckerScreen({super.key});

  @override
  State<AuthCheckerScreen> createState() => _AuthCheckerScreenState();
}

class _AuthCheckerScreenState extends State<AuthCheckerScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      // Ensure AuthController is available
      if (!Get.isRegistered<AuthController>()) {
        Get.put(AuthController());
      }
      
      final authController = Get.find<AuthController>();
      
      // Wait a bit for Supabase to initialize and check session
      await Future.delayed(const Duration(seconds: 2));
      
      // Check if user is authenticated
      final isAuth = authController.isAuthenticated;
      
      print('Auth Status: $isAuth'); // للتصحيح
      print('Current User: ${authController.currentUser?.email}'); // للتصحيح
      
      if (isAuth && authController.currentUser != null) {
        // User is logged in, go to home
        print('Navigating to Home'); // للتصحيح
        Get.offAllNamed(AppRoutes.bottomNav);
      } else {
        // User is not logged in, go to onboarding
        print('Navigating to Onboarding'); // للتصحيح
        Get.offAllNamed(AppRoutes.onboarding);
      }
    } catch (e) {
      print('Error checking auth: $e'); // للتصحيح
      // If error, go to onboarding
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryContainerColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Assets.images.logoSVG.svg(
              height: 137,
              width: 46,
            ),
            const SizedBox(height: 20),
            // App name
            SizedBox(
              height: 41,
              width: 126,
              child: Assets.images.nudgeTitleLogo.image(),
            ),
            const SizedBox(height: 40),
            // Loading indicator
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
            ),
          ],
        ),
      ),
    );
  }
}
