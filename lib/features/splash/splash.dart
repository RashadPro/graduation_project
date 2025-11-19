import 'package:flutter_svg/flutter_svg.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/core/preferences/preferences.dart';
import 'package:nudge/core/preferences/shared_pref.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nudge/features/dashboard/presentation/controllers/dashboard_bindings.dart';
import 'package:nudge/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:nudge/features/login/presentation/controllers/login_bindings.dart';
import 'package:nudge/features/login/presentation/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    try {
      // Wait for a shorter time
      await Future.delayed(Duration(milliseconds: 1500));

      final authController = Get.find<AuthController>();

      print('=== AUTH STATUS CHECK ==='); // للتصحيح
      print('Is Authenticated: ${authController.isAuthenticated}'); // للتصحيح
      print('Current User: ${authController.currentUser?.email}'); // للتصحيح
      print('Current Session: ${authController.currentUser != null ? "Active" : "None"}'); // للتصحيح

      // Force refresh auth status
      await Future.delayed(Duration(milliseconds: 500));
      
      // Check if user is authenticated with additional validation
      final isReallyAuthenticated = authController.isAuthenticated && 
                                   authController.currentUser != null;

      if (isReallyAuthenticated) {
        // User is logged in, go directly to dashboard
        print('✅ User is authenticated, going to dashboard'); // للتصحيح
        
        // Use Get.offAll to clear all previous routes
        Get.offAll(() => DashboardScreen(), binding: DashboardBindings());
        return;
      }

      print('❌ User is NOT authenticated'); // للتصحيح

      // User is not logged in, check if they've seen explainer
      final prefs = await SharedPreferences.getInstance();
      final appPrefs = AppSharedPref(prefs);
      final hasSeen = await appPrefs.getString(PreferenceKeys.hasSeenExplainer);

      print('Has seen explainer: $hasSeen'); // للتصحيح

      // If hasSeen is null or not 'true', show explainer
      // If hasSeen is 'true', go to login
      if (hasSeen == 'true') {
        print('➡️ Going to login page'); // للتصحيح
        Get.offAll(() => LoginScreen(), binding: LoginBindings());
      } else {
        print('➡️ Going to explainer screen'); // للتصحيح
        Get.offAllNamed(AppRoutes.explainerScreen);
      }
    } catch (e) {
      print('❌ Error in splash navigation: $e'); // للتصحيح
      // If error, go to explainer as fallback
      Get.offAllNamed(AppRoutes.explainerScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.02, 0.2, 0.5, 0.9],
            colors: [
              Color(0xFFFBF5FD),
              Color(0xFFCAB9E1),
              Color(0xFF724DAE),
              Color(0xFF09012F),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                Assets.images.mainLogo.path,
                height: 179,
                width: 60,
              ),
              VerticalSpacing(30),
              Text(
                'NUDGE',
                style: context.text.titleLarge!.copyWith(
                  color: AppColors.white,
                  fontSize: 60,
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.offNamed(AppRoutes.loginPage);
                },
                child: Text('Skip'),
              ),
              SizedBox(height: 20),
              // زر تسجيل خروج للتصحيح
              TextButton(
                onPressed: () async {
                  final authController = Get.find<AuthController>();
                  await authController.forceSignOut();
                  
                  // Clear shared preferences as well
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear();
                  
                  print('🔄 All data cleared, restarting app...'); // للتصحيح
                  Get.offAllNamed(AppRoutes.explainerScreen);
                },
                child: Text(
                  'Force Reset (Debug)',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
