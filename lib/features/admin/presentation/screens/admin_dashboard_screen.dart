import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/core/routes/app_routes.dart';
import 'package:nudge/features/admin/data/services/admin_service.dart';
import 'package:nudge/features/admin/presentation/controllers/admin_housing_controller.dart';
import 'package:nudge/features/admin/presentation/screens/housing_list_screen.dart';
import 'package:nudge/features/admin/presentation/screens/manage_services_screen.dart';
import 'package:nudge/features/admin/presentation/screens/manage_housing_screen.dart';
import 'package:nudge/features/admin/presentation/screens/manage_users_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller exists
    final controller = Get.isRegistered<AdminHousingController>()
        ? Get.find<AdminHousingController>()
        : Get.put(AdminHousingController());
    
    final adminService = AdminService();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Obx(() {
          if (!controller.isAdmin.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 80,
                    color: AppColors.neutral300,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Access Denied',
                    style: context.text.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.titleColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'You need admin privileges to access this page',
                    style: context.text.bodyLarge?.copyWith(
                      color: AppColors.neutral500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purpleButton,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Go Back',
                      style: context.text.titleMedium?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 120,
                floating: false,
                pinned: true,
                backgroundColor: AppColors.purpleButton,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    'Admin Dashboard',
                    style: context.text.titleLarge?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.purpleButton,
                          AppColors.purpleButton.withOpacity(0.8),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Welcome Card
                    _buildWelcomeCard(context),
                    const SizedBox(height: 24),

                    // Stats Cards
                    _buildStatsSection(context, controller, adminService),
                    const SizedBox(height: 24),

                    // Quick Actions
                    Text(
                      'Quick Actions',
                      style: context.text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.titleColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildQuickActions(context),
                    const SizedBox(height: 32),

                    // Recent Housing
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Housing',
                          style: context.text.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.titleColor,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Get.to(() => const HousingListScreen()),
                          child: Text(
                            'View All',
                            style: context.text.titleMedium?.copyWith(
                              color: AppColors.purpleButton,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildRecentHousing(context, controller),
                  ]),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.purpleButton.withOpacity(0.1),
            AppColors.primary200.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.purpleButton.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.purpleButton.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.admin_panel_settings,
              size: 40,
              color: AppColors.purpleButton,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Back, Admin!',
                  style: context.text.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage users, housing & more',
                  style: context.text.bodyMedium?.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, AdminHousingController controller, AdminService adminService) {
    return Column(
      children: [
        // User Stats Row
        FutureBuilder<Map<String, dynamic>>(
          future: adminService.getUserStats(),
          builder: (context, snapshot) {
            final stats = snapshot.data ?? {'total': 0, 'verified': 0, 'admins': 0};
            return Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    icon: Icons.people,
                    title: 'Total Users',
                    value: stats['total'].toString(),
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    context,
                    icon: Icons.verified_user,
                    title: 'Verified',
                    value: stats['verified'].toString(),
                    color: Colors.green,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        // Housing Stats Row
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.home_work,
                title: 'Total Housing',
                value: controller.housingList.length.toString(),
                color: AppColors.purpleButton,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.check_circle,
                title: 'Available',
                value: controller.housingList.where((h) => h.available).length.toString(),
                color: AppColors.appGreen,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            value,
            style: context.text.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: context.text.bodyMedium?.copyWith(
              color: AppColors.neutral500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildActionCard(
          context,
          icon: Icons.business,
          title: 'Manage Services',
          color: const Color(0xFF4A90E2),
          onTap: () => Get.to(() => const ManageServicesScreen()),
        ),
        _buildActionCard(
          context,
          icon: Icons.home,
          title: 'Manage Housing',
          color: const Color(0xFF34C759),
          onTap: () => Get.to(() => const ManageHousingScreen()),
        ),
        _buildActionCard(
          context,
          icon: Icons.people,
          title: 'Manage Users',
          color: const Color(0xFFFF9500),
          onTap: () => Get.to(() => const ManageUsersScreen()),
        ),
        _buildActionCard(
          context,
          icon: Icons.event,
          title: 'Manage Events',
          color: const Color(0xFF5856D6),
          onTap: () => Get.toNamed(AppRoutes.adminEvents),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(height: 12),
            Text(
              title,
              style: context.text.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.titleColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentHousing(BuildContext context, AdminHousingController controller) {
    if (controller.isLoading.value) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (controller.housingList.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(
              Icons.home_outlined,
              size: 60,
              color: AppColors.neutral300,
            ),
            const SizedBox(height: 16),
            Text(
              'No housing added yet',
              style: context.text.titleMedium?.copyWith(
                color: AppColors.neutral500,
              ),
            ),
          ],
        ),
      );
    }

    final recentHousing = controller.housingList.take(3).toList();

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recentHousing.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final housing = recentHousing[index];
        return _buildHousingCard(context, housing);
      },
    );
  }

  Widget _buildHousingCard(BuildContext context, housing) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.neutral100,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.purpleButton.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.home,
              color: AppColors.purpleButton,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  housing.title,
                  style: context.text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.titleColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  housing.location,
                  style: context.text.bodyMedium?.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${housing.price.toStringAsFixed(2)}',
                  style: context.text.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.purpleButton,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: AppColors.neutral300,
          ),
        ],
      ),
    );
  }
}
