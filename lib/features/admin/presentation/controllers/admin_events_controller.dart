import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nudge/features/admin/data/models/event_model.dart';
import 'package:nudge/features/admin/data/services/admin_events_service.dart';

class AdminEventsController extends GetxController {
  final AdminEventsService _eventsService = AdminEventsService();
  final ImagePicker _imagePicker = ImagePicker();

  // Observable lists
  final RxList<EventModel> allEvents = <EventModel>[].obs;
  final RxList<EventModel> filteredEvents = <EventModel>[].obs;
  
  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isDeleting = false.obs;
  final RxBool isUploadingImage = false.obs;

  // Form controllers
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController timeController = TextEditingController();

  // Form data
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  final Rx<EventType> selectedEventType = EventType.general.obs;
  final RxString selectedImagePath = ''.obs;
  final RxString imageUrl = ''.obs;

  // Statistics
  final RxMap<String, dynamic> eventsStats = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadEvents();
    loadEventsStats();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    timeController.dispose();
    super.onClose();
  }

  // Load all events
  Future<void> loadEvents() async {
    try {
      isLoading.value = true;
      final events = await _eventsService.getAllEvents();
      allEvents.value = events;
      filteredEvents.value = events;
    } catch (e) {
      print('Error loading events: $e');
      Get.snackbar(
        'Error',
        'Failed to load events: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Load events statistics
  Future<void> loadEventsStats() async {
    try {
      final stats = await _eventsService.getEventsStats();
      eventsStats.value = stats;
    } catch (e) {
      print('Error loading events stats: $e');
    }
  }

  // Filter events by type
  void filterEventsByType(EventType? type) {
    if (type == null) {
      filteredEvents.value = allEvents;
    } else {
      filteredEvents.value = allEvents.where((event) => event.type == type).toList();
    }
  }

  // Search events
  void searchEvents(String query) {
    if (query.isEmpty) {
      filteredEvents.value = allEvents;
    } else {
      filteredEvents.value = allEvents.where((event) =>
          event.title.toLowerCase().contains(query.toLowerCase()) ||
          event.description.toLowerCase().contains(query.toLowerCase()) ||
          event.location.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
  }

  // Pick image from gallery
  Future<void> pickImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        selectedImagePath.value = pickedFile.path;
      }
    } catch (e) {
      print('Error picking image: $e');
      Get.snackbar(
        'Error',
        'Failed to pick image',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Create new event
  Future<void> createEvent() async {
    print('Creating event...');
    print('Title before validation: "${titleController.text}"');
    
    if (!_validateForm()) {
      print('Validation failed, stopping creation');
      return;
    }

    try {
      isCreating.value = true;
      print('Validation passed, creating event...');

      // Create event model
      final event = EventModel(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        location: locationController.text.trim(),
        date: selectedDate.value!,
        time: timeController.text.trim(),
        type: selectedEventType.value,
        imageUrl: '', // Will be updated after image upload
      );

      // Create event in database
      final createdEvent = await _eventsService.createEvent(event);

      // Upload image if selected
      if (selectedImagePath.value.isNotEmpty) {
        isUploadingImage.value = true;
        final uploadedImageUrl = await _eventsService.uploadEventImage(
          selectedImagePath.value,
          createdEvent.id!,
        );

        if (uploadedImageUrl != null) {
          // Update event with image URL
          final updatedEvent = createdEvent.copyWith(imageUrl: uploadedImageUrl);
          await _eventsService.updateEvent(createdEvent.id!, updatedEvent);
        }
        isUploadingImage.value = false;
      }

      // Refresh events list
      await loadEvents();
      await loadEventsStats();

      // Clear form
      _clearForm();

      Get.back(); // Close create event screen
      Get.snackbar(
        'Success',
        'Event created successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error creating event: $e');
      Get.snackbar(
        'Error',
        'Failed to create event: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isCreating.value = false;
      isUploadingImage.value = false;
    }
  }

  // Update event
  Future<void> updateEvent(EventModel event) async {
    if (!_validateForm()) return;

    try {
      isUpdating.value = true;

      final updatedEvent = event.copyWith(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        location: locationController.text.trim(),
        date: selectedDate.value!,
        time: timeController.text.trim(),
        type: selectedEventType.value,
      );

      await _eventsService.updateEvent(event.id!, updatedEvent);

      // Upload new image if selected
      if (selectedImagePath.value.isNotEmpty) {
        isUploadingImage.value = true;
        final uploadedImageUrl = await _eventsService.uploadEventImage(
          selectedImagePath.value,
          event.id!,
        );

        if (uploadedImageUrl != null) {
          final eventWithImage = updatedEvent.copyWith(imageUrl: uploadedImageUrl);
          await _eventsService.updateEvent(event.id!, eventWithImage);
        }
        isUploadingImage.value = false;
      }

      await loadEvents();
      await loadEventsStats();

      _clearForm();
      Get.back();
      Get.snackbar(
        'Success',
        'Event updated successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error updating event: $e');
      Get.snackbar(
        'Error',
        'Failed to update event: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isUpdating.value = false;
      isUploadingImage.value = false;
    }
  }

  // Delete event
  Future<void> deleteEvent(EventModel event) async {
    try {
      // Show confirmation dialog
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Delete Event'),
          content: Text('Are you sure you want to delete "${event.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      isDeleting.value = true;
      await _eventsService.deleteEvent(event.id!);
      await loadEvents();
      await loadEventsStats();

      Get.snackbar(
        'Success',
        'Event deleted successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error deleting event: $e');
      Get.snackbar(
        'Error',
        'Failed to delete event: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isDeleting.value = false;
    }
  }

  // Load event data for editing
  void loadEventForEditing(EventModel event) {
    titleController.text = event.title;
    descriptionController.text = event.description;
    locationController.text = event.location;
    timeController.text = event.time;
    selectedDate.value = event.date;
    selectedEventType.value = event.type;
    imageUrl.value = event.imageUrl;
    selectedImagePath.value = '';
  }

  // Validate form
  bool _validateForm() {
    print('Validating form...');
    print('Title: "${titleController.text}"');
    print('Description: "${descriptionController.text}"');
    print('Location: "${locationController.text}"');
    
    if (titleController.text.trim().isEmpty) {
      print('Title is empty!');
      Get.snackbar(
        'Error', 
        'Please enter event title',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }
    if (descriptionController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter event description');
      return false;
    }
    if (locationController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter event location');
      return false;
    }
    if (selectedDate.value == null) {
      Get.snackbar('Error', 'Please select event date');
      return false;
    }
    if (timeController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter event time');
      return false;
    }
    return true;
  }

  // Clear form
  void _clearForm() {
    titleController.clear();
    descriptionController.clear();
    locationController.clear();
    timeController.clear();
    selectedDate.value = null;
    selectedEventType.value = EventType.general;
    selectedImagePath.value = '';
    imageUrl.value = '';
  }
}
