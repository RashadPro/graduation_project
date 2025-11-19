import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/supermarkets_controller.dart';

class AddSupermarketScreen extends StatelessWidget {
  final String? supermarketId;
  
  const AddSupermarketScreen({super.key, this.supermarketId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SupermarketsController());
    final isEditing = supermarketId != null;
    
    if (isEditing) {
      final supermarket = controller.items.firstWhere(
        (s) => s.id == supermarketId,
      );
      controller.loadSupermarketForEdit(supermarket);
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
          isEditing ? 'تعديل السوبر ماركت' : 'إضافة سوبر ماركت جديد',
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
              // Name Field
              _buildSectionTitle('اسم السوبر ماركت'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.nameController,
                hintText: 'أدخل اسم السوبر ماركت',
                validator: controller.validateName,
                prefixIcon: Icons.shopping_cart,
              ),
              
              const SizedBox(height: 24),
              
              // Phone Field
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
              
              // Address Field
              _buildSectionTitle('العنوان'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.addressController,
                hintText: 'أدخل العنوان',
                validator: controller.validateAddress,
                prefixIcon: Icons.location_on,
                maxLines: 2,
              ),
              
              const SizedBox(height: 24),
              
              // Categories Field
              _buildSectionTitle('فئات المنتجات'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.categoriesController,
                hintText: 'أدخل فئات المنتجات مفصولة بفاصلة (مثل: مواد غذائية, منظفات, إلكترونيات)',
                prefixIcon: Icons.category,
                maxLines: 3,
              ),
              
              const SizedBox(height: 24),
              
              // Services Section
              Obx(() => _buildServicesSection(controller)),
              
              const SizedBox(height: 24),
              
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
    String? Function(String?)? validator,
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
            color: const Color(0xFF6C7B7F),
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

  Widget _buildServicesSection(SupermarketsController controller) {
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
            'الخدمات المتاحة',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          
          // Delivery Service
          Row(
            children: [
              const Icon(
                Icons.delivery_dining,
                color: Color(0xFF6C7B7F),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'خدمة التوصيل',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),
              Switch(
                value: controller.hasDelivery.value,
                onChanged: (value) => controller.hasDelivery.value = value,
                activeColor: const Color(0xFF6C7B7F),
              ),
            ],
          ),
          
          if (controller.hasDelivery.value) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.deliveryFeeController,
              validator: controller.validateDeliveryFee,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.rtl,
              decoration: const InputDecoration(
                hintText: 'رسوم التوصيل (جنيه مصري)',
                hintStyle: TextStyle(
                  color: Color(0xFF8F9AB0),
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.attach_money,
                  color: Color(0xFF6C7B7F),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ],
          
          const SizedBox(height: 16),
          
          // Online Ordering
          Row(
            children: [
              const Icon(
                Icons.shopping_basket,
                color: Color(0xFF6C7B7F),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'طلب أونلاين',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),
              Switch(
                value: controller.hasOnlineOrdering.value,
                onChanged: (value) => controller.hasOnlineOrdering.value = value,
                activeColor: const Color(0xFF6C7B7F),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Availability
          Row(
            children: [
              const Icon(
                Icons.store,
                color: Color(0xFF6C7B7F),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'المتجر مفتوح',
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
                activeColor: const Color(0xFF6C7B7F),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildSubmitButton(SupermarketsController controller, bool isEditing) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: controller.isLoading.value 
            ? null 
            : () {
                if (isEditing) {
                  controller.updateSupermarket(supermarketId!);
                } else {
                  controller.addSupermarket();
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C7B7F),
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
                isEditing ? 'تحديث السوبر ماركت' : 'إضافة السوبر ماركت',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
