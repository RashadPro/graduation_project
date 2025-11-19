import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/profile/presentation/controllers/profile_controller.dart';
import 'package:form_validator/form_validator.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final controller = Get.find<ProfileController>();
  final formKey = GlobalKey<FormState>();
  
  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController phoneController;
  late TextEditingController locationController;
  
  @override
  void initState() {
    super.initState();
    
    // Initialize controllers with current values
    firstNameController = TextEditingController(
      text: controller.getProfileField('first_name'),
    );
    lastNameController = TextEditingController(
      text: controller.getProfileField('last_name'),
    );
    phoneController = TextEditingController(
      text: controller.getProfileField('phone'),
    );
    
    final location = controller.profileData.value?['location'];
    String locationText = '';
    if (location != null && location is Map) {
      locationText = location['address']?.toString() ?? '';
    }
    locationController = TextEditingController(text: locationText);
  }
  
  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    locationController.dispose();
    super.dispose();
  }
  
  Future<void> _saveChanges() async {
    if (!formKey.currentState!.validate()) return;
    
    final success = await controller.updateUserProfile({
      'first_name': firstNameController.text.trim(),
      'last_name': lastNameController.text.trim(),
      'phone': phoneController.text.trim(),
      'location': {
        'address': locationController.text.trim(),
      },
    });
    
    if (success) {
      Get.snackbar(
        'Success',
        'Profile updated successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      
      // Wait a bit then go back
      await Future.delayed(const Duration(milliseconds: 500));
      Get.back();
    } else {
      Get.snackbar(
        'Error',
        'Failed to update profile',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.titleColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Image Section
              Center(
                child: Obx(() {
                  final profileImage = controller.getProfileField('profile_image');
                  final isUploading = controller.isUploadingImage.value;
                  
                  return Stack(
                    children: [
                      // Profile Image
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.neutral50,
                          border: Border.all(
                            color: AppColors.purpleButton,
                            width: 3,
                          ),
                        ),
                        child: ClipOval(
                          child: profileImage.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: profileImage,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.purpleButton,
                                    ),
                                  ),
                                  errorWidget: (context, url, error) => Icon(
                                    Icons.person,
                                    size: 60,
                                    color: AppColors.neutral500,
                                  ),
                                )
                              : Icon(
                                  Icons.person,
                                  size: 60,
                                  color: AppColors.neutral500,
                                ),
                        ),
                      ),
                      // Edit Button
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: isUploading ? null : controller.pickAndUploadProfileImage,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.purpleButton,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.white,
                                width: 2,
                              ),
                            ),
                            child: isUploading
                                ? Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : Icon(
                                    Icons.camera_alt,
                                    size: 18,
                                    color: AppColors.white,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Tap to change profile picture',
                  style: context.text.bodySmall?.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // First Name
              Text(
                'First Name',
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              AppTextFormField(
                controller: firstNameController,
                labelText: 'First Name',
                validator: ValidationBuilder().required().build(),
              ),
              const SizedBox(height: 20),
              
              // Last Name
              Text(
                'Last Name',
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              AppTextFormField(
                controller: lastNameController,
                labelText: 'Last Name',
                validator: ValidationBuilder().required().build(),
              ),
              const SizedBox(height: 20),
              
              // Phone
              Text(
                'Phone Number',
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              AppTextFormField(
                controller: phoneController,
                labelText: 'Phone Number',
                textInputType: TextInputType.phone,
              ),
              const SizedBox(height: 20),
              
              // Location
              Text(
                'Location',
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              AppTextFormField(
                controller: locationController,
                labelText: 'Location',
                validator: ValidationBuilder().required().build(),
              ),
              const SizedBox(height: 40),
              
              // Save Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: AppOutlinedButton(
                  onPressed: _saveChanges,
                  text: 'Save Changes',
                  backgroundColor: AppColors.purpleButton,
                  textStyle: context.text.titleLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
