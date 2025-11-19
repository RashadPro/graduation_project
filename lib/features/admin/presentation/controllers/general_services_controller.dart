import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/features/services/data/services/general_services_service.dart';

class GeneralServicesController<T> extends GetxController {
  final GeneralServicesService<T> _service;
  final String serviceName;

  // Form controllers
  final formKey = GlobalKey<FormState>();
  
  // Observable variables
  var isLoading = false.obs;
  var items = <T>[].obs;

  GeneralServicesController({
    required GeneralServicesService<T> service,
    required this.serviceName,
  }) : _service = service;

  @override
  void onInit() {
    super.onInit();
    loadItems();
  }

  // Load all items
  Future<void> loadItems() async {
    try {
      isLoading.value = true;
      final itemsList = await _service.getAllItems();
      items.value = itemsList;
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في تحميل $serviceName: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Add new item
  Future<void> addItem(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      
      final newItem = await _service.addItem(data);
      items.add(newItem);
      
      Get.snackbar(
        'نجح',
        'تم إضافة $serviceName بنجاح',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      
      Get.back();
      
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء إضافة $serviceName: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Update item
  Future<void> updateItem(String id, Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      
      final updatedItem = await _service.updateItem(id, data);
      
      final index = items.indexWhere((item) => (item as dynamic).id == id);
      if (index != -1) {
        items[index] = updatedItem;
      }
      
      Get.snackbar(
        'نجح',
        'تم تحديث $serviceName بنجاح',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      
      Get.back();
      
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء تحديث $serviceName: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Delete item
  Future<void> deleteItem(String id) async {
    try {
      isLoading.value = true;
      
      await _service.deleteItem(id);
      items.removeWhere((item) => (item as dynamic).id == id);
      
      Get.snackbar(
        'نجح',
        'تم حذف $serviceName بنجاح',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء حذف $serviceName: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Search items
  Future<void> searchItems(String query, List<String> searchFields) async {
    if (query.isEmpty) {
      await loadItems();
      return;
    }
    
    try {
      isLoading.value = true;
      final searchResults = await _service.searchItems(query, searchFields);
      items.value = searchResults;
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في البحث: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Toggle availability
  Future<void> toggleAvailability(String id) async {
    try {
      final updatedItem = await _service.toggleAvailability(id);
      
      final index = items.indexWhere((item) => (item as dynamic).id == id);
      if (index != -1) {
        items[index] = updatedItem;
      }
      
      Get.snackbar(
        'نجح',
        'تم تحديث حالة التوفر',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء تحديث الحالة: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  // Get statistics
  Future<Map<String, dynamic>> getStats() async {
    try {
      return await _service.getStats();
    } catch (e) {
      return {'total': 0, 'available': 0, 'unavailable': 0};
    }
  }
}
