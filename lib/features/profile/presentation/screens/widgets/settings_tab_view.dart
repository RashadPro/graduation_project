import 'package:nudge/common/bottom_modal_sheet.dart';
import 'package:nudge/core/constants/app_success_screen.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nudge/features/profile/presentation/screens/widgets/setting_tile.dart';
import 'package:nudge/features/admin/data/services/housing_service.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final housingService = HousingService();
    
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 32).copyWith(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Admin Section - Only visible for admins
          FutureBuilder<bool>(
            future: housingService.isAdmin(),
            builder: (context, snapshot) {
              if (snapshot.data == true) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Admin',
                      style: context.text.titleLarge!.copyWith(
                        color: AppColors.purpleButton,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    VerticalSpacing(12),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.purpleButton.withOpacity(0.1),
                            AppColors.primary200.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.purpleButton.withOpacity(0.3),
                        ),
                      ),
                      child: ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.purpleButton.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.admin_panel_settings,
                            color: AppColors.purpleButton,
                          ),
                        ),
                        title: Text(
                          'Admin Dashboard',
                          style: AppTextStyles.bodyLGRegular.copyWith(
                            color: AppColors.purpleButton,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Manage housing listings',
                          style: context.text.bodySmall?.copyWith(
                            color: AppColors.neutral500,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          color: AppColors.purpleButton,
                          size: 16,
                        ),
                        onTap: () {
                          Get.toNamed(AppRoutes.adminDashboard);
                        },
                      ),
                    ),
                    VerticalSpacing(24),
                  ],
                );
              }
              return SizedBox.shrink();
            },
          ),
          
          Text(
            'Account Settings',
            style: context.text.titleLarge!.copyWith(
              color: AppColors.color8C9399,
              fontWeight: FontWeight.w500,
            ),
          ),
          VerticalSpacing(12),
          SettingTile(
            title: 'Edit profile',
            onTap: () {
              // EditProfileInitializer.destroy();
              // EditProfileInitializer.initialize();
              // NavigationHelper.navigateWithFadeTransition(
              //   context,
              //   const EditProfileScreen(),
              // );
              Get.toNamed(AppRoutes.editProfile);
            },
          ),
          SettingTile(
            title: 'Account Privacy',
            onTap: () {
              Get.toNamed(AppRoutes.accountPrivacy);
            },
          ),
          SettingTile(
            title: 'Change password',
            onTap: () {
              Get.toNamed(AppRoutes.changePassword);
            },
          ),
          SettingTile(
            title: 'Push Notifications',
            onTap: () {
              Get.toNamed(AppRoutes.pushNotification);
            },
          ),
          SettingTile(
            title: 'Email Notifications',
            onTap: () {
              Get.toNamed(AppRoutes.emailNotification);
            },
          ),
          // const VerticalSpacing(24),
          VerticalSpacing(12),
          Text(
            'More',
            style: context.text.titleLarge!.copyWith(
              color: AppColors.color8C9399,
              fontWeight: FontWeight.w500,
            ),
          ),
          VerticalSpacing(12),
          SettingTile(
            title: 'Invite Friends',
            onTap: () {
              Get.toNamed(AppRoutes.inviteFriends);
            },
          ),
          VerticalSpacing(12),
          SettingTile(
            title: 'Privacy policy',
            onTap: () {
              Get.toNamed(AppRoutes.privacyPolicy);
            },
          ),
          SettingTile(
            title: 'Terms and conditions',
            onTap: () {
              Get.toNamed(AppRoutes.termsAndConditions);
            },
          ),
          SettingTile(
            title: 'FAQ',
            onTap: () {
              // FaqsInitializer.destroy();
              // FaqsInitializer.initialize();
              // NavigationHelper.navigateWithFadeTransition(
              //   context,
              //   const FaqsScreen(),
              // );
              Get.toNamed(AppRoutes.faqs);
            },
          ),
          SettingTile(
            title: 'Help',
            onTap: () {
              Get.toNamed(AppRoutes.help);
            },
          ),

          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Logout',
              style: AppTextStyles.bodyLGRegular.copyWith(
                color: AppColors.primary500,
              ),
            ),
            onTap: () {
              showCustomConfirmationBottomSheet(
                context: context,
                title: 'Log Out?',
                description:
                    'Are you sure you want to log out of your account?',
                confirmText: 'LOG OUT',
                onConfirm: () async {
                  await authController.signOut();
                  Get.offAllNamed(AppRoutes.loginPage);
                },
              );
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Delete Account',
              style: AppTextStyles.bodyLGRegular.copyWith(
                color: AppColors.error500,
              ),
            ),
            onTap: () {
              showCustomConfirmationBottomSheet(
                context: context,
                title: 'Delete Account?',
                description:
                    'Once your account is deleted, all your data will be permanently removed.',
                confirmText: 'DELETE ACCOUNT',
                onConfirm: () {
                  Get.offNamed(
                    AppRoutes.successParam,
                    arguments: AppSuccessScreenParam(
                      title: 'Account Deleted',
                      subtitle:
                          'Your account has been successfully deleted! You can exit the app.',
                      image: Assets.images.successMark.path,
                      buttonText: 'EXIT',
                      onPressed: (context) {
                        Get.offNamed(AppRoutes.main);
                      },
                    ),
                  );
                },
              );
            },
          ),
          VerticalSpacing(100),
        ],
      ),
    );
  }
}
