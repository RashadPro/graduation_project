import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/restaurants_controller.dart';

class AddRestaurantScreen extends StatelessWidget {
  final String? restaurantId;
  
  const AddRestaurantScreen({super.key, this.restaurantId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RestaurantsController());
    final isEditing = restaurantId != null;
    
    if (isEditing) {
      final restaurant = controller.items.firstWhere(
        (r) => r.id == restaurantId,
      );
      controller.loadRestaurantForEdit(restaurant);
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
          isEditing ? 'تعديل المطعم' : 'إضافة مطعم جديد',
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
              _buildSectionTitle('اسم المطعم'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.nameController,
                hintText: 'أدخل اسم المطعم',
                validator: controller.validateName,
                prefixIcon: Icons.restaurant,
              ),
              
              const SizedBox(height: 24),
              
              // Cuisine Field
              _buildSectionTitle('نوع المطبخ'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.cuisineController,
                hintText: 'أدخل نوع المطبخ (مثل: مصري، إيطالي، شامي)',
                validator: controller.validateCuisine,
                prefixIcon: Icons.local_dining,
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
              
              // Opening Hours Field
              _buildSectionTitle('ساعات العمل'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.openingHoursController,
                hintText: 'أدخل ساعات العمل (مثل: 9 ص - 12 م)',
                prefixIcon: Icons.access_time,
              ),
              
              const SizedBox(height: 24),
              
              // Delivery Section
              Obx(() => _buildDeliverySection(controller)),
              
              const SizedBox(height: 24),
              
              // Specialties Field
              _buildSectionTitle('التخصصات والأطباق'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.specialtiesController,
                hintText: 'أدخل التخصصات مفصولة بفاصلة (مثل: بيتزا, باستا, سلطات)',
                prefixIcon: Icons.restaurant_menu,
                maxLines: 3,
              ),
              
              const SizedBox(height: 24),
              
              // Description Field
              _buildSectionTitle('وصف إضافي (اختياري)'),
              const SizedBox(height: 8),
              _buildTextFormField(
                controller: controller.descriptionController,
                hintText: 'أدخل وصف إضافي',
                prefixIcon: Icons.description,
                maxLines: 3,
              ),
              
              const SizedBox(height: 24),
              
              // Rating Field
              _buildSectionTitle('التقييم'),
              const SizedBox(height: 8),
              Obx(() => _buildRatingSelector(controller)),
              
              const SizedBox(height: 24),
              
              // Icon Selection
              _buildSectionTitle('أيقونة المطعم'),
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
            color: const Color(0xFFFF6B35),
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

  Widget _buildDeliverySection(RestaurantsController controller) {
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
          Row(
            children: [
              const Icon(
                Icons.delivery_dining,
                color: Color(0xFFFF6B35),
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
                activeColor: const Color(0xFF4CD964),
              ),
            ],
          ),
          
          if (controller.hasDelivery.value) ...[
            const SizedBox(height: 16),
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
                  color: Color(0xFFFF6B35),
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
        ],
      ),
    );
  }
  
  Widget _buildRatingSelector(RestaurantsController controller) {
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
            'اختر التقييم:',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF8F9AB0),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () => controller.rating.value = (index + 1).toDouble(),
                child: Icon(
                  Icons.star,
                  size: 32,
                  color: index < controller.rating.value
                      ? const Color(0xFFFFB800)
                      : const Color(0xFFE0E0E0),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(
            'التقييم: ${controller.rating.value.toStringAsFixed(1)} من 5',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF8F9AB0),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildIconSelector(RestaurantsController controller) {
    final iconOptions = [
      {'path': 'assets/images/restaurant_1.png', 'icon': Icons.restaurant},
      {'path': 'assets/images/restaurant_2.png', 'icon': Icons.local_dining},
      {'path': 'assets/images/restaurant_3.png', 'icon': Icons.restaurant_menu},
      {'path': 'assets/images/restaurant_4.png', 'icon': Icons.local_pizza},
      {'path': 'assets/images/restaurant_5.png', 'icon': Icons.fastfood},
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
            'اختر أيقونة للمطعم:',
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
                onTap: () => controller.selectedIconPath.value = option['path'] as String,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? const Color(0xFFFF6B35).withOpacity(0.2)
                        : const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected 
                          ? const Color(0xFFFF6B35)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    option['icon'] as IconData,
                    color: const Color(0xFFFF6B35),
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
  
  Widget _buildAvailabilityToggle(RestaurantsController controller) {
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
            color: Color(0xFFFF6B35),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'المطعم متاح للطلب',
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
  
  Widget _buildSubmitButton(RestaurantsController controller, bool isEditing) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: controller.isLoading.value 
            ? null 
            : () {
                if (isEditing) {
                  controller.updateRestaurant(restaurantId!);
                } else {
                  controller.addRestaurant();
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF6B35),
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
                isEditing ? 'تحديث المطعم' : 'إضافة المطعم',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
