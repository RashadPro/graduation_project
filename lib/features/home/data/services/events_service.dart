import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nudge/core/config/supabase_config.dart';
import 'package:nudge/features/admin/data/models/event_model.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';

class EventsService {
  final SupabaseClient _client = SupabaseConfig.client;

  // Get all events
  Future<List<EventModel>> getAllEvents() async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        print('Session expired, returning empty list');
        return [];
      }

      final response = await _client
          .from('events')
          .select()
          .gte('date', DateTime.now().toIso8601String()) // Only future events
          .order('date', ascending: true);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching events: $e');
      return [];
    }
  }

  // Get events by type
  Future<List<EventModel>> getEventsByType(EventType type) async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        print('Session expired, returning empty list');
        return [];
      }

      final response = await _client
          .from('events')
          .select()
          .eq('type', type.name)
          .gte('date', DateTime.now().toIso8601String()) // Only future events
          .order('date', ascending: true);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching events by type: $e');
      return [];
    }
  }

  // Get upcoming events (next 7 days)
  Future<List<EventModel>> getUpcomingEvents() async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        print('Session expired, returning empty list');
        return [];
      }

      final now = DateTime.now();
      final nextWeek = now.add(const Duration(days: 7));

      final response = await _client
          .from('events')
          .select()
          .gte('date', now.toIso8601String())
          .lte('date', nextWeek.toIso8601String())
          .order('date', ascending: true);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching upcoming events: $e');
      return [];
    }
  }

  // Get events around user (Events Around You type)
  Future<List<EventModel>> getEventsAroundYou() async {
    try {
      // Ensure valid session
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      if (!isValidSession) {
        print('Session expired, returning empty list');
        return [];
      }

      final response = await _client
          .from('events')
          .select()
          .eq('type', EventType.eventsAroundYou.name)
          .gte('date', DateTime.now().toIso8601String()) // Only future events
          .order('date', ascending: true);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching events around you: $e');
      return [];
    }
  }

  // Watch events stream
  Stream<List<EventModel>> watchEvents() {
    return _client
        .from('events')
        .stream(primaryKey: ['id'])
        .map((data) => (data as List)
            .map((json) => EventModel.fromJson(json))
            .where((event) => event.date.isAfter(DateTime.now()))
            .toList()
            ..sort((a, b) => a.date.compareTo(b.date)));
  }

  // Watch events by type stream
  Stream<List<EventModel>> watchEventsByType(EventType type) {
    return _client
        .from('events')
        .stream(primaryKey: ['id'])
        .map((data) => (data as List)
            .map((json) => EventModel.fromJson(json))
            .where((event) => 
                event.type == type && 
                event.date.isAfter(DateTime.now()))
            .toList()
            ..sort((a, b) => a.date.compareTo(b.date)));
  }

  // Convert EventModel to legacy Event format for compatibility
  Event convertToLegacyEvent(EventModel eventModel) {
    return Event(
      title: eventModel.title,
      imagePath: eventModel.imageUrl.isNotEmpty 
          ? eventModel.imageUrl 
          : 'assets/images/event1.png', // Fallback image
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
}

// Legacy Event class for backward compatibility
class Event {
  final String date;
  final String time;
  final String title;
  final String location;
  final String imagePath;
  final double? latitude;
  final double? longitude;

  Event({
    required this.date,
    required this.time,
    required this.title,
    required this.location,
    required this.imagePath,
    this.latitude,
    this.longitude,
  });
}
