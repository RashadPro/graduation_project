import 'package:get/get.dart';
import 'package:nudge/features/profile/data/source/profile_remote_source.dart';
import 'package:nudge/features/profile/presentation/controllers/profile_controller.dart';
import 'package:nudge/features/connect_request/data/services/supabase_connection_service.dart';

class ProfileBindings extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut(() => ProfileRemoteSource(Get.find()))
      ..lazyPut(() => SupabaseConnectionService())
      ..put(ProfileController(
        remoteSource: Get.find<ProfileRemoteSource>(),
        connectionService: Get.find<SupabaseConnectionService>(),
      ));
  }
}

class ProfileInitializer {
  static void initialize() {
    Get
      ..lazyPut(() => ProfileRemoteSource(Get.find()))
      ..lazyPut(() => SupabaseConnectionService())
      ..put(ProfileController(
        remoteSource: Get.find<ProfileRemoteSource>(),
        connectionService: Get.find<SupabaseConnectionService>(),
      ));
  }

  static void destroy() {
    Get
      ..delete<ProfileRemoteSource>()
      ..delete<SupabaseConnectionService>()
      ..delete<ProfileController>();
  }
}
