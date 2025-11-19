import 'dart:io';
import 'package:nudge/core/config/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final SupabaseClient _supabase = SupabaseConfig.client;

  // Get current user profile
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return null;

      // Try to get profile from database
      try {
        final response = await _supabase
            .from('profiles')
            .select()
            .eq('id', userId)
            .single();

        return response;
      } catch (e) {
        print('Error getting profile from database: $e');
        // Return mock data if database fails
        return {
          'id': userId,
          'first_name': 'Sophie',
          'last_name': 'Marks',
          'email': _supabase.auth.currentUser?.email ?? 'sophie.marks@example.com',
          'location': {
            'address': 'Gold Coast, AUS',
            'city': 'Gold Coast',
            'country': 'Australia'
          },
          'profile_image': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400&h=400&fit=crop',
          'interests': ['Business', 'Design', 'Technology'],
          'status': 'This is placeholder text only, intended for visual demonstration purposes only. The content here is not meant to convey any specific information.',
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        };
      }
    } catch (e) {
      print('Error getting profile: $e');
      return null;
    }
  }

  // Get user profile by ID
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      return response;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  // Update current user profile
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        print('Error: User ID is null');
        return false;
      }

      print('Updating profile for user: $userId');
      print('Data to update: $data');

      final response = await _supabase
          .from('profiles')
          .update({
            ...data,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId)
          .select();

      print('Update response: $response');
      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  // Upload profile image
  Future<String?> uploadProfileImage(String filePath, String userId) async {
    try {
      print('Starting image upload...');
      print('File path: $filePath');
      print('User ID: $userId');
      
      final file = File(filePath);
      
      // Check if file exists
      if (!await file.exists()) {
        print('Error: File does not exist at path: $filePath');
        throw Exception('File does not exist');
      }
      
      final fileName = 'profile_$userId.jpg';
      final path = 'profiles/$fileName';
      
      print('Uploading to path: $path');

      // Upload to Supabase Storage
      final uploadResponse = await _supabase.storage.from('avatars').upload(
            path,
            file,
            fileOptions: const FileOptions(upsert: true),
          );

      print('Upload response: $uploadResponse');

      // Get public URL
      final imageUrl = _supabase.storage.from('avatars').getPublicUrl(path);
      print('Image URL: $imageUrl');

      // Update profile with image URL
      print('Updating profile with image URL...');
      final updateSuccess = await updateProfile({'profile_image': imageUrl});
      
      if (!updateSuccess) {
        print('ERROR: Image uploaded to storage but failed to update profile table');
        print('This usually means the profile_image column does not exist in profiles table');
        throw Exception('Failed to update profile table. Please check database schema.');
      }

      print('Profile updated successfully!');
      return imageUrl;
    } catch (e, stackTrace) {
      print('Error uploading image: $e');
      print('Stack trace: $stackTrace');
      rethrow; // Re-throw to get more details in the controller
    }
  }

  // Get user's connections
  Future<List<Map<String, dynamic>>> getConnections() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .from('connections')
          .select('''
            *,
            connected_user:profiles!connected_user_id(*)
          ''')
          .eq('user_id', userId)
          .eq('status', 'accepted');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting connections: $e');
      return [];
    }
  }

  // Send connection request
  Future<bool> sendConnectionRequest(String targetUserId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      await _supabase.from('connections').insert({
        'user_id': userId,
        'connected_user_id': targetUserId,
        'status': 'pending',
      });

      return true;
    } catch (e) {
      print('Error sending connection request: $e');
      return false;
    }
  }

  // Accept connection request
  Future<bool> acceptConnectionRequest(String connectionId) async {
    try {
      await _supabase
          .from('connections')
          .update({'status': 'accepted'})
          .eq('id', connectionId);

      return true;
    } catch (e) {
      print('Error accepting connection: $e');
      return false;
    }
  }

  // Get user's favorites
  Future<List<Map<String, dynamic>>> getFavorites() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .from('favorites')
          .select()
          .eq('user_id', userId);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting favorites: $e');
      return [];
    }
  }

  // Add to favorites
  Future<bool> addToFavorites({
    required String itemId,
    required String itemType,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      await _supabase.from('favorites').insert({
        'user_id': userId,
        'item_id': itemId,
        'item_type': itemType,
      });

      return true;
    } catch (e) {
      print('Error adding to favorites: $e');
      return false;
    }
  }

  // Remove from favorites
  Future<bool> removeFromFavorites({
    required String itemId,
    required String itemType,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      await _supabase
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('item_id', itemId)
          .eq('item_type', itemType);

      return true;
    } catch (e) {
      print('Error removing from favorites: $e');
      return false;
    }
  }
}
