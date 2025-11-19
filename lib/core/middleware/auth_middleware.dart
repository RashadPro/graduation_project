import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/routes/app_routes.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();
    
    // If user is authenticated, redirect to home
    if (authController.isAuthenticated) {
      return const RouteSettings(name: AppRoutes.bottomNav);
    }
    
    return null;
  }
}

class HomeMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();
    
    // If user is not authenticated, redirect to login
    if (!authController.isAuthenticated) {
      return const RouteSettings(name: AppRoutes.loginPage);
    }
    
    return null;
  }
}
