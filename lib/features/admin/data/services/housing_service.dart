import 'dart:io';
import 'package:nudge/core/config/supabase_config.dart';
import 'package:nudge/features/admin/data/models/housing_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HousingService {
  final SupabaseClient _supabase = SupabaseConfig.client;

  // Get all housing
  Future<List<HousingModel>> getAllHousing({bool? available}) async {
    try {
      var query = _supabase.from('housing').select();
      
      if (available != null) {
        query = query.eq('available', available);
      }
      
      final response = await query.order('created_at', ascending: false);
      
      return (response as List)
          .map((json) => HousingModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting housing: $e');
      return [];
    }
  }

  // Get housing by ID
  Future<HousingModel?> getHousingById(String id) async {
    try {
      final response = await _supabase
          .from('housing')
          .select()
          .eq('id', id)
          .single();
      
      return HousingModel.fromJson(response);
    } catch (e) {
      print('Error getting housing by ID: $e');
      return null;
    }
  }

  // Create housing
  Future<HousingModel?> createHousing(HousingModel housing) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final data = housing.toJson();
      data['owner_id'] = userId;

      final response = await _supabase
          .from('housing')
          .insert(data)
          .select()
          .single();

      return HousingModel.fromJson(response);
    } catch (e) {
      print('Error creating housing: $e');
      rethrow;
    }
  }

  // Update housing
  Future<bool> updateHousing(String id, HousingModel housing) async {
    try {
      await _supabase
          .from('housing')
          .update(housing.toJson())
          .eq('id', id);

      return true;
    } catch (e) {
      print('Error updating housing: $e');
      return false;
    }
  }

  // Delete housing
  Future<bool> deleteHousing(String id) async {
    try {
      await _supabase.from('housing').delete().eq('id', id);
      return true;
    } catch (e) {
      print('Error deleting housing: $e');
      return false;
    }
  }

  // Upload housing image
  Future<String?> uploadHousingImage(String filePath, String housingId) async {
    try {
      final file = File(filePath);
      
      if (!await file.exists()) {
        throw Exception('File does not exist');
      }

      final fileName = 'housing_${housingId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'housing/$fileName';

      await _supabase.storage.from('avatars').upload(
            path,
            file,
            fileOptions: const FileOptions(upsert: true),
          );

      final imageUrl = _supabase.storage.from('avatars').getPublicUrl(path);
      return imageUrl;
    } catch (e) {
      print('Error uploading housing image: $e');
      rethrow;
    }
  }

  // Upload multiple images
  Future<List<String>> uploadMultipleImages(
    List<String> filePaths,
    String housingId,
  ) async {
    final List<String> uploadedUrls = [];

    for (final filePath in filePaths) {
      try {
        final url = await uploadHousingImage(filePath, housingId);
        if (url != null) {
          uploadedUrls.add(url);
        }
      } catch (e) {
        print('Error uploading image $filePath: $e');
      }
    }

    return uploadedUrls;
  }

  // Check if user is admin
  Future<bool> isAdmin() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      final response = await _supabase
          .from('profiles')
          .select('role')
          .eq('id', userId)
          .single();

      return response['role'] == 'admin';
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }
}
