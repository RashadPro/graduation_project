import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/admin_housing_controller.dart';
import 'package:nudge/features/admin/presentation/screens/add_housing_screen.dart';
import 'package:nudge/features/admin/presentation/screens/housing_list_screen.dart';

class ManageHousingScreen extends StatelessWidget {
  const ManageHousingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AdminHousingController>()
        ? Get.find<AdminHousingController>()
        : Get.put(AdminHousingController());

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
          'إدارة السكن',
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
                  colors: [Color(0xFF34C759), Color(0xFF28A745)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF34C759).withOpacity(0.3),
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
                          Icons.home,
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
                              'إدارة السكن',
                              style: context.text.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'إدارة شاملة للوحدات السكنية',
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
                      _buildStatCard('${controller.housingList.length}', 'وحدة سكنية', Icons.home),
                      const SizedBox(width: 12),
                      _buildStatCard('15', 'متاح', Icons.check_circle),
                      const SizedBox(width: 12),
                      _buildStatCard('5', 'محجوز', Icons.event_busy),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Housing Management Grid
            Text(
              'إدارة الوحدات السكنية',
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
                _buildHousingCard(
                  context,
                  icon: Icons.add_home,
                  title: 'إضافة وحدة سكنية',
                  subtitle: 'إضافة وحدة سكنية جديدة للنظام',
                  color: const Color(0xFF34C759),
                  onTap: () => Get.to(() => const AddHousingScreen()),
                ),
                _buildHousingCard(
                  context,
                  icon: Icons.list_alt,
                  title: 'عرض جميع الوحدات',
                  subtitle: 'استعراض وإدارة الوحدات الموجودة',
                  color: const Color(0xFF007AFF),
                  onTap: () => Get.to(() => const HousingListScreen()),
                ),
                _buildHousingCard(
                  context,
                  icon: Icons.analytics,
                  title: 'إحصائيات السكن',
                  subtitle: 'تقارير وإحصائيات مفصلة',
                  color: const Color(0xFF5856D6),
                  onTap: () => _showComingSoon('إحصائيات السكن'),
                ),
                _buildHousingCard(
                  context,
                  icon: Icons.settings,
                  title: 'إعدادات السكن',
                  subtitle: 'إعدادات وتكوينات النظام',
                  color: const Color(0xFF8E8E93),
                  onTap: () => _showComingSoon('إعدادات السكن'),
                ),
                _buildHousingCard(
                  context,
                  icon: Icons.search,
                  title: 'البحث المتقدم',
                  subtitle: 'البحث في الوحدات السكنية',
                  color: const Color(0xFFFF9500),
                  onTap: () => _showComingSoon('البحث المتقدم'),
                ),
                _buildHousingCard(
                  context,
                  icon: Icons.backup,
                  title: 'النسخ الاحتياطي',
                  subtitle: 'نسخ احتياطي للبيانات',
                  color: const Color(0xFFFF3B30),
                  onTap: () => _showComingSoon('النسخ الاحتياطي'),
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

  Widget _buildHousingCard(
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

  void _showComingSoon(String feature) {
    Get.snackbar(
      'قريباً',
      'ميزة $feature قيد التطوير',
      backgroundColor: const Color(0xFF34C759),
      colorText: Colors.white,
    );
  }
}
