import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nudge/core/config/supabase_config.dart';
import 'package:nudge/features/services/data/models/water_company_model.dart';

class WaterCompaniesService {
  static const String tableName = 'water_companies';
  final SupabaseClient _client = SupabaseConfig.client;

  // Get all water companies
  Future<List<WaterCompany>> getAllWaterCompanies() async {
    try {
      final response = await _client
          .from(tableName)
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => WaterCompany.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch water companies: $e');
    }
  }

  // Get water companies by availability
  Future<List<WaterCompany>> getAvailableWaterCompanies() async {
    try {
      final response = await _client
          .from(tableName)
          .select()
          .eq('is_available', true)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => WaterCompany.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch available water companies: $e');
    }
  }

  // Add new water company
  Future<WaterCompany> addWaterCompany(WaterCompany company) async {
    try {
      final data = company.toJson();
      // إزالة ID والتواريخ لأن Supabase ينشئها تلقائياً
      data.remove('id');
      data.remove('created_at');
      data.remove('updated_at');

      final response = await _client
          .from(tableName)
          .insert(data)
          .select()
          .single();

      return WaterCompany.fromJson(response);
    } catch (e) {
      throw Exception('Failed to add water company: $e');
    }
  }

  // Update water company
  Future<WaterCompany> updateWaterCompany(String id, WaterCompany company) async {
    try {
      final data = company.toJson();
      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from(tableName)
          .update(data)
          .eq('id', id)
          .select()
          .single();

      return WaterCompany.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update water company: $e');
    }
  }

  // Delete water company
  Future<void> deleteWaterCompany(String id) async {
    try {
      await _client
          .from(tableName)
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete water company: $e');
    }
  }

  // Get water company by ID
  Future<WaterCompany?> getWaterCompanyById(String id) async {
    try {
      final response = await _client
          .from(tableName)
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return WaterCompany.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch water company: $e');
    }
  }

  // Search water companies
  Future<List<WaterCompany>> searchWaterCompanies(String query) async {
    try {
      final response = await _client
          .from(tableName)
          .select()
          .or('name.ilike.%$query%,address.ilike.%$query%')
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => WaterCompany.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search water companies: $e');
    }
  }

  // Get water companies by price range
  Future<List<WaterCompany>> getWaterCompaniesByPriceRange(
    double minPrice,
    double maxPrice,
  ) async {
    try {
      final response = await _client
          .from(tableName)
          .select()
          .gte('price_per_gallon', minPrice)
          .lte('price_per_gallon', maxPrice)
          .order('price_per_gallon', ascending: true);

      return (response as List)
          .map((json) => WaterCompany.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch water companies by price range: $e');
    }
  }

  // Get water companies statistics
  Future<Map<String, dynamic>> getWaterCompaniesStats() async {
    try {
      // Get all companies to calculate stats
      final allCompanies = await getAllWaterCompanies();
      
      final total = allCompanies.length;
      final available = allCompanies.where((c) => c.isAvailable).length;
      final unavailable = total - available;
      
      double averagePrice = 0.0;
      if (allCompanies.isNotEmpty) {
        final totalPrice = allCompanies
            .map((c) => c.pricePerGallon)
            .reduce((a, b) => a + b);
        averagePrice = totalPrice / allCompanies.length;
      }

      return {
        'total': total,
        'available': available,
        'unavailable': unavailable,
        'averagePrice': averagePrice,
      };
    } catch (e) {
      throw Exception('Failed to fetch water companies statistics: $e');
    }
  }

  // Toggle company availability
  Future<WaterCompany> toggleAvailability(String id) async {
    try {
      // First get current status
      final current = await getWaterCompanyById(id);
      if (current == null) {
        throw Exception('Water company not found');
      }

      // Toggle availability
      final response = await _client
          .from(tableName)
          .update({
            'is_available': !current.isAvailable,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      return WaterCompany.fromJson(response);
    } catch (e) {
      throw Exception('Failed to toggle company availability: $e');
    }
  }
}
