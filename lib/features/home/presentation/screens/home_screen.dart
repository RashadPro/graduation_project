import 'package:flutter/services.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nudge/core/config/supabase_config.dart';
import 'package:nudge/features/connect_request/presentation/screens/connect_request_screen.dart';
import 'package:nudge/features/favourite_events/presentation/controllers/favourite_events_bindings.dart';
import 'package:nudge/features/home/presentation/controllers/home_controller.dart';
import 'package:nudge/features/home/presentation/screens/event_tab_screen.dart';
import 'package:nudge/features/home/presentation/screens/widgets/all_tab_data.dart';
import 'package:nudge/features/home/presentation/screens/widgets/tab_button.dart';
import 'package:nudge/features/places/presentation/screens/places_screen.dart';
import 'package:nudge/features/places/presentation/controllers/places_bindings.dart';
import 'package:nudge/features/services/presentation/screens/services_screen.dart';
import 'package:nudge/features/profile/presentation/screens/user_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final controller = Get.find<HomeController>();
  int selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();

    FavouriteEventsInitializer.destroy();
    FavouriteEventsInitializer.initialize();
    
    // Initialize PlacesController
    PlacesInitializer.destroy();
    PlacesInitializer.initialize();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          systemNavigationBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.light,
          statusBarColor: AppColors.transparent,
        ),
      );
    });
  }

  @override
  void dispose() {
    PlacesInitializer.destroy();
    super.dispose();
  }

  Future<Map<String, dynamic>?> _getUserProfile() async {
    try {
      final user = SupabaseConfig.client.auth.currentUser;
      if (user == null) return null;

      final response = await SupabaseConfig.client
          .from('profiles')
          .select('first_name, last_name, email, profile_image')
          .eq('id', user.id)
          .single();

      return response;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      child: AppScaffold(
        body: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: EdgeInsets.only(
                    left: 24,
                    top: 29,
                    bottom: 33,
                    right: 24,
                  ).copyWith(top: context.devicePaddingTop),
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryContainerColor,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
               
                    // crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Center(
                              child: FutureBuilder<Map<String, dynamic>?>(
                                future: _getUserProfile(),
                                builder: (context, snapshot) {
                                  final profile = snapshot.data;
                                  final firstName = profile?['first_name'] ?? '';
                                  final lastName = profile?['last_name'] ?? '';
                                  final fullName = '$firstName $lastName'.trim();
                                  final displayName = fullName.isEmpty 
                                      ? (profile?['email']?.split('@')[0] ?? 'User')
                                      : fullName;
                                  final profileImage = profile?['profile_image'];

                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Profile Image
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withOpacity(0.3),
                                            width: 2,
                                          ),
                                        ),
                                        child: ClipOval(
                                          child: profileImage != null && profileImage.isNotEmpty
                                              ? CachedNetworkImage(
                                                  imageUrl: profileImage,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) => Container(
                                                    color: Colors.white.withOpacity(0.2),
                                                    child: const Center(
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                                      ),
                                                    ),
                                                  ),
                                                  errorWidget: (context, url, error) => Container(
                                                    color: Colors.white.withOpacity(0.2),
                                                    child: const Icon(
                                                      Icons.person,
                                                      color: Colors.white,
                                                      size: 24,
                                                    ),
                                                  ),
                                                )
                                              : Container(
                                                  color: Colors.white.withOpacity(0.2),
                                                  child: const Icon(
                                                    Icons.person,
                                                    color: Colors.white,
                                                    size: 24,
                                                  ),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      // User Name
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Welcome back,',
                                            style: context.text.bodySmall?.copyWith(
                                              color: AppColors.textColor300,
                                              fontWeight: FontWeight.w400,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            displayName,
                                            style: context.text.labelLarge?.copyWith(
                                              color: AppColors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: SizedBox(
                              width: 35,
                              height: 35,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned.fill(
                                    child: Material(
                                      color: Colors.white10,
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () {
                                          Get.to(const ConnectRequestScreen());
                                        },
                                        child: Center(
                                          child: Assets.images.notification.svg(
                                            colorFilter: const ColorFilter.mode(
                                              Colors.white,
                                              BlendMode.srcIn,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: -2,
                                    top: -2,
                                    child: Obx(() {
                                      final count = controller.pendingRequestsCount.value;
                                      if (count <= 0) return const SizedBox.shrink();
                                      return Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: const Color(0xFF0A653A),
                                            width: 2,
                                          ),
                                        ),
                                        child: Text(
                                          count > 99 ? '99+' : '$count',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                         
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: -15,
                  left: 26,
                  child: TabButton(
                    ontap: () {},
                    onTabSelected: (index) {
                      setState(() {
                        selectedTabIndex = index;
                      });
                    },
                  ),
                ),
              ],
            ),
            Container(color: Colors.transparent, height: 15),
            Expanded(
              child: Obx(() {
                if (controller.userSearchResults.isNotEmpty) {
                  return Container(
                    color: AppColors.white,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(18),
                      separatorBuilder: (_, __) => const Divider(),
                      itemCount: controller.userSearchResults.length,
                      itemBuilder: (_, i) {
                        final user = controller.userSearchResults[i];
                        final fullName = user['full_name'] ?? '';
                        final email = user['email'] ?? '';
                        final avatarUrl = user['avatar_url'];
                        return ListTile(
                          onTap: () {
                            Get.to(() => UserProfileScreen(
                                  userId: user['id'],
                                  name: fullName,
                                  email: email,
                                  profileImage: avatarUrl,
                                ));
                          },
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                                ? NetworkImage(avatarUrl)
                                : null,
                            child: avatarUrl == null || avatarUrl.isEmpty
                                ? const Icon(Icons.person, size: 30)
                                : null,
                          ),
                          title: Text(
                            fullName.isEmpty ? 'User' : fullName,
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.titleColor,
                            ),
                          ),
                          subtitle: Text(
                            email,
                            style: context.text.titleSmall?.copyWith(
                              color: AppColors.subTitle,
                            ),
                          ),
                          trailing: ElevatedButton(
                            onPressed: () {
                              controller.sendConnectionRequest(user['id']);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.foundationPrimary500,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                            ),
                            child: Text(
                              'Connect',
                              style: context.text.titleSmall?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
                return SingleChildScrollView(
                  child: Column(
                    children: [
                    if (selectedTabIndex == 0)
                    if (selectedTabIndex == 0) SizedBox(height: 20),
                    if (selectedTabIndex == 0) AllTabData(),
                    if (selectedTabIndex == 1) EventTabScreen(),
                    if (selectedTabIndex == 2) PlacesScreen(),
                      if (selectedTabIndex == 3) ServicesScreen(),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
