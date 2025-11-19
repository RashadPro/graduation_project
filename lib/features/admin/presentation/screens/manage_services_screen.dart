import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/screens/admin_water_companies_screen.dart';
import 'package:nudge/features/admin/presentation/screens/admin_industrials_screen.dart';
import 'package:nudge/features/admin/presentation/screens/admin_restaurants_screen.dart';
import 'package:nudge/features/admin/presentation/screens/admin_supermarkets_screen.dart';
import 'package:nudge/features/admin/presentation/screens/admin_transport_screen.dart';
import 'package:nudge/features/admin/presentation/screens/admin_healthcare_screen.dart';

class ManageServicesScreen extends StatelessWidget {
  const ManageServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'إدارة الخدمات',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4A90E2), Color(0xFF357ABD)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4A90E2).withOpacity(0.3),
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
                          Icons.business,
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
                              'إدارة الخدمات',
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
                      _buildStatCard('6', 'خدمات', Icons.business),
                      const SizedBox(width: 12),
                      _buildStatCard('200+', 'مقدم خدمة', Icons.people),
                      const SizedBox(width: 12),
                      _buildStatCard('24/7', 'متاح', Icons.access_time),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Services Grid
            Text(
              'الخدمات المتاحة',
              style: context.text.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 16),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                _buildServiceCard(
                  context,
                  icon: Icons.water_drop,
                  title: 'شركات المياه',
                  subtitle: 'إدارة شركات توصيل المياه',
                  color: const Color(0xFF4A90E2),
                  onTap: () => Get.to(() => const AdminWaterCompaniesScreen()),
                ),
                _buildServiceCard(
                  context,
                  icon: Icons.build,
                  title: 'الصناعيين',
                  subtitle: 'إدارة الحرفيين والصناعيين',
                  color: const Color(0xFF8E8E93),
                  onTap: () => Get.to(() => const AdminIndustrialsScreen()),
                ),
                _buildServiceCard(
                  context,
                  icon: Icons.restaurant,
                  title: 'المطاعم',
                  subtitle: 'إدارة المطاعم والمأكولات',
                  color: const Color(0xFFFF6B35),
                  onTap: () => Get.to(() => const AdminRestaurantsScreen()),
                ),
                _buildServiceCard(
                  context,
                  icon: Icons.shopping_cart,
                  title: 'السوبر ماركت',
                  subtitle: 'إدارة المتاجر والسوبر ماركت',
                  color: const Color(0xFF6C7B7F),
                  onTap: () => Get.to(() => const AdminSupermarketsScreen()),
                ),
                _buildServiceCard(
                  context,
                  icon: Icons.directions_bus,
                  title: 'النقل',
                  subtitle: 'إدارة وسائل النقل',
                  color: const Color(0xFFFF9500),
                  onTap: () => Get.to(() => const AdminTransportScreen()),
                ),
                _buildServiceCard(
                  context,
                  icon: Icons.local_hospital,
                  title: 'الرعاية الصحية',
                  subtitle: 'إدارة الخدمات الصحية',
                  color: const Color(0xFF5AC8FA),
                  onTap: () => Get.to(() => const AdminHealthcareScreen()),
                ),
              ],
            ),
            
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String title, IconData icon) {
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

  Widget _buildServiceCard(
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
