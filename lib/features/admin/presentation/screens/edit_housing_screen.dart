import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/data/models/housing_model.dart';
import 'package:nudge/features/admin/presentation/controllers/admin_housing_controller.dart';

class EditHousingScreen extends StatefulWidget {
  final HousingModel housing;
  
  const EditHousingScreen({
    super.key,
    required this.housing,
  });

  @override
  State<EditHousingScreen> createState() => _EditHousingScreenState();
}

class _EditHousingScreenState extends State<EditHousingScreen> {
  late final AdminHousingController controller;
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<AdminHousingController>()
        ? Get.find<AdminHousingController>()
        : Get.put(AdminHousingController());
    
    // Initialize form with existing data
    titleController.text = widget.housing.title;
    descriptionController.text = widget.housing.description ?? '';
    priceController.text = widget.housing.price.toString();
    locationController.text = widget.housing.location;
    addressController.text = widget.housing.address ?? '';
    bedroomsController.text = widget.housing.bedrooms?.toString() ?? '';
    bathroomsController.text = widget.housing.bathrooms?.toString() ?? '';
    areaController.text = widget.housing.area?.toString() ?? '';
    selectedPropertyType = widget.housing.propertyType;
    if (widget.housing.amenities != null) {
      selectedAmenities.addAll(widget.housing.amenities!);
    }
    
    // Add existing images to controller
    controller.clearImages();
    if (widget.housing.images != null && widget.housing.images!.isNotEmpty) {
      // Note: These are URLs, not local paths
      // We'll handle them separately in the UI
    }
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

    // Create updated housing model
    final updatedHousing = widget.housing.copyWith(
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
    );

    // Update housing
    final success = await controller.updateHousing(widget.housing.id!, updatedHousing);

    if (success) {
      // Upload new images if any
      if (controller.selectedImages.isNotEmpty) {
        final imageUrls = await controller.uploadImages(widget.housing.id!);
        
        if (imageUrls.isNotEmpty) {
          // Combine old and new images
          final allImages = [
            ...?widget.housing.images,
            ...imageUrls,
          ];
          
          final finalHousing = updatedHousing.copyWith(
            images: allImages,
            mainImage: allImages.first,
          );
          
          await controller.updateHousing(widget.housing.id!, finalHousing);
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
          'Edit Housing',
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
              // Existing Images Section
              _buildSectionTitle('Current Images'),
              const SizedBox(height: 12),
              _buildExistingImages(),
              const SizedBox(height: 24),

              // Add New Images Section
              _buildSectionTitle('Add New Images'),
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
                              'Update Housing',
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

  Widget _buildExistingImages() {
    if (widget.housing.images == null || widget.housing.images!.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'No existing images',
            style: context.text.bodyMedium?.copyWith(
              color: AppColors.neutral500,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: widget.housing.images!.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                widget.housing.images![index],
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 100,
                  height: 100,
                  color: AppColors.neutral50,
                  child: Icon(
                    Icons.image,
                    color: AppColors.neutral300,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImagePicker() {
    return Obx(() {
      return Column(
        children: [
          if (controller.selectedImages.isNotEmpty)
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
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(controller.selectedImages[index]),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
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
                  ],
                );
              },
            ),
          if (controller.selectedImages.isNotEmpty) const SizedBox(height: 12),

          InkWell(
            onTap: controller.pickImages,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.purpleButton.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.purpleButton.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate,
                      size: 30,
                      color: AppColors.purpleButton,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add More Images',
                      style: context.text.titleSmall?.copyWith(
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
}
