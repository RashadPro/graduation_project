import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/features/services/data/models/supermarket_model.dart';
import 'package:nudge/features/services/data/services/supermarkets_service.dart';
import 'package:nudge/features/admin/presentation/controllers/general_services_controller.dart';

class SupermarketsController extends GeneralServicesController<Supermarket> {
  final SupermarketsService _supermarketsService = SupermarketsService();
  
  // Form controllers specific to supermarkets
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final descriptionController = TextEditingController();
  final openingHoursController = TextEditingController();
  final deliveryFeeController = TextEditingController();
  final categoriesController = TextEditingController();
  
  // Observable variables
  var selectedIconPath = ''.obs;
  var isAvailable = true.obs;
  var hasDelivery = false.obs;
  var hasOnlineOrdering = false.obs;
  var rating = 0.0.obs;

  SupermarketsController() : super(
    service: SupermarketsService(),
    serviceName: 'السوبر ماركت',
  );

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    descriptionController.dispose();
    openingHoursController.dispose();
    deliveryFeeController.dispose();
    categoriesController.dispose();
    super.onClose();
  }

  // Load supermarket data for editing
  void loadSupermarketForEdit(Supermarket supermarket) {
    nameController.text = supermarket.name;
    phoneController.text = supermarket.phoneNumber;
    addressController.text = supermarket.address;
    descriptionController.text = supermarket.description;
    openingHoursController.text = supermarket.openingHours;
    deliveryFeeController.text = supermarket.deliveryFee.toString();
    categoriesController.text = supermarket.categories.join(', ');
    selectedIconPath.value = supermarket.iconPath;
    isAvailable.value = supermarket.isAvailable;
    hasDelivery.value = supermarket.hasDelivery;
    hasOnlineOrdering.value = supermarket.hasOnlineOrdering;
    rating.value = supermarket.rating;
  }

  // Clear form
  void clearForm() {
    nameController.clear();
    phoneController.clear();
    addressController.clear();
    descriptionController.clear();
    openingHoursController.clear();
    deliveryFeeController.clear();
    categoriesController.clear();
    selectedIconPath.value = '';
    isAvailable.value = true;
    hasDelivery.value = false;
    hasOnlineOrdering.value = false;
    rating.value = 0.0;
  }

  // Create supermarket data map
  Map<String, dynamic> createSupermarketData() {
    final categories = categoriesController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return {
      'name': nameController.text.trim(),
      'phone_number': phoneController.text.trim(),
      'address': addressController.text.trim(),
      'description': descriptionController.text.trim(),
      'opening_hours': openingHoursController.text.trim(),
      'delivery_fee': deliveryFeeController.text.isNotEmpty 
          ? double.parse(deliveryFeeController.text.trim()) 
          : 0.0,
      'categories': categories,
      'icon_path': selectedIconPath.value,
      'is_available': isAvailable.value,
      'has_delivery': hasDelivery.value,
      'has_online_ordering': hasOnlineOrdering.value,
      'rating': rating.value,
    };
  }

  // Add new supermarket
  Future<void> addSupermarket() async {
    if (!formKey.currentState!.validate()) return;
    
    final data = createSupermarketData();
    await addItem(data);
    clearForm();
  }

  // Update supermarket
  Future<void> updateSupermarket(String id) async {
    if (!formKey.currentState!.validate()) return;
    
    final data = createSupermarketData();
    await updateItem(id, data);
  }

  // Search supermarkets
  Future<void> searchSupermarkets(String query) async {
    await searchItems(query, ['name', 'address']);
  }

  // Get supermarkets with delivery
  Future<void> getSupermarketsWithDelivery() async {
    try {
      isLoading.value = true;
      final results = await _supermarketsService.getSupermarketsWithDelivery();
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
      return 'اسم السوبر ماركت مطلوب';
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
