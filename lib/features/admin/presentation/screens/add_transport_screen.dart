import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/transport_controller.dart';

class AddTransportScreen extends StatefulWidget {
  final String? transportId;
  
  const AddTransportScreen({super.key, this.transportId});

  @override
  State<AddTransportScreen> createState() => _AddTransportScreenState();
}

class _AddTransportScreenState extends State<AddTransportScreen> {
  final _formKey = GlobalKey<FormState>();
  late TransportController controller;
  bool get isEditing => widget.transportId != null;

  @override
  void initState() {
    super.initState();
    controller = Get.find<TransportController>();
    
    if (isEditing) {
      // Load transport data for editing
      final transport = controller.items.firstWhereOrNull(
        (t) => t.id == widget.transportId,
      );
      if (transport != null) {
        controller.loadTransportForEdit(transport);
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
          isEditing ? 'تعديل وسيلة النقل' : 'إضافة وسيلة نقل',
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
                    colors: [Color(0xFFFF9500), Color(0xFFE6850E)],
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
                        Icons.directions_bus,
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
                            isEditing ? 'تعديل بيانات النقل' : 'إضافة وسيلة نقل جديدة',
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
                'معلومات السائق',
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.driverNameController,
                label: 'اسم السائق',
                hint: 'أدخل اسم السائق',
                prefixIcon: Icons.person,
                validator: controller.validateDriverName,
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
              
              const SizedBox(height: 24),
              
              Text(
                'معلومات المركبة',
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.vehicleTypeController,
                label: 'نوع المركبة',
                hint: 'مثال: ميكروباص، تاكسي، أتوبيس',
                prefixIcon: Icons.directions_bus,
                validator: controller.validateVehicleType,
              ),
              
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.routeController,
                label: 'المسار',
                hint: 'مثال: القاهرة - الإسكندرية',
                prefixIcon: Icons.route,
                validator: controller.validateRoute,
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: controller.priceController,
                      label: 'السعر (جنيه)',
                      hint: '0.00',
                      prefixIcon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                      validator: controller.validatePrice,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      controller: controller.capacityController,
                      label: 'السعة (راكب)',
                      hint: '0',
                      prefixIcon: Icons.people,
                      keyboardType: TextInputType.number,
                      validator: controller.validateCapacity,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.scheduleController,
                label: 'مواعيد العمل',
                hint: 'مثال: من 6 صباحاً إلى 12 مساءً',
                prefixIcon: Icons.schedule,
                maxLines: 2,
              ),
              
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: controller.descriptionController,
                label: 'وصف إضافي',
                hint: 'معلومات إضافية عن الخدمة',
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
                      color: Color(0xFFFF9500),
                    ),
                    const SizedBox(width: 12),
                    const Text('التقييم:'),
                    const Spacer(),
                    Obx(() => Text(
                      '${controller.rating.value.toStringAsFixed(1)} نجمة',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFFF9500),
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
                activeColor: const Color(0xFFFF9500),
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
                      color: Color(0xFFFF9500),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'متاح للحجز',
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
                      activeColor: const Color(0xFFFF9500),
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
              color: const Color(0xFFFF9500),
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
                    controller.updateTransport(widget.transportId!);
                  } else {
                    controller.addTransport();
                  }
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF9500),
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
                isEditing ? 'تحديث البيانات' : 'إضافة وسيلة النقل',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      )),
    );
  }
}
