import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/core/routes/app_routes.dart';

class ManageUsersScreen extends StatelessWidget {
  const ManageUsersScreen({super.key});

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
          'إدارة المستخدمين',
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
                  colors: [Color(0xFFFF9500), Color(0xFFE6850E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF9500).withOpacity(0.3),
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
                          Icons.people,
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
                              'إدارة المستخدمين',
                              style: context.text.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'إدارة شاملة لجميع مستخدمي التطبيق',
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
                      _buildStatCard('150+', 'مستخدم', Icons.people),
                      const SizedBox(width: 12),
                      _buildStatCard('25', 'نشط اليوم', Icons.online_prediction),
                      const SizedBox(width: 12),
                      _buildStatCard('5', 'أدمن', Icons.admin_panel_settings),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Users Management Grid
            Text(
              'إدارة المستخدمين والصلاحيات',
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
                _buildUserCard(
                  context,
                  icon: Icons.people,
                  title: 'إدارة المستخدمين',
                  subtitle: 'عرض وإدارة جميع المستخدمين',
                  color: const Color(0xFFFF9500),
                  onTap: () => Get.toNamed(AppRoutes.adminUsers),
                ),
                _buildUserCard(
                  context,
                  icon: Icons.admin_panel_settings,
                  title: 'صلاحيات الأدمن',
                  subtitle: 'إدارة صلاحيات المديرين',
                  color: const Color(0xFFFF3B30),
                  onTap: () => _showComingSoon('صلاحيات الأدمن'),
                ),
                _buildUserCard(
                  context,
                  icon: Icons.verified_user,
                  title: 'التحقق من الهوية',
                  subtitle: 'إدارة طلبات التحقق',
                  color: const Color(0xFF30D158),
                  onTap: () => _showComingSoon('التحقق من الهوية'),
                ),
                _buildUserCard(
                  context,
                  icon: Icons.block,
                  title: 'المستخدمين المحظورين',
                  subtitle: 'إدارة المستخدمين المحظورين',
                  color: const Color(0xFF8E8E93),
                  onTap: () => _showComingSoon('المستخدمين المحظورين'),
                ),
                _buildUserCard(
                  context,
                  icon: Icons.analytics,
                  title: 'إحصائيات المستخدمين',
                  subtitle: 'تقارير وإحصائيات مفصلة',
                  color: const Color(0xFF5856D6),
                  onTap: () => _showComingSoon('إحصائيات المستخدمين'),
                ),
                _buildUserCard(
                  context,
                  icon: Icons.notifications,
                  title: 'الإشعارات',
                  subtitle: 'إرسال إشعارات للمستخدمين',
                  color: const Color(0xFF007AFF),
                  onTap: () => _showComingSoon('الإشعارات'),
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

  Widget _buildUserCard(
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
      backgroundColor: const Color(0xFFFF9500),
      colorText: Colors.white,
    );
  }
}
