import 'package:nudge/features/services/data/models/restaurant_model.dart';
import 'package:nudge/features/services/data/services/general_services_service.dart';

class RestaurantsService extends GeneralServicesService<Restaurant> {
  RestaurantsService() : super(
    tableName: 'restaurants',
    fromJson: Restaurant.fromJson,
  );

  // Get restaurants by cuisine type
  Future<List<Restaurant>> getRestaurantsByCuisine(String cuisine) async {
    return await getItemsByField('cuisine', cuisine);
  }

  // Get restaurants with delivery
  Future<List<Restaurant>> getRestaurantsWithDelivery() async {
    return await getItemsByField('has_delivery', true);
  }

  // Search restaurants
  Future<List<Restaurant>> searchRestaurants(String query) async {
    return await searchItems(query, ['name', 'cuisine', 'address']);
  }

  // Get available cuisines
  Future<List<String>> getAvailableCuisines() async {
    try {
      final allRestaurants = await getAvailableItems();
      final cuisines = allRestaurants
          .where((restaurant) => restaurant.cuisine.isNotEmpty)
          .map((restaurant) => restaurant.cuisine)
          .toSet()
          .toList();

      return cuisines;
    } catch (e) {
      throw Exception('Failed to fetch cuisines: $e');
    }
  }
}
