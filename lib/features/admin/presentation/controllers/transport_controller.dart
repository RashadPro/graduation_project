import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/features/admin/presentation/controllers/general_services_controller.dart';
import 'package:nudge/features/services/data/services/transport_service.dart';
import 'package:nudge/features/services/data/models/transport.dart';

class TransportController extends GeneralServicesController<Transport> {
  // Form Controllers
  final driverNameController = TextEditingController();
  final phoneController = TextEditingController();
  final vehicleTypeController = TextEditingController();
  final routeController = TextEditingController();
  final priceController = TextEditingController();
  final scheduleController = TextEditingController();
  final capacityController = TextEditingController();
  final descriptionController = TextEditingController();

  // Observable variables
  final rating = 4.5.obs;
  final isAvailable = true.obs;

  TransportController() : super(
    service: TransportService(),
    serviceName: 'النقل',
  );

  @override
  void onInit() {
    super.onInit();
    loadItems();
  }

  @override
  void onClose() {
    driverNameController.dispose();
    phoneController.dispose();
    vehicleTypeController.dispose();
    routeController.dispose();
    priceController.dispose();
    scheduleController.dispose();
    capacityController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  // Add new transport
  Future<void> addTransport() async {
    if (!_validateForm()) return;

    try {
      isLoading.value = true;

      final transport = Transport(
        id: '',
        driverName: driverNameController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        vehicleType: vehicleTypeController.text.trim(),
        route: routeController.text.trim(),
        price: double.tryParse(priceController.text) ?? 0.0,
        schedule: scheduleController.text.trim(),
        capacity: int.tryParse(capacityController.text) ?? 1,
        description: descriptionController.text.trim(),
        rating: rating.value,
        isAvailable: isAvailable.value,
        createdAt: DateTime.now(),
      );

      await addItem(transport.toJson());
      _clearForm();
      Get.back();
      
      Get.snackbar(
        'نجح',
        'تم إضافة وسيلة النقل بنجاح',
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في إضافة وسيلة النقل: ${e.toString()}',
        backgroundColor: const Color(0xFFFF5252),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Update transport
  Future<void> updateTransport(String transportId) async {
    if (!_validateForm()) return;

    try {
      isLoading.value = true;

      final transport = Transport(
        id: transportId,
        driverName: driverNameController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        vehicleType: vehicleTypeController.text.trim(),
        route: routeController.text.trim(),
        price: double.tryParse(priceController.text) ?? 0.0,
        schedule: scheduleController.text.trim(),
        capacity: int.tryParse(capacityController.text) ?? 1,
        description: descriptionController.text.trim(),
        rating: rating.value,
        isAvailable: isAvailable.value,
        createdAt: DateTime.now(),
      );

      await updateItem(transportId, transport.toJson());
      _clearForm();
      Get.back();
      
      Get.snackbar(
        'نجح',
        'تم تحديث وسيلة النقل بنجاح',
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في تحديث وسيلة النقل: ${e.toString()}',
        backgroundColor: const Color(0xFFFF5252),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Load transport for editing
  void loadTransportForEdit(Transport transport) {
    driverNameController.text = transport.driverName;
    phoneController.text = transport.phoneNumber;
    vehicleTypeController.text = transport.vehicleType;
    routeController.text = transport.route;
    priceController.text = transport.price.toString();
    scheduleController.text = transport.schedule;
    capacityController.text = transport.capacity.toString();
    descriptionController.text = transport.description;
    rating.value = transport.rating;
    isAvailable.value = transport.isAvailable;
  }

  // Search transports
  void searchTransports(String query) {
    if (query.isEmpty) {
      loadItems();
      return;
    }

    final filtered = items.where((transport) {
      return transport.driverName.toLowerCase().contains(query.toLowerCase()) ||
             transport.route.toLowerCase().contains(query.toLowerCase()) ||
             transport.vehicleType.toLowerCase().contains(query.toLowerCase());
    }).toList();

    items.value = filtered;
  }

  // Form validation
  bool _validateForm() {
    if (driverNameController.text.trim().isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال اسم السائق');
      return false;
    }
    if (phoneController.text.trim().isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال رقم الهاتف');
      return false;
    }
    if (vehicleTypeController.text.trim().isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال نوع المركبة');
      return false;
    }
    if (routeController.text.trim().isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال المسار');
      return false;
    }
    if (priceController.text.trim().isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال السعر');
      return false;
    }
    return true;
  }

  // Clear form
  void _clearForm() {
    driverNameController.clear();
    phoneController.clear();
    vehicleTypeController.clear();
    routeController.clear();
    priceController.clear();
    scheduleController.clear();
    capacityController.clear();
    descriptionController.clear();
    rating.value = 4.5;
    isAvailable.value = true;
  }

  // Validation methods for form fields
  String? validateDriverName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'اسم السائق مطلوب';
    }
    if (value.trim().length < 2) {
      return 'اسم السائق يجب أن يكون أكثر من حرفين';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'رقم الهاتف مطلوب';
    }
    if (value.trim().length < 10) {
      return 'رقم الهاتف غير صحيح';
    }
    return null;
  }

  String? validateVehicleType(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'نوع المركبة مطلوب';
    }
    return null;
  }

  String? validateRoute(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'المسار مطلوب';
    }
    return null;
  }

  String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'السعر مطلوب';
    }
    if (double.tryParse(value) == null || double.parse(value) <= 0) {
      return 'يرجى إدخال سعر صحيح';
    }
    return null;
  }

  String? validateCapacity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'السعة مطلوبة';
    }
    if (int.tryParse(value) == null || int.parse(value) <= 0) {
      return 'يرجى إدخال سعة صحيحة';
    }
    return null;
  }
}
