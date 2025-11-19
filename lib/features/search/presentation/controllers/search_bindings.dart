import 'package:get/get.dart';
import 'package:nudge/features/search/data/source/search_remote_source.dart';
import 'package:nudge/features/search/presentation/controllers/search_controller.dart';
import 'package:nudge/features/connect_request/data/services/supabase_connection_service.dart';

class SearchBindings extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut(() => SearchRemoteSource(Get.find()))
      ..lazyPut(() => SupabaseConnectionService())
      ..put(SearchController(
        remoteSource: Get.find<SearchRemoteSource>(),
        connectionService: Get.find<SupabaseConnectionService>(),
      ));
  }
}

class SearchInitializer {
  static void initialize() {
    Get
      ..lazyPut(() => SearchRemoteSource(Get.find()))
      ..lazyPut(() => SupabaseConnectionService())
      ..put(SearchController(
        remoteSource: Get.find<SearchRemoteSource>(),
        connectionService: Get.find<SupabaseConnectionService>(),
      ));
  }

  static void destroy() {
    Get
      ..delete<SearchRemoteSource>()
      ..delete<SupabaseConnectionService>()
      ..delete<SearchController>();
  }
}
