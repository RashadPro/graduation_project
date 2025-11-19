import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nudge/features/admin/data/models/housing_model.dart';
import 'package:nudge/features/admin/data/services/housing_service.dart';

class AdminHousingController extends GetxController {
  final HousingService _housingService = HousingService();
  final ImagePicker _imagePicker = ImagePicker();

  // Observable lists
  final RxList<HousingModel> housingList = <HousingModel>[].obs;
  final RxList<String> selectedImages = <String>[].obs;
  
  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isUploadingImages = false.obs;
  final RxBool isAdmin = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkAdminStatus();
    loadHousing();
  }

  // Check if user is admin
  Future<void> checkAdminStatus() async {
    try {
      isAdmin.value = await _housingService.isAdmin();
    } catch (e) {
      print('Error checking admin status: $e');
      isAdmin.value = false;
    }
  }

  // Load all housing
  Future<void> loadHousing({bool? available}) async {
    try {
      isLoading.value = true;
      housingList.value = await _housingService.getAllHousing(available: available);
    } catch (e) {
      print('Error loading housing: $e');
      Get.snackbar(
        'Error',
        'Failed to load housing data',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Create housing
  Future<bool> createHousing(HousingModel housing) async {
    try {
      isLoading.value = true;
      
      final created = await _housingService.createHousing(housing);
      
      if (created != null) {
        housingList.insert(0, created);
        Get.snackbar(
          'Success',
          'Housing added successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true;
      }
      return false;
    } catch (e) {
      print('Error creating housing: $e');
      Get.snackbar(
        'Error',
        'Failed to add housing: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update housing
  Future<bool> updateHousing(String id, HousingModel housing) async {
    try {
      isLoading.value = true;
      
      final success = await _housingService.updateHousing(id, housing);
      
      if (success) {
        final index = housingList.indexWhere((h) => h.id == id);
        if (index != -1) {
          housingList[index] = housing;
        }
        Get.snackbar(
          'Success',
          'Housing updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
      return success;
    } catch (e) {
      print('Error updating housing: $e');
      Get.snackbar(
        'Error',
        'Failed to update housing',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete housing
  Future<bool> deleteHousing(String id) async {
    try {
      isLoading.value = true;
      
      final success = await _housingService.deleteHousing(id);
      
      if (success) {
        housingList.removeWhere((h) => h.id == id);
        Get.snackbar(
          'Success',
          'Housing deleted successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
      return success;
    } catch (e) {
      print('Error deleting housing: $e');
      Get.snackbar(
        'Error',
        'Failed to delete housing',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Pick images from gallery
  Future<void> pickImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (images.isNotEmpty) {
        selectedImages.addAll(images.map((img) => img.path));
      }
    } catch (e) {
      print('Error picking images: $e');
      Get.snackbar(
        'Error',
        'Failed to select images',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Remove selected image
  void removeImage(int index) {
    if (index >= 0 && index < selectedImages.length) {
      selectedImages.removeAt(index);
    }
  }

  // Clear selected images
  void clearImages() {
    selectedImages.clear();
  }

  // Upload images for housing
  Future<List<String>> uploadImages(String housingId) async {
    try {
      isUploadingImages.value = true;
      
      final urls = await _housingService.uploadMultipleImages(
        selectedImages,
        housingId,
      );
      
      return urls;
    } catch (e) {
      print('Error uploading images: $e');
      return [];
    } finally {
      isUploadingImages.value = false;
    }
  }
}
