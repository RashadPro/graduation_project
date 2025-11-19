import 'package:cached_network_image/cached_network_image.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/core/routes/app_routes.dart';
import 'package:nudge/features/home/presentation/controllers/home_controller.dart';
import 'package:nudge/features/search/presentation/controllers/search_controller.dart'
    as search;

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final controller = Get.find<search.SearchController>();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _performSearch() {
    controller.searchUsers(Get.find<HomeController>().searchSearchController.text);
  }

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.white, // Top color (e.g., purple)
            AppColors.bottomScaffoldGradient, // Bottom color (e.g., deep blue)
          ],
        ),
      ),
      child: AppScaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          surfaceTintColor: AppColors.transparent,
          // backgroundColor: AppColors.transparent,
          title: Padding(
            padding: EdgeInsets.only(left: 5),
            child: Text(
              'Search',
              style: context.text.displaySmall?.copyWith(
                color: AppColors.titleColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          centerTitle: false,
        ),
        body: Column(
          children: [
            // Search Row
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
              ).copyWith(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: AppTextFormFieldWithoutLabel(
                      focusNode: _searchFocusNode,
                      controller: homeController.searchSearchController,
                      hintText: 'Search users by name or email',
                      onChanged: (value) {
                        if (value.length > 2) {
                          _performSearch();
                        } else if (value.isEmpty) {
                          controller.searchResults.clear();
                        }
                      },
                      hintStyle: context.text.bodyMedium!.copyWith(
                        fontSize: 14,
                        color: Color(0x80616679),
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Color(0xffeeeeee),
                            width: 1,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                      ),
                      prefixIcon: Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                  ),
                  HorizontalSpacing(12),
                  GestureDetector(
                    onTap: _performSearch,
                    child: Container(
                      padding: EdgeInsets.all(12),
                      height: 48,
                      decoration: BoxDecoration(
                        border: Border.all(color: Color(0xffeeeeee), width: 1),
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x80D3D1D8),
                            offset: Offset(0, 40),
                            blurRadius: 60,
                          ),
                        ],
                      ),
                      child: Assets.images.filterBar.svg(height: 21, width: 21),
                    ),
                  ),
                ],
              ),
            ),
            VerticalSpacing(19),
            Obx(() {
              if (controller.searchResults.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(left: 18, right: 18),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${controller.searchResults.length} results found',
                      style: context.text.titleSmall!.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.boldTextColor,
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
            VerticalSpacing(controller.searchResults.isNotEmpty ? 16 : 0),
            Expanded(
              child: Obx(() {
                if (controller.isSearching.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.searchResults.isNotEmpty) {
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 18)
                        .copyWith(bottom: 20 + context.devicePaddingBottom),
                    separatorBuilder: (_, __) => const VerticalSpacing(12),
                    itemCount: controller.searchResults.length,
                    itemBuilder: (_, i) {
                      final user = controller.searchResults[i];
                      final fullName = user['full_name'] ?? '';
                      final email = user['email'] ?? '';
                      final avatarUrl = user['avatar_url'];
                      final userId = user['id'];
                      
                      return GestureDetector(
                        onTap: () {
                          // Navigate to user profile
                          Get.toNamed(
                            AppRoutes.userProfile,
                            arguments: {
                              'userId': userId,
                              'userName': fullName,
                              'userEmail': email,
                            },
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFEEEEEE),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                // Profile Image
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.purpleButton.withOpacity(0.3),
                                      width: 2,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child: avatarUrl != null && avatarUrl.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: avatarUrl,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) => Container(
                                              color: AppColors.neutral100,
                                              child: const Center(
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                            ),
                                            errorWidget: (context, url, error) => Container(
                                              color: AppColors.neutral100,
                                              child: const Icon(
                                                Icons.person,
                                                size: 30,
                                                color: AppColors.neutral500,
                                              ),
                                            ),
                                          )
                                        : Container(
                                            color: AppColors.neutral100,
                                            child: const Icon(
                                              Icons.person,
                                              size: 30,
                                              color: AppColors.neutral500,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // User Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        fullName.isEmpty ? 'User' : fullName,
                                        style: context.text.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.boldTextColor,
                                          fontSize: 16,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        email,
                                        style: context.text.bodySmall?.copyWith(
                                          color: AppColors.neutral500,
                                          fontSize: 14,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                // Arrow Icon
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: AppColors.neutral400,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
                // Empty state
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search,
                        size: 80,
                        color: AppColors.neutral300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Search for users',
                        style: context.text.titleLarge?.copyWith(
                          color: AppColors.neutral500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter a name or email to find users',
                        style: context.text.bodyMedium?.copyWith(
                          color: AppColors.neutral400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }),
            ),
            // PageView for swipe + toggle
          ],
        ),
      ),
    );
  }
}
