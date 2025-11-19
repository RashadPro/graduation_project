import 'package:get/get.dart';
import 'package:nudge/features/connect_request/data/services/supabase_connection_service.dart';
import 'package:nudge/features/user_profile/data/source/user_profile_remote_source.dart';

class UserProfileController extends GetxController {
  UserProfileController({
    required this.remoteSource,
    required this.connectionService,
  });

  final UserProfileRemoteSource remoteSource;
  final SupabaseConnectionService connectionService;

  final Rx<String?> connectionStatus = Rx<String?>(null);
  final RxBool isLoading = false.obs;
  final Rx<Map<String, dynamic>?> userProfile = Rx<Map<String, dynamic>?>(null);

  Future<void> checkConnectionStatus(String userId) async {
    try {
      isLoading.value = true;
      final status = await connectionService.getConnectionStatus(userId);
      connectionStatus.value = status;
    } catch (e) {
      print('Error checking connection status: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeConnection(String userId) async {
    try {
      isLoading.value = true;
      await connectionService.removeConnection(userId);
      connectionStatus.value = null;
      Get.snackbar(
        'Success',
        'Connection removed successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to remove connection: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendConnectionRequest(String userId) async {
    try {
      isLoading.value = true;
      await connectionService.sendRequest(receiverId: userId);
      connectionStatus.value = 'pending';
      Get.snackbar(
        'Success',
        'Connection request sent',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send connection request: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadUserProfile(String userId) async {
    try {
      isLoading.value = true;
      final profile = await remoteSource.getUserProfile(userId);
      userProfile.value = profile;
    } catch (e) {
      print('Error loading user profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String getProfileField(String field, {String defaultValue = ''}) {
    return userProfile.value?[field]?.toString() ?? defaultValue;
  }
}
