import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nudge/features/connect_request/data/services/supabase_connection_service.dart';
import 'package:nudge/features/profile/data/model/profile_response.dart';
import 'package:nudge/features/profile/data/source/profile_remote_source.dart';
import 'package:nudge/features/profile/data/services/profile_service.dart';
import 'package:nudge/features/home/data/services/events_service.dart' as EventsServiceLib;
import 'package:nudge/gen/assets.gen.dart';

class ProfileController extends GetxController {
  ProfileController({required this.remoteSource, required this.connectionService});

  final ProfileRemoteSource remoteSource;
  final SupabaseConnectionService connectionService;
  final ProfileService _profileService = ProfileService();
  final AuthController _authController = Get.find<AuthController>();

  // Profile data
  final Rx<Map<String, dynamic>?> profileData = Rx<Map<String, dynamic>?>(null);
  final RxBool isLoadingProfile = false.obs;
  final RxBool isUploadingImage = false.obs;
  final ImagePicker _imagePicker = ImagePicker();

  // Rx list of events
  RxList<Event> events = <Event>[].obs;

  // Rx list of connections
  RxList<Connection> connections = <Connection>[].obs;
  final RxSet<int> sentRequests = <int>{}.obs;

  bool isRequestSent(int index) => sentRequests.contains(index);

