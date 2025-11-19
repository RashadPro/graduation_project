import 'dart:async';

import 'package:get/get.dart';
import 'package:nudge/core/config/supabase_config.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ConnectionRow {
  final String id;
  final String requesterId;
  final String receiverId;
  final String status; // pending, accepted, rejected
  final DateTime createdAt;

  ConnectionRow({
    required this.id,
    required this.requesterId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
  });

  factory ConnectionRow.fromMap(Map<String, dynamic> map) {
    return ConnectionRow(
      id: map['id'] as String,
      requesterId: map['requester_id'] as String,
      receiverId: map['receiver_id'] as String,
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class SupabaseConnectionService {
  SupabaseClient get _client => SupabaseConfig.client;

  Future<void> sendRequest({required String receiverId}) async {
    // Check session validity first
    final authController = Get.find<AuthController>();
    final isValidSession = await authController.ensureValidSession();
    if (!isValidSession) {
      throw StateError('Session expired. Please login again.');
    }

    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Not authenticated');
    if (user.id == receiverId) throw StateError('Cannot connect to self');

    try {
      // Check if request already exists (in either direction)
      final existing = await _client
          .from('connections')
          .select()
          .or('and(requester_id.eq.${user.id},receiver_id.eq.$receiverId),and(requester_id.eq.$receiverId,receiver_id.eq.${user.id})')
          .maybeSingle();

      if (existing != null) {
        final status = existing['status'];
        if (status == 'pending') {
          throw StateError('Connection request already sent');
        } else if (status == 'accepted') {
          throw StateError('Already connected');
        } else if (status == 'rejected') {
          throw StateError('Connection request was rejected');
        }
      }

      await _client.from('connections').insert({
        'requester_id': user.id,
        'receiver_id': receiverId,
        'status': 'pending',
      });
    } catch (e) {
      if (e.toString().contains('InvalidJWTToken') || 
          e.toString().contains('Token has expired')) {
        throw StateError('Session expired. Please login again.');
      }
      rethrow;
    }
  }

  Stream<int> watchPendingCount() {
    final user = _client.auth.currentUser;
    if (user == null) return const Stream<int>.empty();
    return _client
        .from('connections')
        .stream(primaryKey: ['id'])
        .map((rows) => rows.where((r) =>
            r['receiver_id'] == user.id && r['status'] == 'pending').length);
  }

  Stream<List<Map<String, dynamic>>> watchPendingRequestsWithProfiles() async* {
    final user = _client.auth.currentUser;
    if (user == null) {
      yield [];
      return;
    }
    await for (final rows in _client
        .from('connections')
        .stream(primaryKey: ['id'])
        .map((r) => r
            .where((x) => x['receiver_id'] == user.id && x['status'] == 'pending')
            .toList())) {
      if (rows.isEmpty) {
        yield [];
        continue;
      }
      final requesterIds = rows.map((r) => r['requester_id'] as String).toSet().toList();
      final profiles = await _client
          .from('profiles')
          .select('id, first_name, last_name, email, profile_image')
          .inFilter('id', requesterIds);
      final profMap = {for (final p in profiles) p['id'] as String: p};
      yield rows.map((r) {
        final profile = profMap[r['requester_id']] ?? {};
        return {
          'id': r['id'],
          'requester_id': r['requester_id'],
          'receiver_id': r['receiver_id'],
          'status': r['status'],
          'created_at': r['created_at'],
          'profile': profile,
        };
      }).toList();
    }
  }

  Future<void> acceptRequest(String requestId) async {
    await _client
        .from('connections')
        .update({'status': 'accepted'})
        .eq('id', requestId);
  }

  Future<void> rejectRequest(String requestId) async {
    await _client
        .from('connections')
        .update({'status': 'rejected'})
        .eq('id', requestId);
  }

  // Search users by name or email
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    if (query.trim().isEmpty) return [];
    final q = query.trim().toLowerCase();
    final rows = await _client
        .from('user_directory_v')
        .select()
        .or('full_name.ilike.%$q%,email.ilike.%$q%')
        .limit(50);
    return (rows as List).cast<Map<String, dynamic>>();
  }

  // Watch accepted connections with profile data
  Stream<List<Map<String, dynamic>>> watchAcceptedConnectionsWithProfiles() async* {
    final user = _client.auth.currentUser;
    if (user == null) {
      print('Stream: No authenticated user');
      yield [];
      return;
    }
    
    print('Stream: Starting to watch connections for user ${user.id}');
    
    try {
      // Check session validity before starting stream
      final authController = Get.find<AuthController>();
      final isValidSession = await authController.ensureValidSession();
      
      if (!isValidSession) {
        print('❌ Stream: Invalid session, stopping stream');
        yield [];
        return;
      }

      await for (final rows in _client
          .from('connections')
          .stream(primaryKey: ['id'])
          .handleError((error) {
            print('❌ Stream error: $error');
            if (error.toString().contains('InvalidJWTToken') || 
                error.toString().contains('Token has expired')) {
              print('🔄 JWT Token expired, attempting to refresh session');
              // The stream will be restarted by the controller
              throw error;
            }
          })
          .map((r) => r
              .where((x) =>
                  x['status'] == 'accepted' &&
                  (x['receiver_id'] == user.id || x['requester_id'] == user.id))
              .toList())) {
        
        print('Stream: Received ${rows.length} connections');
        final otherIds = rows
            .map((r) => r['requester_id'] == user.id
                ? r['receiver_id']
                : r['requester_id'])
            .cast<String>()
            .toSet()
            .toList();
        
        if (otherIds.isEmpty) {
          print('Stream: No connections, yielding empty list');
          yield [];
          continue;
        }
        
        try {
          final profiles = await _client
              .from('profiles')
              .select('id, first_name, last_name, email, profile_image')
              .inFilter('id', otherIds);
          
          final profMap = {
            for (final p in profiles) p['id'] as String: p
          };
          
          final result = rows.map((r) {
            final otherId = r['requester_id'] == user.id
                ? r['receiver_id']
                : r['requester_id'];
            return {
              'connection_id': r['id'],
              'other_user_id': otherId,
              'profile': profMap[otherId],
              'created_at': r['created_at'],
            };
          }).toList();
          
          print('Stream: Yielding ${result.length} connections with profiles');
          yield result;
        } catch (e) {
          print('❌ Error fetching profiles: $e');
          yield [];
        }
      }
    } catch (e) {
      print('❌ Stream error: $e');
      if (e.toString().contains('InvalidJWTToken') || 
          e.toString().contains('Token has expired')) {
        print('🔄 JWT Token expired in stream');
        // Notify auth controller to handle token refresh
        try {
          final authController = Get.find<AuthController>();
          await authController.ensureValidSession();
        } catch (authError) {
          print('❌ Failed to refresh session: $authError');
        }
      }
      yield [];
    }
  }

  // Check connection status with a specific user
  Future<String?> getConnectionStatus(String otherUserId) async {
    // Check session validity first
    final authController = Get.find<AuthController>();
    final isValidSession = await authController.ensureValidSession();
    if (!isValidSession) return null;

    final user = _client.auth.currentUser;
    if (user == null) return null;

    try {
      final result = await _client
          .from('connections')
          .select('status')
          .or('and(requester_id.eq.${user.id},receiver_id.eq.$otherUserId),and(requester_id.eq.$otherUserId,receiver_id.eq.${user.id})')
          .maybeSingle();

      return result?['status'] as String?;
    } catch (e) {
      if (e.toString().contains('InvalidJWTToken') || 
          e.toString().contains('Token has expired')) {
        print('❌ JWT Token expired in getConnectionStatus');
        return null;
      }
      rethrow;
    }
  }

  // Remove connection (unfriend)
  Future<void> removeConnection(String otherUserId) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Not authenticated');

    print('Current user ID: ${user.id}');
    print('Other user ID: $otherUserId');

    // First, find the connection
    final connection = await _client
        .from('connections')
        .select('id, requester_id, receiver_id, status')
        .or('and(requester_id.eq.${user.id},receiver_id.eq.$otherUserId),and(requester_id.eq.$otherUserId,receiver_id.eq.${user.id})')
        .maybeSingle();

    print('Found connection: $connection');

    if (connection != null) {
      // Delete the connection by ID
      try {
        await _client
            .from('connections')
            .delete()
            .eq('id', connection['id'])
            .select(); // This ensures the delete is executed
        
        print('Connection deleted successfully');
      } catch (e) {
        print('Error during delete: $e');
        rethrow;
      }
    } else {
      print('No connection found to delete');
      throw StateError('Connection not found');
    }
  }
}
