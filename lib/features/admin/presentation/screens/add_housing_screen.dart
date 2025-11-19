import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/data/models/housing_model.dart';
import 'package:nudge/features/admin/presentation/controllers/admin_housing_controller.dart';

class AddHousingScreen extends StatefulWidget {
  const AddHousingScreen({super.key});

  @override
  State<AddHousingScreen> createState() => _AddHousingScreenState();
}

class _AddHousingScreenState extends State<AddHousingScreen> {
  late final AdminHousingController controller;
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Ensure controller exists
    controller = Get.isRegistered<AdminHousingController>()
        ? Get.find<AdminHousingController>()
        : Get.put(AdminHousingController());
  }

  // Text Controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final locationController = TextEditingController();
  final addressController = TextEditingController();
  final bedroomsController = TextEditingController();
  final bathroomsController = TextEditingController();
  final areaController = TextEditingController();

  // Selected values
  String? selectedPropertyType;
  final List<String> selectedAmenities = [];

  final List<String> propertyTypes = [
    'Apartment',
    'House',
    'Studio',
    'Villa',
    'Condo',
    'Townhouse',
  ];

  final List<String> amenitiesList = [
    'WiFi',
    'Parking',
    'Swimming Pool',
    'Gym',
    'Security',
    'Garden',
    'Balcony',
    'Elevator',
    'Air Conditioning',
    'Heating',
    'Furnished',
    'Pet Friendly',
  ];

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    locationController.dispose();
    addressController.dispose();
    bedroomsController.dispose();
    bathroomsController.dispose();
    areaController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!formKey.currentState!.validate()) return;

    if (controller.selectedImages.isEmpty) {
      Get.snackbar(
        'Error',
        'Please select at least one image',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final housing = HousingModel(
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      price: double.parse(priceController.text.trim()),
      location: locationController.text.trim(),
      address: addressController.text.trim(),
      bedrooms: int.tryParse(bedroomsController.text.trim()),
      bathrooms: int.tryParse(bathroomsController.text.trim()),
      area: double.tryParse(areaController.text.trim()),
      propertyType: selectedPropertyType,
      amenities: selectedAmenities.isNotEmpty ? selectedAmenities : null,
      available: true,
    );

    // Create housing first
    final success = await controller.createHousing(housing);

    if (success && controller.housingList.isNotEmpty) {
      final createdHousing = controller.housingList.first;
      
      // Upload images
      if (createdHousing.id != null) {
        final imageUrls = await controller.uploadImages(createdHousing.id!);
        
        if (imageUrls.isNotEmpty) {
          // Update housing with image URLs
          final updatedHousing = createdHousing.copyWith(
            images: imageUrls,
            mainImage: imageUrls.first,
          );
          
          await controller.updateHousing(createdHousing.id!, updatedHousing);
        }
      }

      controller.clearImages();
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(
          'Add New Housing',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.purpleButton,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () {
            controller.clearImages();
            Get.back();
          },
        ),
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Images Section
              _buildSectionTitle('Property Images'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary50.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.purpleButton.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 20,
                      color: AppColors.purpleButton,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'First image will be the main image. Tap any image to set it as main.',
                        style: context.text.bodySmall?.copyWith(
                          color: AppColors.neutral700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildImagePicker(),
              const SizedBox(height: 24),

              // Basic Information
              _buildSectionTitle('Basic Information'),
              const SizedBox(height: 12),
              _buildTextField(
                controller: titleController,
                label: 'Property Title',
                hint: 'e.g., Modern 2BR Apartment',
                icon: Icons.title,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: descriptionController,
                label: 'Description',
                hint: 'Describe the property...',
                icon: Icons.description,
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: priceController,
                label: 'Price (per month)',
                hint: '0.00',
                icon: Icons.attach_money,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a price';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Location
              _buildSectionTitle('Location'),
              const SizedBox(height: 12),
              _buildTextField(
                controller: locationController,
                label: 'City/Area',
                hint: 'e.g., Downtown, Sydney',
                icon: Icons.location_city,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a location';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: addressController,
                label: 'Full Address',
                hint: 'Street address',
                icon: Icons.location_on,
              ),
              const SizedBox(height: 24),

              // Property Details
              _buildSectionTitle('Property Details'),
              const SizedBox(height: 12),
              _buildPropertyTypeDropdown(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: bedroomsController,
                      label: 'Bedrooms',
                      hint: '0',
                      icon: Icons.bed,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      controller: bathroomsController,
                      label: 'Bathrooms',
                      hint: '0',
                      icon: Icons.bathroom,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: areaController,
                label: 'Area (sq ft)',
                hint: '0',
                icon: Icons.square_foot,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),

              // Amenities
              _buildSectionTitle('Amenities'),
              const SizedBox(height: 12),
              _buildAmenitiesSelector(),
              const SizedBox(height: 32),

              // Submit Button
              Obx(() => SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: controller.isLoading.value || controller.isUploadingImages.value
                          ? null
                          : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.purpleButton,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: controller.isLoading.value || controller.isUploadingImages.value
                          ? const CircularProgressIndicator(color: AppColors.white)
                          : Text(
                              'Add Housing',
                              style: context.text.titleLarge?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  )),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: context.text.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.titleColor,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.purpleButton),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.neutral100),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.neutral100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.purpleButton, width: 2),
        ),
        filled: true,
        fillColor: AppColors.neutral50,
      ),
    );
  }

  Widget _buildPropertyTypeDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedPropertyType,
      decoration: InputDecoration(
        labelText: 'Property Type',
        prefixIcon: Icon(Icons.home_work, color: AppColors.purpleButton),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.neutral100),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.neutral100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.purpleButton, width: 2),
        ),
        filled: true,
        fillColor: AppColors.neutral50,
      ),
      items: propertyTypes.map((type) {
        return DropdownMenuItem(
          value: type,
          child: Text(type),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedPropertyType = value;
        });
      },
    );
  }

  Widget _buildAmenitiesSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: amenitiesList.map((amenity) {
        final isSelected = selectedAmenities.contains(amenity);
        return FilterChip(
          label: Text(amenity),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                selectedAmenities.add(amenity);
              } else {
                selectedAmenities.remove(amenity);
              }
            });
          },
          selectedColor: AppColors.purpleButton.withOpacity(0.2),
          checkmarkColor: AppColors.purpleButton,
          labelStyle: TextStyle(
            color: isSelected ? AppColors.purpleButton : AppColors.neutral500,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
          side: BorderSide(
            color: isSelected ? AppColors.purpleButton : AppColors.neutral100,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildImagePicker() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selected Images Grid
          if (controller.selectedImages.isNotEmpty) ...[
            Text(
              'Selected Images (Tap to set as main)',
              style: context.text.bodyMedium?.copyWith(
                color: AppColors.neutral500,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: controller.selectedImages.length,
              itemBuilder: (context, index) {
                final isMainImage = index == 0;
                return GestureDetector(
                  onTap: () {
                    // Move this image to first position (main image)
                    if (index != 0) {
                      final image = controller.selectedImages[index];
                      controller.selectedImages.removeAt(index);
                      controller.selectedImages.insert(0, image);
                    }
                  },
                  child: Stack(
                    children: [
                      // Image
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isMainImage 
                                ? AppColors.purpleButton 
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(controller.selectedImages[index]),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                      ),
                      // Main Image Badge
                      if (isMainImage)
                        Positioned(
                          top: 4,
                          left: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.purpleButton,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'MAIN',
                              style: context.text.bodySmall?.copyWith(
                                color: AppColors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      // Delete Button
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => controller.removeImage(index),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                      // Image Number
                      if (!isMainImage)
                        Positioned(
                          bottom: 4,
                          left: 4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${index + 1}',
                              style: context.text.bodySmall?.copyWith(
                                color: AppColors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
          if (controller.selectedImages.isNotEmpty) const SizedBox(height: 12),

          // Add Images Button
          InkWell(
            onTap: controller.pickImages,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.purpleButton.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.purpleButton.withOpacity(0.3),
                  width: 2,
                  style: BorderStyle.solid,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate,
                      size: 40,
                      color: AppColors.purpleButton,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      controller.selectedImages.isEmpty
                          ? 'Add Images'
                          : 'Add More Images',
                      style: context.text.titleMedium?.copyWith(
                        color: AppColors.purpleButton,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
