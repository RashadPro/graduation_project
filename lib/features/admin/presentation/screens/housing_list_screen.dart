import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/admin_housing_controller.dart';
import 'package:nudge/features/admin/presentation/screens/add_housing_screen.dart';
import 'package:nudge/features/admin/presentation/screens/edit_housing_screen.dart';

class HousingListScreen extends StatelessWidget {
  const HousingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Try to find controller, if not found create one
    final controller = Get.isRegistered<AdminHousingController>()
        ? Get.find<AdminHousingController>()
        : Get.put(AdminHousingController());

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(
          'All Housing',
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
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.white),
            onPressed: () => controller.loadHousing(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.housingList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.home_outlined,
                  size: 80,
                  color: AppColors.neutral300,
                ),
                const SizedBox(height: 24),
                Text(
                  'No housing added yet',
                  style: context.text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.titleColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Add your first housing property',
                  style: context.text.bodyLarge?.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => Get.to(() => const AddHousingScreen()),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Housing'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purpleButton,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: controller.housingList.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final housing = controller.housingList[index];
            return _buildHousingCard(context, housing, controller);
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const AddHousingScreen()),
        backgroundColor: AppColors.purpleButton,
        icon: const Icon(Icons.add, color: AppColors.white),
        label: Text(
          'Add Housing',
          style: context.text.titleMedium?.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildHousingCard(BuildContext context, housing, AdminHousingController controller) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.neutral100,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: housing.mainImage != null && housing.mainImage!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: housing.mainImage!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 200,
                      color: AppColors.neutral50,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.purpleButton,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 200,
                      color: AppColors.neutral50,
                      child: Icon(
                        Icons.home,
                        size: 60,
                        color: AppColors.neutral300,
                      ),
                    ),
                  )
                : Container(
                    height: 200,
                    color: AppColors.neutral50,
                    child: Icon(
                      Icons.home,
                      size: 60,
                      color: AppColors.neutral300,
                    ),
                  ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Status
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        housing.title,
                        style: context.text.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.titleColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: housing.available
                            ? AppColors.appGreen.withOpacity(0.1)
                            : AppColors.appRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        housing.available ? 'Available' : 'Unavailable',
                        style: context.text.bodySmall?.copyWith(
                          color: housing.available
                              ? AppColors.appGreen
                              : AppColors.appRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Location
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppColors.neutral500,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        housing.location,
                        style: context.text.bodyMedium?.copyWith(
                          color: AppColors.neutral500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Property Details
                Row(
                  children: [
                    if (housing.bedrooms != null) ...[
                      _buildDetailChip(
                        context,
                        icon: Icons.bed,
                        text: '${housing.bedrooms} Beds',
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (housing.bathrooms != null) ...[
                      _buildDetailChip(
                        context,
                        icon: Icons.bathroom,
                        text: '${housing.bathrooms} Baths',
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (housing.area != null)
                      _buildDetailChip(
                        context,
                        icon: Icons.square_foot,
                        text: '${housing.area} sqft',
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                // Price
                Text(
                  '\$${housing.price.toStringAsFixed(2)}/month',
                  style: context.text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.purpleButton,
                  ),
                ),
                const SizedBox(height: 16),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Get.to(() => EditHousingScreen(housing: housing));
                        },
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        label: Text(
                          'Edit',
                          style: context.text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.purpleButton,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showDeleteDialog(
                          context,
                          housing.id!,
                          housing.title,
                          controller,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 20),
                        label: Text(
                          'Delete',
                          style: context.text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.appRed.withOpacity(0.1),
                          foregroundColor: AppColors.appRed,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailChip(BuildContext context, {required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.neutral500),
          const SizedBox(width: 4),
          Text(
            text,
            style: context.text.bodySmall?.copyWith(
              color: AppColors.neutral500,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    String id,
    String title,
    AdminHousingController controller,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Delete Housing',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "$title"? This action cannot be undone.',
          style: context.text.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: context.text.titleMedium?.copyWith(
                color: AppColors.neutral500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteHousing(id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.appRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Delete',
              style: context.text.titleMedium?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