  final RxInt connectionsCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserProfile();
    loadEvents();
    loadConnections();
    _watchConnectionsCount();
  }

  void _watchConnectionsCount() {
    connectionsStream.listen((connections) {
      connectionsCount.value = connections.length;
    });
  }

  // Load user profile from Supabase
  Future<void> loadUserProfile() async {
    try {
      isLoadingProfile.value = true;
      final profile = await _profileService.getCurrentUserProfile();
      if (profile != null) {
        profileData.value = profile;
      }
    } catch (e) {
      print('Error loading profile: $e');
    } finally {
      isLoadingProfile.value = false;
    }
  }

  // Update user profile
  Future<bool> updateUserProfile(Map<String, dynamic> data) async {
    try {
      final success = await _profileService.updateProfile(data);
      if (success) {
        await loadUserProfile(); // Reload profile
      }
      return success;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  // Get profile field
  String getProfileField(String field, {String defaultValue = ''}) {
    return profileData.value?[field]?.toString() ?? defaultValue;
  }

  // Pick image from gallery
  Future<void> pickAndUploadProfileImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) {
        print('No image selected');
        return;
      }

      print('Image selected: ${pickedFile.path}');
      isUploadingImage.value = true;

      final userId = _authController.currentUser?.id;
      if (userId == null) {
        print('Error: User not authenticated');
        Get.snackbar(
          'Error',
          'User not authenticated. Please login again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        isUploadingImage.value = false;
        return;
      }

      print('Uploading image for user: $userId');
      
      final imageUrl = await _profileService.uploadProfileImage(
        pickedFile.path,
        userId,
      );

      if (imageUrl != null && imageUrl.isNotEmpty) {
        print('Image uploaded successfully: $imageUrl');
        await loadUserProfile(); // Reload profile to get updated image
        Get.snackbar(
          'Success',
          'Profile image updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        print('Upload failed: imageUrl is null or empty');
        Get.snackbar(
          'Error',
          'Failed to upload image. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      print('Error picking/uploading image: $e');
      
      String errorMessage = 'Failed to update profile image';
      
      // Check for specific errors
      if (e.toString().contains('avatars') || e.toString().contains('bucket')) {
        errorMessage = 'Storage bucket not configured. Please create "avatars" bucket in Supabase.';
      } else if (e.toString().contains('permission') || e.toString().contains('denied')) {
        errorMessage = 'Permission denied. Please check storage settings.';
      } else if (e.toString().contains('File does not exist')) {
        errorMessage = 'Selected file not found. Please try again.';
      } else if (e.toString().contains('profile table') || e.toString().contains('database schema')) {
        errorMessage = 'Database not configured. Please add profile_image column to profiles table.';
      } else if (e.toString().contains('update')) {
        errorMessage = 'Failed to save image URL. Please check database permissions.';
      }
      
      Get.snackbar(
        'Error',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isUploadingImage.value = false;
    }
  }

  void toggleRequestSent(int index) {
    if (sentRequests.contains(index)) {
      sentRequests.remove(index);
    } else {
      sentRequests.add(index);
    }
  }

  Future<void> loadEvents() async {
    try {
      // Import the EventsService
      final eventsService = EventsServiceLib.EventsService();
      
      // Get events from backend
      final eventModels = await eventsService.getAllEvents();
      
      // Convert to legacy Event format for compatibility
      events.value = eventModels
          .map((eventModel) => _convertToEvent(eventModel))
          .take(10) // Limit to 10 events
          .toList();
      
      print('Loaded ${events.length} events from backend');
    } catch (e) {
      print('Error loading events: $e');
      // Fallback to dummy data if backend fails
      _loadDummyEvents();
    }
  }

  void _loadDummyEvents() {
    // Fallback dummy events with safe image paths
    events.value = [
      Event(
        title: 'Founder\'s Meetup: Connect with Entrepreneurs',
        imagePath: 'assets/images/event1.png',
        date: 'Wed, Apr 28',
        time: '5:30 PM',
        location: 'Rainbow Bay, GC, AUS',
      ),
      Event(
        title: 'Marketing Strategies Workshop',
        imagePath: 'assets/images/event2.png',
        date: 'Thu, Apr 29',
        time: '1:00 PM',
        location: 'Conference Center, Brisbane',
      ),
      Event(
        title: 'Tech Networking Night',
        imagePath: 'assets/images/upcoming_event_sample.png',
        date: 'Fri, Apr 30',
        time: '6:00 PM',
        location: 'Tech Hub, Sydney',
      ),
    ];
  }

  // Convert EventModel to legacy Event format for compatibility
  Event _convertToEvent(dynamic eventModel) {
    // Determine the best image path
    String imagePath = 'assets/images/event1.png'; // Default fallback
    
    if (eventModel.imageUrl != null && eventModel.imageUrl.isNotEmpty) {
      imagePath = eventModel.imageUrl;
    } else {
      // Use different default images for variety
      final defaultImages = [
        'assets/images/event1.png',
        'assets/images/event2.png',
        'assets/images/upcoming_event_sample.png',
      ];
      imagePath = defaultImages[eventModel.title.hashCode % defaultImages.length];
    }
    
    return Event(
      title: eventModel.title,
      imagePath: imagePath,
      date: _formatDate(eventModel.date),
      time: eventModel.time,
      location: eventModel.location,
      latitude: eventModel.latitude,
      longitude: eventModel.longitude,
    );
  }

  // Format date for display
  String _formatDate(DateTime date) {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    
    return '$weekday, $month ${date.day}';
  }

  Stream<List<Map<String, dynamic>>> get connectionsStream =>
      connectionService.watchAcceptedConnectionsWithProfiles();

  Future<void> removeConnection(String userId) async {
    try {
      print('Attempting to remove connection with user: $userId');
      await connectionService.removeConnection(userId);
      print('Connection removed successfully');
      Get.snackbar(
        'Success',
        'Connection removed successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
    } catch (e) {
      print('Error removing connection: $e');
      Get.snackbar(
        'Error',
        'Failed to remove connection: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
    }
  }

  void loadConnections() {
    connections.value = [
      Connection(
        id: '1',
        name: 'Alex Lee',
        imagePath: Assets.images.img1.path,
        location: 'Gold Coast, Australia',
      ),
      Connection(
        id: '2',
        name: 'Micheal Wells',
        imagePath: Assets.images.img2.path,
        location: 'Sydney, Australia',
      ),
      Connection(
        id: '3',
        name: 'Chris Mackay',
        imagePath: Assets.images.img3.path,
        location: 'Brisbane, Australia',
      ),
      Connection(
        id: '4',
        name: 'Danny Silbia',
        imagePath: Assets.images.img4.path,
        location: 'Gold Coast, Australia',
      ),
      Connection(
        id: '5',
        name: 'Mathew Nicks',
        imagePath: Assets.images.img5.path,
        location: 'Gold Coast, Australia',
      ),
      Connection(
        id: '6',
        name: 'Mark Campbell',
        imagePath: Assets.images.img6.path,
        location: 'Brisbane, Australia',
      ),
      Connection(
        id: '7',
        name: 'Tayla Jones',
        imagePath: Assets.images.img7.path,
        location: 'Brisbane, Australia',
      ),
      Connection(
        id: '8',
        name: 'John Kelly',
        imagePath: Assets.images.img8.path,
        location: 'Sydney, Australia',
      ),
      Connection(
        id: '9',
        name: 'Zane Williams',
        imagePath: Assets.images.img10.path,
        location: 'Brisbane, Australia',
      ),
      Connection(
        id: '10',
        name: 'Danny Silbia',
        imagePath: Assets.images.img4.path,
        location: 'Gold Coast, Australia',
      ),
      Connection(
        id: '11',
        name: 'Mathew Nicks',
        imagePath: Assets.images.img5.path,
        location: 'Gold Coast, Australia',
      ),
      Connection(
        id: '12',
        name: 'Mark Campbell',
        imagePath: Assets.images.img6.path,
        location: 'Brisbane, Australia',
      ),
      Connection(
        id: '13',
        name: 'Tayla Jones',
        imagePath: Assets.images.img7.path,
        location: 'Brisbane, Australia',
      ),
      Connection(
        id: '14',
        name: 'John Kelly',
        imagePath: Assets.images.img8.path,
        location: 'Sydney, Australia',
      ),
      Connection(
        id: '15',
        name: 'Zane Williams',
        imagePath: Assets.images.img10.path,
        location: 'Brisbane, Australia',
      ),
    ];
  }
}
