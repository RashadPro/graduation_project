import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/profile/data/model/profile_response.dart';
import 'package:nudge/features/search/data/source/search_remote_source.dart';
import 'package:nudge/features/connect_request/data/services/supabase_connection_service.dart';

class SearchController extends GetxController {
  SearchController({required this.remoteSource, required this.connectionService});

  final SearchRemoteSource remoteSource;
  final SupabaseConnectionService connectionService;

  RxList<Event> events = <Event>[].obs;
  RxList<Map<String, dynamic>> searchResults = <Map<String, dynamic>>[].obs;
  RxBool isSearching = false.obs;

  @override
  void onInit() {
    super.onInit();
    favoriteEvents();
  }

  void favoriteEvents() {
    // Example: loading dummy events. You can replace this with an API call later.
    events.value = [
      Event(
        title: 'Founder’s Meetup: Connect with Entrepreneurs',
        imagePath: Assets.images.event1.path,
        date: 'Wed ,Apr 28',
        time: '5:30 PM',
        location: 'Rainbow Bay, GC, AUS',
      ),
      Event(
        title: 'Marketing Strategies Workshop',
        imagePath: Assets.images.event2.path,
        date: 'Thu ,Apr 29',
        time: '1:00 PM',
        location: 'Conference Center,  Brisbane',
      ),
      Event(
        title: 'Founder’s Meetup: Connect with Entrepreneurs',
        imagePath: Assets.images.event1.path,
        date: 'Friday ,Apr 30',
        time: '10:00 AM',
        location: 'Rainbow Bay, GC, AUS',
      ),
      Event(
        title: 'Marketing Strategies Workshop',
        imagePath: Assets.images.event2.path,
        date: 'Saturday ,May 1',
        time: '3:30 PM',
        location: 'Conference Center,  Brisbane',
      ),
      Event(
        title: 'Founder’s Meetup: Connect with Entrepreneurs',
        imagePath: Assets.images.event1.path,
        date: 'Wed ,Apr 28',
        time: '5:30 PM',
        location: 'Rainbow Bay, GC, AUS',
      ),
      Event(
        title: 'Marketing Strategies Workshop',
        imagePath: Assets.images.event2.path,
        date: 'Thu ,Apr 29',
        time: '1:00 PM',
        location: 'Conference Center,  Brisbane',
      ),
      Event(
        title: 'Founder’s Meetup: Connect with Entrepreneurs',
        imagePath: Assets.images.event1.path,
        date: 'Friday ,Apr 30',
        time: '10:00 AM',
        location: 'Rainbow Bay, GC, AUS',
      ),
      Event(
        title: 'Marketing Strategies Workshop',
        imagePath: Assets.images.event2.path,
        date: 'Saturday ,May 1',
        time: '3:30 PM',
        location: 'Conference Center,  Brisbane',
      ),
    ];
  }

  Future<void> searchUsers(String query) async {
    if (query.trim().isEmpty) {
      searchResults.clear();
      return;
    }
    try {
      isSearching.value = true;
      final results = await connectionService.searchUsers(query);
      searchResults.value = results;
    } catch (e) {
      print('Error searching users: $e');
      searchResults.clear();
    } finally {
      isSearching.value = false;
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
}
