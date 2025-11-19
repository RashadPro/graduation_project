import 'dart:io';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nudge/core/config/supabase_config.dart';
import 'package:nudge/features/admin/data/models/event_model.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';

class AdminEventsService {
  final SupabaseClient _client = SupabaseConfig.client;

  // Get all events
  Future<List<EventModel>> getAllEvents() async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        throw Exception('Session expired. Please login again.');
      }

      final response = await _client
          .from('events')
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching events: $e');
      rethrow;
    }
  }

  // Get events by type
  Future<List<EventModel>> getEventsByType(EventType type) async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        throw Exception('Session expired. Please login again.');
      }

      final response = await _client
          .from('events')
          .select()
          .eq('type', type.name)
          .order('date', ascending: true);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching events by type: $e');
      rethrow;
    }
  }

  // Create new event
  Future<EventModel> createEvent(EventModel event) async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        throw Exception('Session expired. Please login again.');
      }

      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final eventData = event.toJson();
      // Remove id from eventData to let database generate it
      eventData.remove('id');
      eventData['created_by'] = user.id;
      eventData['created_at'] = DateTime.now().toIso8601String();
      eventData['updated_at'] = DateTime.now().toIso8601String();
      
      print('Event data being sent: $eventData');

      final response = await _client
          .from('events')
          .insert(eventData)
          .select()
          .single();

      return EventModel.fromJson(response);
    } catch (e) {
      print('Error creating event: $e');
      if (e.toString().contains('InvalidJWTToken') || 
          e.toString().contains('Token has expired')) {
        throw Exception('Session expired. Please login again.');
      }
      rethrow;
    }
  }

  // Update event
  Future<EventModel> updateEvent(String eventId, EventModel event) async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        throw Exception('Session expired. Please login again.');
      }

      final eventData = event.toJson();
      eventData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('events')
          .update(eventData)
          .eq('id', eventId)
          .select()
          .single();

      return EventModel.fromJson(response);
    } catch (e) {
      print('Error updating event: $e');
      if (e.toString().contains('InvalidJWTToken') || 
          e.toString().contains('Token has expired')) {
        throw Exception('Session expired. Please login again.');
      }
      rethrow;
    }
  }

  // Delete event
  Future<void> deleteEvent(String eventId) async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        throw Exception('Session expired. Please login again.');
      }

      await _client
          .from('events')
          .delete()
          .eq('id', eventId);
    } catch (e) {
      print('Error deleting event: $e');
      if (e.toString().contains('InvalidJWTToken') || 
          e.toString().contains('Token has expired')) {
        throw Exception('Session expired. Please login again.');
      }
      rethrow;
    }
  }

  // Get events statistics
  Future<Map<String, dynamic>> getEventsStats() async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        throw Exception('Session expired. Please login again.');
      }

      final response = await _client
          .from('events')
          .select('type');

      final events = response as List;
      final stats = <String, int>{};
      
      for (final event in events) {
        final type = event['type'] as String;
        stats[type] = (stats[type] ?? 0) + 1;
      }

      return {
        'total': events.length,
        'by_type': stats,
        'events_around_you': stats['eventsAroundYou'] ?? 0,
        'networking': stats['networking'] ?? 0,
        'workshops': stats['workshop'] ?? 0,
        'meetups': stats['meetup'] ?? 0,
      };
    } catch (e) {
      print('Error fetching events stats: $e');
      return {
        'total': 0,
        'by_type': <String, int>{},
        'events_around_you': 0,
        'networking': 0,
        'workshops': 0,
        'meetups': 0,
      };
    }
  }

  // Watch events stream
  Stream<List<EventModel>> watchEvents() {
    return _client
        .from('events')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => (data as List)
            .map((json) => EventModel.fromJson(json))
            .toList());
  }

  // Upload event image
  Future<String?> uploadEventImage(String imagePath, String eventId) async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        throw Exception('Session expired. Please login again.');
      }

      final fileName = 'event_${eventId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      await _client.storage
          .from('event-images')
          .upload(fileName, File(imagePath));

      final imageUrl = _client.storage
          .from('event-images')
          .getPublicUrl(fileName);

      return imageUrl;
    } catch (e) {
      print('Error uploading event image: $e');
      return null;
    }
  }
}
