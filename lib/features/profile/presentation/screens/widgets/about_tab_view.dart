import 'package:nudge/common/custom_style_chip.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/profile/presentation/controllers/profile_controller.dart';

class AboutTab extends StatelessWidget {
  const AboutTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();
    
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: 32,
      ).copyWith(bottom: context.devicePaddingBottom + 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Full Name",
            style: context.text.titleMedium!.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          VerticalSpacing(5),
          Obx(() {
            final firstName = controller.getProfileField('first_name', defaultValue: '');
            final lastName = controller.getProfileField('last_name', defaultValue: '');
            final fullName = '$firstName $lastName'.trim();
            
            return Text(
              fullName.isEmpty ? "Not set" : fullName,
              style: context.text.titleLarge!.copyWith(
                color: AppColors.titleColor,
              ),
            );
          }),
          VerticalSpacing(10),
          GreyDivider(),
          VerticalSpacing(20),
          Text(
            "Email",
            style: context.text.titleMedium!.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          VerticalSpacing(5),
          Obx(() {
            final email = controller.getProfileField('email', defaultValue: 'Not set');
            
            return Text(
              email,
              style: context.text.titleLarge!.copyWith(
                color: AppColors.titleColor,
              ),
            );
          }),
          VerticalSpacing(10),
          GreyDivider(),
          VerticalSpacing(20),
          Text(
            "Phone Number",
            style: context.text.titleMedium!.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          VerticalSpacing(5),
          Obx(() {
            final phone = controller.getProfileField('phone', defaultValue: 'Not set');
            
            return Text(
              phone,
              style: context.text.titleLarge!.copyWith(
                color: AppColors.titleColor,
              ),
            );
          }),
          VerticalSpacing(10),
          GreyDivider(),
          VerticalSpacing(20),
          Text(
            "Date of Birth",
            style: context.text.titleMedium!.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          VerticalSpacing(5),
          Obx(() {
            final dob = controller.getProfileField('date_of_birth', defaultValue: 'Not set');
            
            return Text(
              dob,
              style: context.text.titleLarge!.copyWith(
                color: AppColors.titleColor,
              ),
            );
          }),
          VerticalSpacing(10),
          GreyDivider(),
          VerticalSpacing(20),
          Text(
            "Location",
            style: context.text.titleMedium!.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          VerticalSpacing(5),
          Obx(() {
            final location = controller.profileData.value?['location'];
            String locationText = "Not set";
            
            if (location != null && location is Map) {
              locationText = location['address']?.toString() ?? 
                            location['city']?.toString() ?? 
                            "Not set";
            }
            
            return Text(
              locationText,
              style: context.text.titleLarge!.copyWith(
                color: AppColors.titleColor,
              ),
            );
          }),
          VerticalSpacing(10),
          GreyDivider(),
          VerticalSpacing(20),
          Text(
            "Interests",
            style: context.text.titleMedium!.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          VerticalSpacing(5),
          Obx(() {
            final interests = controller.profileData.value?['interests'];
            List<String> interestsList = [];
            
            if (interests != null && interests is List) {
              interestsList = interests.map((e) => e.toString()).toList();
            }
            
            if (interestsList.isEmpty) {
              return Text(
                "No interests added",
                style: context.text.titleLarge!.copyWith(
                  color: AppColors.neutral600,
                ),
              );
            }
            
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: interestsList.map((interest) => 
                CustomStyledChip(label: interest)
              ).toList(),
            );
          }),
          VerticalSpacing(100),
        ],
      ),
    );
  }
}
