import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/features/services/data/models/industrial_model.dart';
import 'package:nudge/features/services/data/services/industrials_service.dart';
import 'package:nudge/features/admin/presentation/controllers/general_services_controller.dart';

class IndustrialsController extends GeneralServicesController<Industrial> {
  final IndustrialsService _industrialsService = IndustrialsService();
  
  // Form controllers specific to industrials
  final nameController = TextEditingController();
  final professionController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final descriptionController = TextEditingController();
  final servicesController = TextEditingController();
  
  // Observable variables
  var selectedIconPath = ''.obs;
  var isAvailable = true.obs;
  var rating = 0.0.obs;

  IndustrialsController() : super(
    service: IndustrialsService(),
    serviceName: 'الصناعي',
  );

  @override
  void onClose() {
    nameController.dispose();
    professionController.dispose();
    phoneController.dispose();
    addressController.dispose();
    descriptionController.dispose();
    servicesController.dispose();
    super.onClose();
  }

  // Load industrial data for editing
  void loadIndustrialForEdit(Industrial industrial) {
    nameController.text = industrial.name;
    professionController.text = industrial.profession;
    phoneController.text = industrial.phoneNumber;
    addressController.text = industrial.address;
    descriptionController.text = industrial.description;
    servicesController.text = industrial.services.join(', ');
    selectedIconPath.value = industrial.iconPath;
    isAvailable.value = industrial.isAvailable;
    rating.value = industrial.rating;
  }

  // Clear form
  void clearForm() {
    nameController.clear();
    professionController.clear();
    phoneController.clear();
    addressController.clear();
    descriptionController.clear();
    servicesController.clear();
    selectedIconPath.value = '';
    isAvailable.value = true;
    rating.value = 0.0;
  }

  // Create industrial data map
  Map<String, dynamic> createIndustrialData() {
    final services = servicesController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return {
      'name': nameController.text.trim(),
      'profession': professionController.text.trim(),
      'phone_number': phoneController.text.trim(),
      'address': addressController.text.trim(),
      'description': descriptionController.text.trim(),
      'services': services,
      'icon_path': selectedIconPath.value,
      'is_available': isAvailable.value,
      'rating': rating.value,
    };
  }

  // Add new industrial
  Future<void> addIndustrial() async {
    if (!formKey.currentState!.validate()) return;
    
    final data = createIndustrialData();
    await addItem(data);
    clearForm();
  }

  // Update industrial
  Future<void> updateIndustrial(String id) async {
    if (!formKey.currentState!.validate()) return;
    
    final data = createIndustrialData();
    await updateItem(id, data);
  }

  // Search industrials
  Future<void> searchIndustrials(String query) async {
    await searchItems(query, ['name', 'profession', 'address']);
  }

  // Get industrials by profession
  Future<void> getIndustrialsByProfession(String profession) async {
    try {
      isLoading.value = true;
      final results = await _industrialsService.getIndustrialsByProfession(profession);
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
      return 'اسم الصناعي مطلوب';
    }
    return null;
  }

  String? validateProfession(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'المهنة مطلوبة';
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
}
