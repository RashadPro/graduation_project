import 'package:nudge/core/config/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminService {
  SupabaseClient get _client => SupabaseConfig.client;

  // Check if current user is admin
  Future<bool> isAdmin() async {
    final user = _client.auth.currentUser;
    if (user == null) return false;

    try {
      final profile = await _client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .single();

      return profile['role'] == 'admin';
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }

  // Get all users with pagination
  Future<List<Map<String, dynamic>>> getAllUsers({
    int limit = 50,
    int offset = 0,
    String? searchQuery,
  }) async {
    try {
      var query = _client
          .from('profiles')
          .select('id, email, first_name, last_name, profile_image, role, is_verified, created_at')
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      // Filtering is done on client side for now
      // TODO: Implement server-side search when Supabase version supports it

      final result = await query;
      return (result as List).cast<Map<String, dynamic>>();
    } catch (e) {
      print('Error fetching users: $e');
      rethrow;
    }
  }

  // Get user statistics
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final totalUsers = await _client
          .from('profiles')
          .select('id');

      final verifiedUsers = await _client
          .from('profiles')
          .select('id')
          .eq('is_verified', true);

      final adminUsers = await _client
          .from('profiles')
          .select('id')
          .eq('role', 'admin');

      return {
        'total': (totalUsers as List).length,
        'verified': (verifiedUsers as List).length,
        'admins': (adminUsers as List).length,
      };
    } catch (e) {
      print('Error fetching user stats: $e');
      return {'total': 0, 'verified': 0, 'admins': 0};
    }
  }

  // Update user role
  Future<void> updateUserRole(String userId, String role) async {
    try {
      await _client
          .from('profiles')
          .update({'role': role})
          .eq('id', userId);
      print('User role updated successfully');
    } catch (e) {
      print('Error updating user role: $e');
      rethrow;
    }
  }

  // Toggle user verification
  Future<void> toggleUserVerification(String userId, bool isVerified) async {
    try {
      await _client
          .from('profiles')
          .update({'is_verified': isVerified})
          .eq('id', userId);
      print('User verification updated successfully');
    } catch (e) {
      print('Error updating user verification: $e');
      rethrow;
    }
  }

  // Delete user (soft delete by updating role to 'banned')
  Future<void> banUser(String userId) async {
    try {
      await _client
          .from('profiles')
          .update({'role': 'banned'})
          .eq('id', userId);
      print('User banned successfully');
    } catch (e) {
      print('Error banning user: $e');
      rethrow;
    }
  }

  // Unban user
  Future<void> unbanUser(String userId) async {
    try {
      await _client
          .from('profiles')
          .update({'role': 'user'})
          .eq('id', userId);
      print('User unbanned successfully');
    } catch (e) {
      print('Error unbanning user: $e');
      rethrow;
    }
  }

  // Delete user permanently (requires admin privileges in Supabase)
  Future<void> deleteUserPermanently(String userId) async {
    try {
      // First delete from profiles
      await _client
          .from('profiles')
          .delete()
          .eq('id', userId);
      
      // Note: Deleting from auth.users requires admin API or database trigger
      print('User deleted successfully from profiles');
    } catch (e) {
      print('Error deleting user: $e');
      rethrow;
    }
  }

  // Get user connections count
  Future<int> getUserConnectionsCount(String userId) async {
    try {
      // Get connections where user is requester
      final asRequester = await _client
          .from('connections')
          .select('id')
          .eq('status', 'accepted')
          .eq('requester_id', userId);

      // Get connections where user is receiver
      final asReceiver = await _client
          .from('connections')
          .select('id')
          .eq('status', 'accepted')
          .eq('receiver_id', userId);

      final result = [...(asRequester as List), ...(asReceiver as List)];

      return result.length;
    } catch (e) {
      print('Error fetching user connections count: $e');
      return 0;
    }
  }
}
