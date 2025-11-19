import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/water_companies_controller.dart';
import 'package:nudge/features/admin/presentation/screens/add_water_company_screen.dart';
import 'package:nudge/features/services/data/models/water_company_model.dart';

class AdminWaterCompaniesScreen extends StatelessWidget {
  const AdminWaterCompaniesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(WaterCompaniesController());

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
          'إدارة شركات المياه',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add,
              color: Color(0xFF4A90E2),
              size: 28,
            ),
            onPressed: () {
              Get.to(() => const AddWaterCompanyScreen());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Stats
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Obx(() => Row(
              children: [
                _buildStatCard(
                  'إجمالي الشركات',
                  controller.waterCompanies.length.toString(),
                  Icons.business,
                  const Color(0xFF4A90E2),
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  'الشركات المتاحة',
                  controller.waterCompanies
                      .where((c) => c.isAvailable)
                      .length
                      .toString(),
                  Icons.check_circle,
                  const Color(0xFF4CD964),
                ),
              ],
            )),
          ),
          
          // Companies List
          Expanded(
            child: Obx(() {
              if (controller.waterCompanies.isEmpty) {
                return _buildEmptyState();
              }
              
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.waterCompanies.length,
                itemBuilder: (context, index) {
                  final company = controller.waterCompanies[index];
                  return _buildCompanyCard(company, controller);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => const AddWaterCompanyScreen());
        },
        backgroundColor: const Color(0xFF4A90E2),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
  
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8F9AB0),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.water_drop_outlined,
            size: 80,
            color: const Color(0xFF8F9AB0).withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'لا توجد شركات مياه',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8F9AB0),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'اضغط على زر + لإضافة شركة جديدة',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF8F9AB0),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCompanyCard(WaterCompany company, WaterCompaniesController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                // Company Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A90E2).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.water_drop,
                    color: Color(0xFF4A90E2),
                    size: 24,
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Company Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        company.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        company.phoneNumber,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF8F9AB0),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: company.isAvailable 
                        ? const Color(0xFF4CD964).withOpacity(0.1)
                        : const Color(0xFFFF3B30).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    company.isAvailable ? 'متاح' : 'غير متاح',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: company.isAvailable 
                          ? const Color(0xFF4CD964)
                          : const Color(0xFFFF3B30),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Company Details
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    Icons.location_on,
                    company.address,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    Icons.attach_money,
                    '${company.pricePerGallon.toStringAsFixed(0)} ج.م',
                  ),
                ),
                if (company.rating > 0)
                  Expanded(
                    child: _buildDetailItem(
                      Icons.star,
                      company.rating.toStringAsFixed(1),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.to(() => AddWaterCompanyScreen(companyId: company.id));
                    },
                    icon: const Icon(
                      Icons.edit,
                      size: 18,
                      color: Color(0xFF4A90E2),
                    ),
                    label: const Text(
                      'تعديل',
                      style: TextStyle(
                        color: Color(0xFF4A90E2),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF4A90E2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 12),
                
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showDeleteConfirmation(company, controller);
                    },
                    icon: const Icon(
                      Icons.delete,
                      size: 18,
                      color: Color(0xFFFF3B30),
                    ),
                    label: const Text(
                      'حذف',
                      style: TextStyle(
                        color: Color(0xFFFF3B30),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFFF3B30)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDetailItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: const Color(0xFF8F9AB0),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF8F9AB0),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
  
  void _showDeleteConfirmation(WaterCompany company, WaterCompaniesController controller) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'تأكيد الحذف',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A1A),
          ),
        ),
        content: Text(
          'هل أنت متأكد من حذف شركة "${company.name}"؟\nلا يمكن التراجع عن هذا الإجراء.',
          style: const TextStyle(
            color: Color(0xFF8F9AB0),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'إلغاء',
              style: TextStyle(
                color: Color(0xFF8F9AB0),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              controller.deleteWaterCompany(company.id);
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF3B30),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
