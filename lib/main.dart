import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/build_variants/app_environment_enum.dart';
import 'package:nudge/core/config/app_config.dart';
import 'package:nudge/core/config/supabase_config.dart';
import 'package:nudge/features/app/app_entry_point.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Supabase with error handling
    await SupabaseConfig.initialize();
    
    // Initialize AuthController as permanent
    Get.put(AuthController(), permanent: true);
    
    const buildVariant = AppConfiguration(
      baseUrl: "https://api.example.com",
      appEnvironment: AppEnvironment.production,
    );

    AppEntryPoint(buildVariant);
  } catch (e) {
    print('Error initializing app: $e');
    // Show error screen or retry
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text('Failed to initialize app'),
              Text('Error: $e'),
            ],
          ),
        ),
      ),
    ));
  }
}
