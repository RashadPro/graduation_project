import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nudge/core/config/supabase_config.dart';

class GeneralServicesService<T> {
  final String tableName;
  final T Function(Map<String, dynamic>) fromJson;
  final SupabaseClient _client = SupabaseConfig.client;

  GeneralServicesService({
    required this.tableName,
    required this.fromJson,
  });

  // Get all items
  Future<List<T>> getAllItems() async {
    try {
      final response = await _client
          .from(tableName)
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch $tableName: $e');
    }
  }

  // Get available items only
  Future<List<T>> getAvailableItems() async {
    try {
      final response = await _client
          .from(tableName)
          .select()
          .eq('is_available', true)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch available $tableName: $e');
    }
  }

  // Add new item
  Future<T> addItem(Map<String, dynamic> data) async {
    try {
      // Remove fields that Supabase generates automatically
      data.remove('id');
      data.remove('created_at');
      data.remove('updated_at');

      final response = await _client
          .from(tableName)
          .insert(data)
          .select()
          .single();

      return fromJson(response);
    } catch (e) {
      throw Exception('Failed to add $tableName: $e');
    }
  }

  // Update item
  Future<T> updateItem(String id, Map<String, dynamic> data) async {
    try {
      data.remove('id');
      data.remove('created_at');
      data.remove('updated_at');

      final response = await _client
          .from(tableName)
          .update(data)
          .eq('id', id)
          .select()
          .single();

      return fromJson(response);
    } catch (e) {
      throw Exception('Failed to update $tableName: $e');
    }
  }

  // Delete item
  Future<void> deleteItem(String id) async {
    try {
      await _client
          .from(tableName)
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete $tableName: $e');
    }
  }

  // Get item by ID
  Future<T?> getItemById(String id) async {
    try {
      final response = await _client
          .from(tableName)
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch $tableName: $e');
    }
  }

  // Search items
  Future<List<T>> searchItems(String query, List<String> searchFields) async {
    try {
      String searchQuery = searchFields
          .map((field) => '$field.ilike.%$query%')
          .join(',');

      final response = await _client
          .from(tableName)
          .select()
          .or(searchQuery)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search $tableName: $e');
    }
  }

  // Get items by specific field
  Future<List<T>> getItemsByField(String field, dynamic value) async {
    try {
      final response = await _client
          .from(tableName)
          .select()
          .eq(field, value)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch $tableName by $field: $e');
    }
  }

  // Toggle availability
  Future<T> toggleAvailability(String id) async {
    try {
      final current = await getItemById(id);
      if (current == null) {
        throw Exception('Item not found');
      }

      // This assumes the item has an isAvailable property
      // We'll need to handle this differently for each model
      final response = await _client
          .from(tableName)
          .update({
            'is_available': !(current as dynamic).isAvailable,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      return fromJson(response);
    } catch (e) {
      throw Exception('Failed to toggle availability: $e');
    }
  }

  // Get statistics
  Future<Map<String, dynamic>> getStats() async {
    try {
      final allItems = await getAllItems();
      final availableItems = allItems.where((item) => (item as dynamic).isAvailable).length;
      
      return {
        'total': allItems.length,
        'available': availableItems,
        'unavailable': allItems.length - availableItems,
      };
    } catch (e) {
      throw Exception('Failed to fetch $tableName statistics: $e');
    }
  }
}
