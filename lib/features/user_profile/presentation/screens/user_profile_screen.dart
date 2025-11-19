import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:nudge/common/bottom_modal_sheet.dart';
import 'package:nudge/common/custom_style_chip.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/chat/presentation/screens/chat_conversation_screen.dart';
import 'package:nudge/features/user_profile/presentation/controllers/user_profile_controller.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({
    super.key,
    required this.userId,
    this.userName,
    this.userEmail,
  });

  final String userId;
  final String? userName;
  final String? userEmail;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late UserProfileController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<UserProfileController>();
    _controller.checkConnectionStatus(widget.userId);
    _controller.loadUserProfile(widget.userId);
  }

  void _navigateToChat() {
    // Get user info
    final firstName = _controller.getProfileField('first_name', defaultValue: '');
    final lastName = _controller.getProfileField('last_name', defaultValue: '');
    final fullName = '$firstName $lastName'.trim();
    final userName = fullName.isEmpty ? (widget.userName ?? "User") : fullName;
    final profileImage = _controller.getProfileField('profile_image');
    
    // Navigate to chat conversation screen
    Get.to(
      () => ChatConversationScreen(
        name: userName,
        profileImage: profileImage,
        otherUserId: widget.userId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.titleColor),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Profile',
          style: context.text.titleLarge?.copyWith(
            color: AppColors.titleColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (_controller.isLoading.value && _controller.userProfile.value == null) {
          return Center(child: CircularProgressIndicator());
        }
        
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                VerticalSpacing(24),
                // Profile Image
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.purpleButton.withOpacity(0.3),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.purpleButton.withOpacity(0.2),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: _controller.getProfileField('profile_image').isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: _controller.getProfileField('profile_image'),
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: AppColors.neutral100,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.purpleButton,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: AppColors.neutral100,
                              child: Icon(
                                Icons.person,
                                size: 60,
                                color: AppColors.neutral500,
                              ),
                            ),
                          )
                        : Container(
                            color: AppColors.neutral100,
                            child: Icon(
                              Icons.person,
                              size: 60,
                              color: AppColors.neutral500,
                            ),
                          ),
                  ),
                ),
                VerticalSpacing(20),
                // Name
                Text(
                  () {
                    final firstName = _controller.getProfileField('first_name', defaultValue: '');
                    final lastName = _controller.getProfileField('last_name', defaultValue: '');
                    final fullName = '$firstName $lastName'.trim();
                    return fullName.isEmpty ? (widget.userName ?? "User") : fullName;
                  }(),
                  style: context.text.displaySmall!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.titleColor,
                    fontSize: 24,
                  ),
                  textAlign: TextAlign.center,
                ),
                VerticalSpacing(8),
                // Location
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: AppColors.neutral500,
                    ),
                    SizedBox(width: 4),
                    Text(
                      () {
                        final location = _controller.userProfile.value?['location'];
                        if (location != null && location is Map) {
                          return location['address']?.toString() ?? 
                                location['city']?.toString() ?? 
                                "Location not set";
                        }
                        return widget.userEmail ?? "Location not set";
                      }(),
                      style: context.text.titleMedium!.copyWith(
                        fontSize: 14,
                        color: AppColors.neutral500,
                      ),
                    ),
                  ],
                ),
                VerticalSpacing(19),
                Obx(() {
                  final status = _controller.connectionStatus.value;
                  final isLoading = _controller.isLoading.value;

                  if (isLoading) {
                    return CircularProgressIndicator();
                  }

                  // If already friends (accepted connection)
                  if (status == 'accepted') {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _navigateToChat,
                              icon: Assets.images.messageCircle.svg(
                                height: 20,
                                width: 20,
                                colorFilter: ColorFilter.mode(
                                  AppColors.white,
                                  BlendMode.srcIn,
                                ),
                              ),
                              label: Text(
                                "Message",
                                style: context.text.titleMedium!.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.purpleButton,
                                padding: EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                                shadowColor: AppColors.purpleButton.withOpacity(0.3),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.red.shade300,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              onPressed: () => _controller.removeConnection(widget.userId),
                              icon: Icon(
                                Icons.person_remove_outlined,
                                color: Colors.red.shade400,
                              ),
                              tooltip: 'Remove Connection',
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // If pending request
                  if (status == 'pending') {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.schedule,
                              color: Colors.grey.shade600,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Request Sent",
                              style: context.text.titleMedium!.copyWith(
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // If no connection, show Connect button
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await _controller.sendConnectionRequest(widget.userId);
                          if (mounted) {
                            await showBottomSheetForSent(
                              context: context,
                              title: 'Connection Request Sent',
                              description:
                                  'Connection request sent. You\'ll be notified when they respond.',
                            );
                          }
                        },
                        icon: Icon(
                          Icons.person_add_outlined,
                          color: AppColors.white,
                        ),
                        label: Text(
                          "Connect",
                          style: context.text.titleMedium!.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.purpleButton,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                          shadowColor: AppColors.purpleButton.withOpacity(0.3),
                        ),
                      ),
                    ),
                  );
                }),
                VerticalSpacing(24),
                // Status Section
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  margin: EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.neutral50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.neutral300,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 20,
                            color: AppColors.purpleButton,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Status",
                            style: context.text.titleLarge!.copyWith(
                              color: AppColors.titleColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      VerticalSpacing(12),
                      Text(
                        _controller.getProfileField('status').isEmpty 
                            ? "No status added" 
                            : _controller.getProfileField('status'),
                        style: context.text.bodyLarge!.copyWith(
                          color: AppColors.neutral700,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                VerticalSpacing(16),
                // Interests Section
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  margin: EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.neutral50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.neutral300,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.interests_outlined,
                            size: 20,
                            color: AppColors.purpleButton,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Interests",
                            style: context.text.titleLarge!.copyWith(
                              color: AppColors.titleColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      VerticalSpacing(12),
                      () {
                        final interests = _controller.userProfile.value?['interests'];
                        List<String> interestsList = [];
                        
                        if (interests != null && interests is List) {
                          interestsList = interests.map((e) => e.toString()).toList();
                        }
                        
                        if (interestsList.isEmpty) {
                          return Text(
                            "No interests added",
                            style: context.text.bodyMedium!.copyWith(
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
                      }(),
                    ],
                  ),
                ),
                VerticalSpacing(32),
              ],
            ),
          ),
        );
      }),
    );
  }
}
