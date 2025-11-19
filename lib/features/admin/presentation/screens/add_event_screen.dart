import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/data/models/event_model.dart';
import 'package:nudge/features/admin/presentation/controllers/admin_events_controller.dart';

class AddEventScreen extends StatelessWidget {
  final EventModel? eventToEdit;
  
  const AddEventScreen({super.key, this.eventToEdit});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminEventsController());
    
    // Load event data if editing
    if (eventToEdit != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.loadEventForEditing(eventToEdit!);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(
          eventToEdit == null ? 'Add New Event' : 'Edit Event',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.purpleButton,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Title
            _buildSectionTitle('Event Title'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: controller.titleController,
              hintText: 'Enter event title',
              icon: Icons.event,
            ),
            const SizedBox(height: 20),

            // Event Description
            _buildSectionTitle('Description'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: controller.descriptionController,
              hintText: 'Enter event description',
              icon: Icons.description,
              maxLines: 3,
            ),
            const SizedBox(height: 20),

            // Event Type
            _buildSectionTitle('Event Type'),
            const SizedBox(height: 8),
            Obx(() => _buildEventTypeDropdown(controller)),
            const SizedBox(height: 20),

            // Location
            _buildSectionTitle('Location'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: controller.locationController,
              hintText: 'Enter event location',
              icon: Icons.location_on,
            ),
            const SizedBox(height: 20),

            // Date and Time Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Date'),
                      const SizedBox(height: 8),
                      Obx(() => _buildDatePicker(context, controller)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Time'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: controller.timeController,
                        hintText: '5:30 PM',
                        icon: Icons.access_time,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Event Image
            _buildSectionTitle('Event Image'),
            const SizedBox(height: 8),
            Obx(() => _buildImagePicker(controller)),
            const SizedBox(height: 40),

            // Submit Button
            Obx(() => _buildSubmitButton(context, controller)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Get.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.titleColor,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral100),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: Get.textTheme.bodyMedium?.copyWith(
            color: AppColors.neutral400,
          ),
          prefixIcon: Icon(icon, color: AppColors.purpleButton),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildEventTypeDropdown(AdminEventsController controller) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral100),
      ),
      child: DropdownButtonFormField<EventType>(
        value: controller.selectedEventType.value,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.category, color: AppColors.purpleButton),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        hint: Text(
          'Select event type',
          style: Get.textTheme.bodyMedium?.copyWith(
            color: AppColors.neutral400,
          ),
        ),
        items: EventType.values.map((type) {
          return DropdownMenuItem<EventType>(
            value: type,
            child: Text(
              type.displayName,
              style: Get.textTheme.bodyMedium?.copyWith(
                color: AppColors.titleColor,
              ),
            ),
          );
        }).toList(),
        onChanged: (EventType? value) {
          if (value != null) {
            controller.selectedEventType.value = value;
          }
        },
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context, AdminEventsController controller) {
    return GestureDetector(
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: controller.selectedDate.value ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: AppColors.purpleButton,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          controller.selectedDate.value = picked;
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.neutral100),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: AppColors.purpleButton),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                controller.selectedDate.value != null
                    ? '${controller.selectedDate.value!.day}/${controller.selectedDate.value!.month}/${controller.selectedDate.value!.year}'
                    : 'Select date',
                style: Get.textTheme.bodyMedium?.copyWith(
                  color: controller.selectedDate.value != null
                      ? AppColors.titleColor
                      : AppColors.neutral400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker(AdminEventsController controller) {
    return GestureDetector(
      onTap: controller.pickImage,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.neutral100,
            style: BorderStyle.solid,
          ),
        ),
        child: controller.selectedImagePath.value.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(controller.selectedImagePath.value),
                  fit: BoxFit.cover,
                ),
              )
            : controller.imageUrl.value.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      controller.imageUrl.value,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildImagePlaceholder();
                      },
                    ),
                  )
                : _buildImagePlaceholder(),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate,
          size: 60,
          color: AppColors.neutral300,
        ),
        const SizedBox(height: 12),
        Text(
          'Tap to add event image',
          style: Get.textTheme.bodyMedium?.copyWith(
            color: AppColors.neutral400,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context, AdminEventsController controller) {
    final isLoading = controller.isCreating.value || 
                     controller.isUpdating.value || 
                     controller.isUploadingImage.value;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading
            ? null
            : () {
                if (eventToEdit == null) {
                  controller.createEvent();
                } else {
                  controller.updateEvent(eventToEdit!);
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.purpleButton,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                ),
              )
            : Text(
                eventToEdit == null ? 'Create Event' : 'Update Event',
                style: Get.textTheme.titleMedium?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
