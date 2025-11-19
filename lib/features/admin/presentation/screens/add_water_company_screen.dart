import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/water_companies_controller.dart';

class AddWaterCompanyScreen extends StatelessWidget {
  final String? companyId; // للتعديل
  
  const AddWaterCompanyScreen({super.key, this.companyId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(WaterCompaniesController());
    final isEditing = companyId != null;
    
    // إذا كان في وضع التعديل، حمل بيانات الشركة
    if (isEditing) {
      final company = controller.waterCompanies.firstWhere(
        (c) => c.id == companyId,
      );
      controller.loadCompanyForEdit(company);
    }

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
          isEditing ? 'تعديل شركة المياه' : 'إضافة شركة مياه جديدة',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: controller.formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Company Name
              _buildSectionTitle('اسم الشركة'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.nameController,
                hintText: 'أدخل اسم الشركة',
                validator: controller.validateName,
                prefixIcon: Icons.business,
              ),
              
              const SizedBox(height: 24),
              
              // Phone Number
              _buildSectionTitle('رقم الهاتف'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.phoneController,
                hintText: 'أدخل رقم الهاتف',
                validator: controller.validatePhone,
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              
              const SizedBox(height: 24),
              
              // Address
              _buildSectionTitle('العنوان'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.addressController,
                hintText: 'أدخل عنوان الشركة',
                validator: controller.validateAddress,
                prefixIcon: Icons.location_on,
                maxLines: 2,
              ),
              
              const SizedBox(height: 24),
              
              // Price
              _buildSectionTitle('سعر الجركن (بالجنيه المصري)'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.priceController,
                hintText: 'أدخل سعر الجركن',
                validator: controller.validatePrice,
                prefixIcon: Icons.attach_money,
                keyboardType: TextInputType.number,
              ),
              
              const SizedBox(height: 24),
              
              // Rating (Optional)
              _buildSectionTitle('التقييم (اختياري)'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.ratingController,
                hintText: 'أدخل التقييم من 0 إلى 5',
                validator: controller.validateRating,
                prefixIcon: Icons.star,
                keyboardType: TextInputType.number,
              ),
              
              const SizedBox(height: 24),
              
              // Icon Selection
              _buildSectionTitle('أيقونة الشركة'),
              const SizedBox(height: 8),
              Obx(() => _buildIconSelector(controller)),
              
              const SizedBox(height: 24),
              
              // Availability Toggle
              Obx(() => _buildAvailabilityToggle(controller)),
              
              const SizedBox(height: 40),
              
              // Submit Button
              Obx(() => _buildSubmitButton(controller, isEditing)),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A1A1A),
      ),
    );
  }
  
  Widget _buildTextFormField({
    required TextEditingController controller,
    required String hintText,
    required String? Function(String?) validator,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Color(0xFF8F9AB0),
            fontSize: 14,
          ),
          prefixIcon: Icon(
            prefixIcon,
            color: const Color(0xFF4A90E2),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
  
  Widget _buildIconSelector(WaterCompaniesController controller) {
    final iconOptions = [
      {'path': 'assets/images/water_company_1.png', 'name': 'أيقونة 1'},
      {'path': 'assets/images/water_company_2.png', 'name': 'أيقونة 2'},
      {'path': 'assets/images/water_company_3.png', 'name': 'أيقونة 3'},
      {'path': 'assets/images/water_company_4.png', 'name': 'أيقونة 4'},
      {'path': 'assets/images/water_company_5.png', 'name': 'أيقونة 5'},
    ];
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'اختر أيقونة للشركة:',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF8F9AB0),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: iconOptions.map((option) {
              final isSelected = controller.selectedIconPath.value == option['path'];
              return GestureDetector(
                onTap: () => controller.selectedIconPath.value = option['path']!,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? const Color(0xFF4A90E2).withOpacity(0.2)
                        : const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected 
                          ? const Color(0xFF4A90E2)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.water_drop,
                    color: Color(0xFF4A90E2),
                    size: 30,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAvailabilityToggle(WaterCompaniesController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: Color(0xFF4A90E2),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'الشركة متاحة للطلب',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ),
          Switch(
            value: controller.isAvailable.value,
            onChanged: (value) => controller.isAvailable.value = value,
            activeColor: const Color(0xFF4CD964),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSubmitButton(WaterCompaniesController controller, bool isEditing) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: controller.isLoading.value 
            ? null 
            : () {
                if (isEditing) {
                  controller.updateWaterCompany(companyId!);
                } else {
                  controller.addWaterCompany();
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4A90E2),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: controller.isLoading.value
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                isEditing ? 'تحديث الشركة' : 'إضافة الشركة',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
