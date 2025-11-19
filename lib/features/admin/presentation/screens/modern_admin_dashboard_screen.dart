import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/core/routes/app_routes.dart';
import 'package:nudge/features/admin/presentation/controllers/admin_housing_controller.dart';
import 'package:nudge/features/admin/presentation/screens/add_housing_screen.dart';
import 'package:nudge/features/admin/presentation/screens/housing_list_screen.dart';
import 'package:nudge/features/admin/presentation/screens/admin_water_companies_screen.dart';
import 'package:nudge/features/admin/presentation/screens/admin_industrials_screen.dart';
import 'package:nudge/features/admin/presentation/screens/admin_restaurants_screen.dart';
import 'package:nudge/features/admin/presentation/screens/admin_supermarkets_screen.dart';

class ModernAdminDashboardScreen extends StatelessWidget {
  const ModernAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AdminHousingController>()
        ? Get.find<AdminHousingController>()
        : Get.put(AdminHousingController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          // Modern App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'لوحة التحكم',
                style: context.text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              centerTitle: true,
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Color(0xFF1A1A1A)),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Color(0xFF1A1A1A)),
                onPressed: () {},
              ),
            ],
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Card
                  _buildWelcomeCard(context),
                  
                  const SizedBox(height: 24),
                  
                  // Services Section
                  _buildSectionHeader('إدارة الخدمات', Icons.business, const Color(0xFF4A90E2)),
                  const SizedBox(height: 16),
                  _buildServicesGrid(context),
                  
                  const SizedBox(height: 32),
                  
                  // Housing Section
                  _buildSectionHeader('إدارة السكن', Icons.home, const Color(0xFF34C759)),
                  const SizedBox(height: 16),
                  _buildHousingGrid(context, controller),
                  
                  const SizedBox(height: 32),
                  
                  // Users Section
                  _buildSectionHeader('إدارة المستخدمين', Icons.people, const Color(0xFFFF9500)),
                  const SizedBox(height: 16),
                  _buildUsersGrid(context),
                  
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.dashboard,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرحباً بك في لوحة التحكم',
                      style: context.text.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'إدارة شاملة لجميع خدمات التطبيق',
                      style: context.text.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatCard('الخدمات', '6', Icons.business),
              const SizedBox(width: 12),
              _buildStatCard('المستخدمين', '150+', Icons.people),
              const SizedBox(width: 12),
              _buildStatCard('السكن', '50+', Icons.home),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
      ],
    );
  }

  Widget _buildServicesGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildModernActionCard(
          context,
          icon: Icons.water_drop,
          title: 'شركات المياه',
          subtitle: 'إدارة شركات توصيل المياه',
          color: const Color(0xFF4A90E2),
          onTap: () => Get.to(() => const AdminWaterCompaniesScreen()),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.build,
          title: 'الصناعيين',
          subtitle: 'إدارة الحرفيين والصناعيين',
          color: const Color(0xFF8E8E93),
          onTap: () => Get.to(() => const AdminIndustrialsScreen()),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.restaurant,
          title: 'المطاعم',
          subtitle: 'إدارة المطاعم والمأكولات',
          color: const Color(0xFFFF6B35),
          onTap: () => Get.to(() => const AdminRestaurantsScreen()),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.shopping_cart,
          title: 'السوبر ماركت',
          subtitle: 'إدارة المتاجر والسوبر ماركت',
          color: const Color(0xFF6C7B7F),
          onTap: () => Get.to(() => const AdminSupermarketsScreen()),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.directions_bus,
          title: 'النقل',
          subtitle: 'إدارة وسائل النقل',
          color: const Color(0xFFFF9500),
          onTap: () => Get.snackbar('قريباً', 'إدارة النقل'),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.local_hospital,
          title: 'الرعاية الصحية',
          subtitle: 'إدارة الخدمات الصحية',
          color: const Color(0xFF5AC8FA),
          onTap: () => Get.snackbar('قريباً', 'إدارة الرعاية الصحية'),
        ),
      ],
    );
  }

  Widget _buildHousingGrid(BuildContext context, AdminHousingController controller) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildModernActionCard(
          context,
          icon: Icons.add_home,
          title: 'إضافة سكن',
          subtitle: 'إضافة وحدة سكنية جديدة',
          color: const Color(0xFF34C759),
          onTap: () => Get.to(() => const AddHousingScreen()),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.list_alt,
          title: 'قائمة السكن',
          subtitle: 'عرض جميع الوحدات السكنية',
          color: const Color(0xFF007AFF),
          onTap: () => Get.to(() => const HousingListScreen()),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.analytics,
          title: 'إحصائيات السكن',
          subtitle: 'تقارير وإحصائيات مفصلة',
          color: const Color(0xFF5856D6),
          onTap: () => Get.snackbar('قريباً', 'إحصائيات السكن'),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.settings,
          title: 'إعدادات السكن',
          subtitle: 'إعدادات وتكوينات السكن',
          color: const Color(0xFF8E8E93),
          onTap: () => Get.snackbar('قريباً', 'إعدادات السكن'),
        ),
      ],
    );
  }

  Widget _buildUsersGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildModernActionCard(
          context,
          icon: Icons.people,
          title: 'إدارة المستخدمين',
          subtitle: 'عرض وإدارة المستخدمين',
          color: const Color(0xFFFF9500),
          onTap: () => Get.toNamed(AppRoutes.adminUsers),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.admin_panel_settings,
          title: 'صلاحيات الأدمن',
          subtitle: 'إدارة صلاحيات المديرين',
          color: const Color(0xFFFF3B30),
          onTap: () => Get.snackbar('قريباً', 'صلاحيات الأدمن'),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.verified_user,
          title: 'التحقق من الهوية',
          subtitle: 'إدارة طلبات التحقق',
          color: const Color(0xFF30D158),
          onTap: () => Get.snackbar('قريباً', 'التحقق من الهوية'),
        ),
        _buildModernActionCard(
          context,
          icon: Icons.block,
          title: 'المستخدمين المحظورين',
          subtitle: 'إدارة المستخدمين المحظورين',
          color: const Color(0xFF8E8E93),
          onTap: () => Get.snackbar('قريباً', 'المستخدمين المحظورين'),
        ),
      ],
    );
  }

  Widget _buildModernActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: context.text.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A1A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: context.text.bodySmall?.copyWith(
                    color: const Color(0xFF8F9AB0),
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
