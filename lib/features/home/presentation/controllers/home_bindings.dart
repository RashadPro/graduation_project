import 'package:get/get.dart';
import 'package:nudge/features/home/data/source/home_remote_source.dart';
import 'package:nudge/features/home/presentation/controllers/home_controller.dart';
import 'package:nudge/features/profile/data/source/profile_remote_source.dart';
import 'package:nudge/features/profile/presentation/controllers/profile_controller.dart';
import 'package:nudge/features/connect_request/data/services/supabase_connection_service.dart';

class HomeBindings extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut(() => HomeRemoteSource(Get.find()))
      ..lazyPut(() => ProfileRemoteSource(Get.find()))
      ..lazyPut(() => SupabaseConnectionService())
      ..put(HomeController(
        remoteSource: Get.find<HomeRemoteSource>(),
        connectionService: Get.find<SupabaseConnectionService>(),
      ))
      ..put(ProfileController(
        remoteSource: Get.find<ProfileRemoteSource>(),
        connectionService: Get.find<SupabaseConnectionService>(),
      ));
  }
}

class HomeInitializer {
  static void initialize() {
    Get
      ..lazyPut(() => HomeRemoteSource(Get.find()))
      ..lazyPut(() => ProfileRemoteSource(Get.find()))
      ..lazyPut(() => SupabaseConnectionService())
      ..put(HomeController(
        remoteSource: Get.find<HomeRemoteSource>(),
        connectionService: Get.find<SupabaseConnectionService>(),
      ))
      ..put(ProfileController(
        remoteSource: Get.find<ProfileRemoteSource>(),
        connectionService: Get.find<SupabaseConnectionService>(),
      ));
  }

  static void destroy() {
    Get
      ..delete<HomeRemoteSource>()
      ..delete<HomeController>()
      ..delete<SupabaseConnectionService>()
      ..delete<ProfileRemoteSource>()
      ..delete<ProfileController>();
  }
}
