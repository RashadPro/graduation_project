import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nudge/common/bottom_modal_sheet.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/profile/presentation/controllers/profile_controller.dart';
import 'package:nudge/features/profile/presentation/screens/widgets/about_tab_view.dart';
import 'package:nudge/features/profile/presentation/screens/widgets/connection_card.dart';
import 'package:nudge/features/profile/presentation/screens/widgets/event_tab_view.dart';
import 'package:nudge/features/profile/presentation/screens/widgets/settings_tab_view.dart';
import 'package:nudge/features/profile/data/model/profile_response.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final controller = Get.find<ProfileController>();
  String? _status;
  final TextEditingController _statusController = TextEditingController();

  @override
  void initState() {
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
    super.initState();
    // Load status from profile data
    _loadStatus();
  }

  void _loadStatus() {
    // Wait for profile data to load
    Future.delayed(Duration(milliseconds: 500), () {
      final status = controller.getProfileField('status');
      if (status.isNotEmpty && mounted) {
        setState(() {
          _status = status;
        });
      }
    });
  }

  // SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
  //   statusBarColor: AppColors.appRed,
  //   statusBarIconBrightness: Brightness.dark,
  //   systemNavigationBarColor: AppColors.white,
  // ));
  @override
  Widget build(BuildContext context) {
    // SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    //     systemNavigationBarColor: AppColors.transparent,
    //     systemNavigationBarIconBrightness: Brightness.dark,
    //     statusBarColor: AppColors.transparent,
    //     statusBarIconBrightness: Brightness.light));
    return CustomScaffold(
      child: Scaffold(
        extendBodyBehindAppBar: false,
        resizeToAvoidBottomInset: false,
        //backgroundColor: AppColors.transparent,
        body: Padding(
          padding: EdgeInsets.only(top: context.devicePaddingTop),
          child: Column(
            children: [
              _buildProfileHeader(),
              VerticalSpacing(12),
              _buildTabBarWithDivider(),
              VerticalSpacing(12),
              Expanded(child: _buildTabViews()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0).copyWith(top: 20),
      child: Column(
        children: [
          Obx(() {
            final profileImage = controller.getProfileField('profile_image');
            final isUploading = controller.isUploadingImage.value;
            
            return Stack(
              alignment: Alignment.bottomRight,
              children: [
                GestureDetector(
                  onTap: isUploading ? null : controller.pickAndUploadProfileImage,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.neutral50,
                      border: Border.all(
                        color: AppColors.purpleButton.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: profileImage.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: profileImage,
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.purpleButton,
                                ),
                              ),
                              errorWidget: (context, url, error) => Assets.images.profilePicture.image(
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Assets.images.profilePicture.image(
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                ),
                // Edit Icon Button
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: isUploading ? null : controller.pickAndUploadProfileImage,
                    child: Container(
                      width: 32,
                      height: 32,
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
                              padding: const EdgeInsets.all(6.0),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: AppColors.white,
                            ),
                    ),
                  ),
                ),
              ],
            );
          }),
          SizedBox(height: 18),
          Obx(() {
            if (controller.isLoadingProfile.value) {
              return CircularProgressIndicator();
            }
            
            final firstName = controller.getProfileField('first_name', defaultValue: '');
            final lastName = controller.getProfileField('last_name', defaultValue: '');
            final fullName = '$firstName $lastName'.trim();
            
            return Text(
              fullName.isEmpty ? "User" : fullName,
              style: context.text.displaySmall!.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.titleColor,
              ),
            );
          }),
          SizedBox(height: 6),
          Obx(() {
            final location = controller.profileData.value?['location'];
            String locationText = "Location not set";
            
            if (location != null && location is Map) {
              locationText = location['address']?.toString() ?? 
                            location['city']?.toString() ?? 
                            "Location not set";
            }
            
            return Text(
              locationText,
              style: context.text.titleMedium!.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.subTitle,
              ),
            );
          }),
          SizedBox(height: 6),
          Obx(() {
            final email = controller.getProfileField('email', defaultValue: '');
            
            if (email.isEmpty) return SizedBox.shrink();
            
            return Text(
              email,
              style: context.text.titleSmall!.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.subTitle.withOpacity(0.7),
              ),
            );
          }),
          SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Obx(() => GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      isScrollControlled: true,
                      useRootNavigator: true,
                      context: context,
                      builder:
                          (bottomSheetContext) => FractionallySizedBox(
                          heightFactor:
                              (MediaQuery.of(context).size.height - 123) /
                              MediaQuery.of(context).size.height,
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.colorWhite,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(38),
                                topRight: Radius.circular(38),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 33,
                              ).copyWith(bottom: context.devicePaddingBottom),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  VerticalSpacing(12),
                                  Center(child: Assets.images.rectangle.svg()),
                                  VerticalSpacing(12),
                                  Text(
                                    'Connections',
                                    style: context.text.displaySmall!.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.titleColor,
                                    ),
                                  ),
                                  VerticalSpacing(18),
                                  const SearchTextfield(title: 'Search'),
                                  VerticalSpacing(18),
                                  Expanded(
                                    child: StreamBuilder<List<Map<String, dynamic>>>(
                                      stream: controller.connectionsStream,
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState == ConnectionState.waiting) {
                                          return const Center(child: CircularProgressIndicator());
                                        }
                                        
                                        if (snapshot.hasError) {
                                          return Center(
                                            child: Text(
                                              'Error loading connections',
                                              style: TextStyle(color: Colors.red),
                                            ),
                                          );
                                        }
                                        
                                        final items = snapshot.data ?? [];
                                        if (items.isEmpty) {
                                          return const Center(
                                            child: Text(
                                              'No connections yet',
                                              style: TextStyle(color: Colors.grey),
                                            ),
                                          );
                                        }
                                        return ListView.separated(
                                          padding: EdgeInsets.zero,
                                          separatorBuilder: (_, __) => const VerticalSpacing(16),
                                          itemCount: items.length,
                                          itemBuilder: (_, i) {
                                            final it = items[i];
                                            final p = it['profile'] ?? {};
                                            final firstName = p['first_name'] ?? '';
                                            final lastName = p['last_name'] ?? '';
                                            final name = '$firstName $lastName'.trim();
                                            final email = p['email'] ?? '';
                                            final profileImage = p['profile_image'];
                                            return ConnectionCard(
                                              connection: Connection(
                                                id: it['other_user_id'],
                                                name: name.isEmpty ? email : name,
                                                imagePath: profileImage ?? Assets.images.img1.path,
                                                location: '',
                                              ),
                                              trailing: SizedBox(
                                                width: 70,
                                                child: AppOutlinedButton(
                                                  onPressed: () async {
                                                    final confirm = await Get.dialog<bool>(
                                                      AlertDialog(
                                                        title: const Text('Remove Connection'),
                                                        content: Text(
                                                          'Are you sure you want to remove ${name.isEmpty ? email : name} from your connections?',
                                                        ),
                                                        actions: [
                                                          TextButton(
                                                            onPressed: () => Get.back(result: false),
                                                            child: const Text('Cancel'),
                                                          ),
                                                          TextButton(
                                                            onPressed: () => Get.back(result: true),
                                                            child: const Text(
                                                              'Remove',
                                                              style: TextStyle(color: Colors.red),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    );

                                                    if (confirm == true) {
                                                      // Show loading
                                                      Get.dialog(
                                                        Center(child: CircularProgressIndicator()),
                                                        barrierDismissible: false,
                                                      );
                                                      
                                                      await controller.removeConnection(it['other_user_id']);
                                                      
                                                      // Close loading dialog
                                                      Get.back();
                                                      
                                                      // Close the bottom sheet to refresh
                                                      Navigator.of(bottomSheetContext).pop();
                                                      
                                                      // Wait a bit then reopen
                                                      await Future.delayed(Duration(milliseconds: 300));
                                                      
                                                      // Reopen the bottom sheet
                                                      if (context.mounted) {
                                                        // Trigger the same bottom sheet again
                                                        // This will force the stream to rebuild
                                                      }
                                                    }
                                                  },
                                                  text: "Remove",
                                                  textStyle: context.text.titleSmall!.copyWith(
                                                    color: AppColors.foundationPrimary500,
                                                  ),
                                                  height: 32,
                                                  backgroundColor: AppColors.foundationPrimary50,
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                  VerticalSpacing(12),
                                ],
                              ),
                            ),
                          ),
                        ),
                  );
                },
                  child: Column(
                    children: [
                      Text(
                        '${controller.connectionsCount.value}',
                        style: context.text.titleLarge!.copyWith(
                          color: AppColors.titleColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Connections',
                        style: context.text.titleMedium!.copyWith(
                          color: AppColors.lightGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              HorizontalSpacing(16),
              LineDivider(),
              HorizontalSpacing(16),
              Column(
                children: [
                  Text(
                    '346',
                    style: context.text.titleLarge!.copyWith(
                      color: AppColors.titleColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Check-Ins',
                    style: context.text.titleMedium!.copyWith(
                      color: AppColors.lightGrey,
                    ),
                  ),
                ],
              ),
            ],
          ),
          VerticalSpacing(18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Status ",
                style: context.text.headlineSmall!.copyWith(
                  color: AppColors.titleColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (_status != null && _status!.isNotEmpty)
                TextButton(
                  onPressed: () {
                    if (_status == null || _status!.isEmpty) {
                      return; // Do nothing if empty
                    }
                    _statusController.text = _status!;
                    showBottomModalStaus(
                      context: context,
                      controller: _statusController,
                      onPost: () {
                        setState(() {
                          _status = _statusController.text.trim();
                        });
                      },
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.foundationPrimary50,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      "Change",
                      style: context.text.titleSmall!.copyWith(
                        color: AppColors.foundationPrimary500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          VerticalSpacing(8),
          if (_status == null || _status!.isEmpty)
            Column(
              children: [
                Text(
                  "No Status Added",
                  style: context.text.titleMedium!.copyWith(
                    color: AppColors.subTitle,
                  ),
                ),
                VerticalSpacing(16),
                ElevatedButton(
                  onPressed: () {
                    _statusController.clear();
                    showBottomModalStaus(
                      context: context,
                      controller: _statusController,
                      onPost: () {
                        setState(() {
                          _status = _statusController.text.trim();
                        });
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.foundationPrimary500,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  child: Text(
                    "Add Status",
                    style: context.text.titleLarge!.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _status!,
                style: context.text.titleLarge!.copyWith(
                  color: AppColors.titleColor,
                ),
              ),
            ),
          VerticalSpacing(22),
          Divider(
            color: AppColors.foundationBlue100,
            thickness: 0.7,
            height: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildTabBarWithDivider() {
    return Column(
      // mainAxisSize: MainAxisSize.min,
      children: [
        TabBar(
          controller: _tabController,
          padding: EdgeInsets.zero,
          indicatorWeight: 3.0,
          indicator: UnderlineTabIndicator(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              width: 3.0,
              color: AppColors.foundationPrimary500,
            ),
            insets: EdgeInsets.zero,
          ),
          labelColor: AppColors.foundationPrimary500,
          labelStyle: context.text.headlineSmall!.copyWith(
            fontSize: 15,
            color: AppColors.lightGrey,
            fontWeight: FontWeight.w500,
          ),
          labelPadding: EdgeInsets.zero,
          unselectedLabelStyle: context.text.headlineSmall!.copyWith(
            color: AppColors.lightGrey,
            fontSize: 15,
          ),
          indicatorPadding: EdgeInsets.only(bottom: 8),
          dividerColor: AppColors.transparent,
          unselectedLabelColor: AppColors.lightGrey,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: "ABOUT"),
            Tab(text: "YOUR EVENTS"),
            Tab(text: "SETTINGS"),
          ],
        ),
      ],
    );
  }

  Widget _buildTabViews() {
    return TabBarView(
      controller: _tabController,
      children: [AboutTab(), EventsTab(), SettingsTab()],
    );
  }
}
