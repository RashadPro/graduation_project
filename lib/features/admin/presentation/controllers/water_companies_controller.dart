import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/features/services/data/models/water_company_model.dart';
import 'package:nudge/features/services/data/services/water_companies_service.dart';

class WaterCompaniesController extends GetxController {
  // Service
  final WaterCompaniesService _service = WaterCompaniesService();
  
  // Form controllers
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final priceController = TextEditingController();
  final ratingController = TextEditingController();
  
  // Form key
  final formKey = GlobalKey<FormState>();
  
  // Observable variables
  var isLoading = false.obs;
  var waterCompanies = <WaterCompany>[].obs;
  var selectedIconPath = ''.obs;
  var isAvailable = true.obs;
  
  @override
  void onInit() {
    super.onInit();
    loadWaterCompanies();
  }
  
  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    priceController.dispose();
    ratingController.dispose();
    super.onClose();
  }
  
  // Load existing water companies
  Future<void> loadWaterCompanies() async {
    try {
      isLoading.value = true;
      final companies = await _service.getAllWaterCompanies();
      waterCompanies.value = companies;
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في تحميل شركات المياه: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // Add new water company
  Future<void> addWaterCompany() async {
    if (!formKey.currentState!.validate()) return;
    
    try {
      isLoading.value = true;
      
      final newCompany = WaterCompany(
        id: '', // سيتم إنشاؤه تلقائياً في Supabase
        name: nameController.text.trim(),
        iconPath: selectedIconPath.value,
        phoneNumber: phoneController.text.trim(),
        pricePerGallon: double.parse(priceController.text.trim()),
        address: addressController.text.trim(),
        rating: ratingController.text.isNotEmpty 
            ? double.parse(ratingController.text.trim()) 
            : 0.0,
        isAvailable: isAvailable.value,
      );
      
      // Save to Supabase
      final savedCompany = await _service.addWaterCompany(newCompany);
      waterCompanies.add(savedCompany);
      
      // Clear form
      clearForm();
      
      Get.snackbar(
        'نجح',
        'تم إضافة شركة المياه بنجاح',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      
      Get.back(); // العودة للشاشة السابقة
      
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء إضافة الشركة: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // Update water company
  Future<void> updateWaterCompany(String id) async {
    if (!formKey.currentState!.validate()) return;
    
    try {
      isLoading.value = true;
      
      final updatedCompany = WaterCompany(
        id: id,
        name: nameController.text.trim(),
        iconPath: selectedIconPath.value,
        phoneNumber: phoneController.text.trim(),
        pricePerGallon: double.parse(priceController.text.trim()),
        address: addressController.text.trim(),
        rating: ratingController.text.isNotEmpty 
            ? double.parse(ratingController.text.trim()) 
            : 0.0,
        isAvailable: isAvailable.value,
      );
      
      // Update in Supabase
      final savedCompany = await _service.updateWaterCompany(id, updatedCompany);
      
      // Update local list
      final index = waterCompanies.indexWhere((company) => company.id == id);
      if (index != -1) {
        waterCompanies[index] = savedCompany;
      }
      
      Get.snackbar(
        'نجح',
        'تم تحديث بيانات الشركة بنجاح',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      
      Get.back();
      
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء تحديث الشركة: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // Delete water company
  Future<void> deleteWaterCompany(String id) async {
    try {
      isLoading.value = true;
      
      // Delete from Supabase
      await _service.deleteWaterCompany(id);
      
      // Remove from local list
      waterCompanies.removeWhere((company) => company.id == id);
      
      Get.snackbar(
        'نجح',
        'تم حذف الشركة بنجاح',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء حذف الشركة: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // Load company data for editing
  void loadCompanyForEdit(WaterCompany company) {
    nameController.text = company.name;
    phoneController.text = company.phoneNumber;
    addressController.text = company.address;
    priceController.text = company.pricePerGallon.toString();
    ratingController.text = company.rating.toString();
    selectedIconPath.value = company.iconPath;
    isAvailable.value = company.isAvailable;
  }
  
  // Clear form
  void clearForm() {
    nameController.clear();
    phoneController.clear();
    addressController.clear();
    priceController.clear();
    ratingController.clear();
    selectedIconPath.value = '';
    isAvailable.value = true;
  }
  
  // Validation methods
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'اسم الشركة مطلوب';
    }
    if (value.trim().length < 2) {
      return 'اسم الشركة يجب أن يكون أكثر من حرفين';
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
  
  String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'السعر مطلوب';
    }
    final price = double.tryParse(value.trim());
    if (price == null || price <= 0) {
      return 'السعر يجب أن يكون رقم صحيح أكبر من صفر';
    }
    return null;
  }
  
  String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'العنوان مطلوب';
    }
    return null;
  }
  
  String? validateRating(String? value) {
    if (value != null && value.trim().isNotEmpty) {
      final rating = double.tryParse(value.trim());
      if (rating == null || rating < 0 || rating > 5) {
        return 'التقييم يجب أن يكون بين 0 و 5';
      }
    }
    return null;
  }
  
  // Search water companies
  Future<void> searchWaterCompanies(String query) async {
    if (query.isEmpty) {
      await loadWaterCompanies();
      return;
    }
    
    try {
      isLoading.value = true;
      final companies = await _service.searchWaterCompanies(query);
      waterCompanies.value = companies;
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
}
