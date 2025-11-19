import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/home/data/source/home_remote_source.dart';
import 'package:nudge/features/connect_request/data/services/supabase_connection_service.dart';
import 'dart:async';

class HomeController extends GetxController {
  HomeController({required this.remoteSource, required this.connectionService});

  final HomeRemoteSource remoteSource;
  final SupabaseConnectionService connectionService;
  TextEditingController searchController = TextEditingController();
  TextEditingController searchSearchController = TextEditingController();
  TextEditingController chatSearchController = TextEditingController();
  TextEditingController mapSearchController = TextEditingController();

  final RxInt pendingRequestsCount = 0.obs;
  StreamSubscription<int>? _pendingSub;

  Stream<List<Map<String, dynamic>>> get pendingRequestsStream =>
      connectionService.watchPendingRequestsWithProfiles();

  final RxList<Map<String, dynamic>> userSearchResults = <Map<String, dynamic>>[].obs;
  final RxBool isSearchingUsers = false.obs;

  void clearControllers() {
    searchController.clear();
    searchSearchController.clear();
    chatSearchController.clear();
    mapSearchController.clear();
    userSearchResults.clear();
  }

  Future<void> searchUsers(String query) async {
    if (query.trim().isEmpty) {
      userSearchResults.clear();
      return;
    }
    try {
      isSearchingUsers.value = true;
      final results = await connectionService.searchUsers(query);
      userSearchResults.value = results;
    } catch (e) {
      print('Error searching users: $e');
      userSearchResults.clear();
    } finally {
      isSearchingUsers.value = false;
    }
  }

  Future<void> sendConnectionRequest(String userId) async {
    try {
      await connectionService.sendRequest(receiverId: userId);
      Get.snackbar(
        'Request Sent',
        'Your connection request has been sent.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send request: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }
  
  @override
  void onInit() {
    super.onInit();
    _pendingSub = connectionService
        .watchPendingCount()
        .listen((count) => pendingRequestsCount.value = count);
  }

  @override
  void onClose() {
    _pendingSub?.cancel();
    super.onClose();
  }
  // final RxSet<int> sentRequests = <int>{}.obs;

  // bool isRequestSent(int index) => sentRequests.contains(index);

  // void toggleRequestSent(int index) {
  //   if (sentRequests.contains(index)) {
  //     sentRequests.remove(index);
  //   } else {
  //     sentRequests.add(index);
  //   }
  // }
}
