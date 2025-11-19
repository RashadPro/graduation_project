import 'package:get/get.dart';
import 'package:nudge/features/connect_request/data/services/supabase_connection_service.dart';
import 'package:nudge/features/user_profile/data/source/user_profile_remote_source.dart';
import 'package:nudge/features/user_profile/presentation/controllers/user_profile_controller.dart';

class UserProfileBindings extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut(() => UserProfileRemoteSource(Get.find()))
      ..lazyPut(() => SupabaseConnectionService())
      ..put(
        UserProfileController(
          remoteSource: Get.find<UserProfileRemoteSource>(),
          connectionService: Get.find<SupabaseConnectionService>(),
        ),
      );
  }
}

class UserProfileInitializer {
  static void initialize() {
    Get
      ..lazyPut(() => UserProfileRemoteSource(Get.find()))
      ..lazyPut(() => SupabaseConnectionService())
      ..put(
        UserProfileController(
          remoteSource: Get.find<UserProfileRemoteSource>(),
          connectionService: Get.find<SupabaseConnectionService>(),
        ),
      );
  }

  static void destroy() {
    Get
      ..delete<UserProfileRemoteSource>()
      ..delete<SupabaseConnectionService>()
      ..delete<UserProfileController>();
  }
}
