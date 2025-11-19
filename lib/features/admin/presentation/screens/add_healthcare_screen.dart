import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/healthcare_controller.dart';

class AddHealthcareScreen extends StatefulWidget {
  final String? healthcareId;
  
  const AddHealthcareScreen({super.key, this.healthcareId});

  @override
  State<AddHealthcareScreen> createState() => _AddHealthcareScreenState();
}

class _AddHealthcareScreenState extends State<AddHealthcareScreen> {
  final _formKey = GlobalKey<FormState>();
  late HealthcareController controller;
  bool get isEditing => widget.healthcareId != null;

  @override
  void initState() {
    super.initState();
    controller = Get.find<HealthcareController>();
    
    if (isEditing) {
      // Load healthcare data for editing
      final healthcare = controller.items.firstWhereOrNull(
        (h) => h.id == widget.healthcareId,
      );
      if (healthcare != null) {
        controller.loadHealthcareForEdit(healthcare);
      }
    }
  }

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
          isEditing ? 'تعديل مؤسسة صحية' : 'إضافة مؤسسة صحية',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5AC8FA), Color(0xFF4A9FE7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_hospital,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEditing ? 'تعديل بيانات المؤسسة' : 'إضافة مؤسسة صحية جديدة',
                            style: context.text.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'املأ البيانات المطلوبة',
                            style: context.text.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Form Fields
              Text(
                'المعلومات الأساسية',
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.nameController,
                label: 'اسم المؤسسة',
                hint: 'أدخل اسم المؤسسة الصحية',
                prefixIcon: Icons.local_hospital,
                validator: controller.validateName,
              ),
              
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.phoneController,
                label: 'رقم الهاتف',
                hint: 'أدخل رقم الهاتف',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: controller.validatePhone,
              ),
              
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.addressController,
                label: 'العنوان',
                hint: 'أدخل عنوان المؤسسة',
                prefixIcon: Icons.location_on,
                validator: controller.validateAddress,
              ),
              
              const SizedBox(height: 16),
              
              // Healthcare Type Dropdown
              Text(
                'نوع المؤسسة',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 8),
              
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Obx(() => DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.selectedType.value,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF5AC8FA)),
                    items: controller.healthcareTypes.map((String type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(
                          type,
                          textDirection: TextDirection.rtl,
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        controller.selectedType.value = newValue;
                      }
                    },
                  ),
                )),
              ),
              
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.specialtiesController,
                label: 'التخصصات',
                hint: 'أدخل التخصصات مفصولة بفاصلة',
                prefixIcon: Icons.medical_services,
                maxLines: 2,
              ),
              
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.workingHoursController,
                label: 'ساعات العمل',
                hint: 'مثال: من 9 صباحاً إلى 10 مساءً',
                prefixIcon: Icons.schedule,
              ),
              
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.descriptionController,
                label: 'وصف إضافي',
                hint: 'معلومات إضافية عن المؤسسة',
                prefixIcon: Icons.description,
                maxLines: 3,
              ),
              
              const SizedBox(height: 24),
              
              // Rating
              Text(
                'التقييم',
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Color(0xFF5AC8FA),
                    ),
                    const SizedBox(width: 12),
                    const Text('التقييم:'),
                    const Spacer(),
                    Obx(() => Text(
                      '${controller.rating.value.toStringAsFixed(1)} نجمة',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5AC8FA),
                      ),
                    )),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              Obx(() => Slider(
                value: controller.rating.value,
                min: 1.0,
                max: 5.0,
                divisions: 8,
                activeColor: const Color(0xFF5AC8FA),
                onChanged: (value) => controller.rating.value = value,
              )),
              
              const SizedBox(height: 24),
              
              // Availability
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.visibility,
                      color: Color(0xFF5AC8FA),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'المؤسسة مفتوحة',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    Obx(() => Switch(
                      value: controller.isAvailable.value,
                      onChanged: (value) => controller.isAvailable.value = value,
                      activeColor: const Color(0xFF5AC8FA),
                    )),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Submit Button
              _buildSubmitButton(),
              
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          textDirection: TextDirection.rtl,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFF8F9AB0),
              fontSize: 14,
            ),
            prefixIcon: Icon(
              prefixIcon,
              color: const Color(0xFF5AC8FA),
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
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: Obx(() => ElevatedButton(
        onPressed: controller.isLoading.value 
            ? null 
            : () {
                if (_formKey.currentState!.validate()) {
                  if (isEditing) {
                    controller.updateHealthcare(widget.healthcareId!);
                  } else {
                    controller.addHealthcare();
                  }
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF5AC8FA),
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
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                isEditing ? 'تحديث البيانات' : 'إضافة المؤسسة الصحية',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      )),
    );
  }
}
