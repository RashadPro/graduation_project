import 'package:nudge/features/services/data/models/supermarket_model.dart';
import 'package:nudge/features/services/data/services/general_services_service.dart';

class SupermarketsService extends GeneralServicesService<Supermarket> {
  SupermarketsService() : super(
    tableName: 'supermarkets',
    fromJson: Supermarket.fromJson,
  );

  // Get supermarkets with delivery
  Future<List<Supermarket>> getSupermarketsWithDelivery() async {
    return await getItemsByField('has_delivery', true);
  }

  // Get supermarkets with online ordering
  Future<List<Supermarket>> getSupermarketsWithOnlineOrdering() async {
    return await getItemsByField('has_online_ordering', true);
  }

  // Search supermarkets
  Future<List<Supermarket>> searchSupermarkets(String query) async {
    return await searchItems(query, ['name', 'address']);
  }

  // Get available categories
  Future<List<String>> getAvailableCategories() async {
    try {
      final allSupermarkets = await getAvailableItems();
      final allCategories = <String>[];
      
      for (final supermarket in allSupermarkets) {
        allCategories.addAll(supermarket.categories);
      }
      
      return allCategories.toSet().toList();
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }
}
