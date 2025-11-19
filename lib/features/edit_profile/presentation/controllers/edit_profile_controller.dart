import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/edit_profile/data/source/edit_profile_remote_source.dart';
import 'package:nudge/features/profile/presentation/controllers/profile_controller.dart';

class EditProfileController extends GetxController {
  EditProfileController({required this.remoteSource});

  final EditProfileRemoteSource remoteSource;
  final ProfileController _profileController = Get.find<ProfileController>();

  late TextEditingController emailController;
  late TextEditingController nameController;
  late TextEditingController phoneNumberController;
  late TextEditingController dobController;
  late TextEditingController locationController;

  final GlobalKey<FormState> formkey = GlobalKey<FormState>();
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  void _loadUserData() {
    // Load data from ProfileController
    final firstName = _profileController.getProfileField('first_name', defaultValue: '');
    final lastName = _profileController.getProfileField('last_name', defaultValue: '');
    final fullName = '$firstName $lastName'.trim();
    
    final email = _profileController.getProfileField('email', defaultValue: '');
    final phone = _profileController.getProfileField('phone', defaultValue: '');
    final dob = _profileController.getProfileField('date_of_birth', defaultValue: '');
    
    final location = _profileController.profileData.value?['location'];
    String locationText = '';
    if (location != null && location is Map) {
      locationText = location['address']?.toString() ?? '';
    }

    // Initialize controllers with current data
    nameController = TextEditingController(text: fullName);
    emailController = TextEditingController(text: email);
    phoneNumberController = TextEditingController(text: phone);
    dobController = TextEditingController(text: dob);
    locationController = TextEditingController(text: locationText);
  }

  Future<void> saveChanges() async {
    try {
      isLoading.value = true;
      
      // Split name into first and last
      final nameParts = nameController.text.trim().split(' ');
      final firstName = nameParts.isNotEmpty ? nameParts.first : '';
      final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
      
      // Update profile
      final success = await _profileController.updateUserProfile({
        'first_name': firstName,
        'last_name': lastName,
        'phone': phoneNumberController.text.trim(),
        'date_of_birth': dobController.text.trim(),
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
        
        await Future.delayed(const Duration(milliseconds: 500));
        Get.back();
      } else {
        Get.snackbar(
          'Error',
          'Failed to update profile. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred while updating profile.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    nameController.dispose();
    phoneNumberController.dispose();
    dobController.dispose();
    locationController.dispose();

    super.onClose();
  }
}
