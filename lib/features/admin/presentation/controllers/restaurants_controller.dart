import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/features/services/data/models/restaurant_model.dart';
import 'package:nudge/features/services/data/services/restaurants_service.dart';
import 'package:nudge/features/admin/presentation/controllers/general_services_controller.dart';

class RestaurantsController extends GeneralServicesController<Restaurant> {
  final RestaurantsService _restaurantsService = RestaurantsService();
  
  // Form controllers specific to restaurants
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final descriptionController = TextEditingController();
  final cuisineController = TextEditingController();
  final openingHoursController = TextEditingController();
  final deliveryFeeController = TextEditingController();
  final specialtiesController = TextEditingController();
  
  // Observable variables
  var selectedIconPath = ''.obs;
  var isAvailable = true.obs;
  var hasDelivery = false.obs;
  var rating = 0.0.obs;

  RestaurantsController() : super(
    service: RestaurantsService(),
    serviceName: 'المطعم',
  );

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    descriptionController.dispose();
    cuisineController.dispose();
    openingHoursController.dispose();
    deliveryFeeController.dispose();
    specialtiesController.dispose();
    super.onClose();
  }

  // Load restaurant data for editing
  void loadRestaurantForEdit(Restaurant restaurant) {
    nameController.text = restaurant.name;
    phoneController.text = restaurant.phoneNumber;
    addressController.text = restaurant.address;
    descriptionController.text = restaurant.description;
    cuisineController.text = restaurant.cuisine;
    openingHoursController.text = restaurant.openingHours;
    deliveryFeeController.text = restaurant.deliveryFee.toString();
    specialtiesController.text = restaurant.specialties.join(', ');
    selectedIconPath.value = restaurant.iconPath;
    isAvailable.value = restaurant.isAvailable;
    hasDelivery.value = restaurant.hasDelivery;
    rating.value = restaurant.rating;
  }

  // Clear form
  void clearForm() {
    nameController.clear();
    phoneController.clear();
    addressController.clear();
    descriptionController.clear();
    cuisineController.clear();
    openingHoursController.clear();
    deliveryFeeController.clear();
    specialtiesController.clear();
    selectedIconPath.value = '';
    isAvailable.value = true;
    hasDelivery.value = false;
    rating.value = 0.0;
  }

  // Create restaurant data map
  Map<String, dynamic> createRestaurantData() {
    final specialties = specialtiesController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return {
      'name': nameController.text.trim(),
      'phone_number': phoneController.text.trim(),
      'address': addressController.text.trim(),
      'description': descriptionController.text.trim(),
      'cuisine': cuisineController.text.trim(),
      'opening_hours': openingHoursController.text.trim(),
      'delivery_fee': deliveryFeeController.text.isNotEmpty 
          ? double.parse(deliveryFeeController.text.trim()) 
          : 0.0,
      'specialties': specialties,
      'icon_path': selectedIconPath.value,
      'is_available': isAvailable.value,
      'has_delivery': hasDelivery.value,
      'rating': rating.value,
    };
  }

  // Add new restaurant
  Future<void> addRestaurant() async {
    if (!formKey.currentState!.validate()) return;
    
    final data = createRestaurantData();
    await addItem(data);
    clearForm();
  }

  // Update restaurant
  Future<void> updateRestaurant(String id) async {
    if (!formKey.currentState!.validate()) return;
    
    final data = createRestaurantData();
    await updateItem(id, data);
  }

  // Search restaurants
  Future<void> searchRestaurants(String query) async {
    await searchItems(query, ['name', 'cuisine', 'address']);
  }

  // Get restaurants by cuisine
  Future<void> getRestaurantsByCuisine(String cuisine) async {
    try {
      isLoading.value = true;
      final results = await _restaurantsService.getRestaurantsByCuisine(cuisine);
      items.value = results;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل البيانات: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Validation methods
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'اسم المطعم مطلوب';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'رقم الهاتف مطلوب';
    }
    if (value.trim().length < 11) {
      return 'رقم الهاتف غير صحيح';
    }
    return null;
  }

  String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'العنوان مطلوب';
    }
    return null;
  }

  String? validateCuisine(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'نوع المطبخ مطلوب';
    }
    return null;
  }

  String? validateDeliveryFee(String? value) {
    if (hasDelivery.value && (value == null || value.trim().isEmpty)) {
      return 'رسوم التوصيل مطلوبة';
    }
    if (value != null && value.trim().isNotEmpty) {
      final fee = double.tryParse(value.trim());
      if (fee == null || fee < 0) {
        return 'رسوم التوصيل غير صحيحة';
      }
    }
    return null;
  }
}
