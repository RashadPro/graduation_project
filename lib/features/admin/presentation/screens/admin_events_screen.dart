import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/data/models/event_model.dart';
import 'package:nudge/features/admin/presentation/controllers/admin_events_controller.dart';
import 'package:nudge/features/admin/presentation/screens/add_event_screen.dart';

class AdminEventsScreen extends StatelessWidget {
  const AdminEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminEventsController());

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(
          'Manage Events',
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
            icon: const Icon(Icons.add, color: AppColors.white),
            onPressed: () => Get.to(() => const AddEventScreen()),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.purpleButton,
                  AppColors.purpleButton.withOpacity(0.8),
                ],
              ),
            ),
            child: Obx(() => _buildStatsSection(controller)),
          ),

          // Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search events...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.neutral100),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.neutral100),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.purpleButton),
                    ),
                  ),
                  onChanged: controller.searchEvents,
                ),
                const SizedBox(height: 12),

                // Event Type Filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', null, controller),
                      ...EventType.values.map((type) =>
                          _buildFilterChip(type.displayName, type, controller)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Events List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.filteredEvents.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.filteredEvents.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final event = controller.filteredEvents[index];
                  return _buildEventCard(context, event, controller);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(AdminEventsController controller) {
    final stats = controller.eventsStats;
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Events',
            stats['total']?.toString() ?? '0',
            Icons.event,
            AppColors.white,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Events Around You',
            stats['events_around_you']?.toString() ?? '0',
            Icons.location_on,
            AppColors.white,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Networking',
            stats['networking']?.toString() ?? '0',
            Icons.people,
            AppColors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Get.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Get.textTheme.bodySmall?.copyWith(
              color: color.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, EventType? type, AdminEventsController controller) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: false, // You can implement selection logic here
        onSelected: (selected) => controller.filterEventsByType(type),
        backgroundColor: AppColors.neutral50,
        selectedColor: AppColors.purpleButton.withOpacity(0.2),
        checkmarkColor: AppColors.purpleButton,
        labelStyle: Get.textTheme.bodyMedium?.copyWith(
          color: AppColors.titleColor,
        ),
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, EventModel event, AdminEventsController controller) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Event Image
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.neutral50,
                  ),
                  child: event.imageUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            event.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.event,
                                color: AppColors.purpleButton,
                                size: 30,
                              );
                            },
                          ),
                        )
                      : Icon(
                          Icons.event,
                          color: AppColors.purpleButton,
                          size: 30,
                        ),
                ),
                const SizedBox(width: 16),

                // Event Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: context.text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.titleColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        event.type.displayName,
                        style: context.text.bodySmall?.copyWith(
                          color: AppColors.purpleButton,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 14,
                            color: AppColors.neutral400,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              event.location,
                              style: context.text.bodySmall?.copyWith(
                                color: AppColors.neutral400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Actions
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        Get.to(() => AddEventScreen(eventToEdit: event));
                        break;
                      case 'delete':
                        controller.deleteEvent(event);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Event Date and Time
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: AppColors.purpleButton,
                ),
                const SizedBox(width: 8),
                Text(
                  '${event.date.day}/${event.date.month}/${event.date.year}',
                  style: context.text.bodyMedium?.copyWith(
                    color: AppColors.titleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: AppColors.purpleButton,
                ),
                const SizedBox(width: 8),
                Text(
                  event.time,
                  style: context.text.bodyMedium?.copyWith(
                    color: AppColors.titleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Event Description
            Text(
              event.description,
              style: context.text.bodySmall?.copyWith(
                color: AppColors.neutral500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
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
            Icons.event_note,
            size: 80,
            color: AppColors.neutral300,
          ),
          const SizedBox(height: 16),
          Text(
            'No Events Found',
            style: Get.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.titleColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first event to get started',
            style: Get.textTheme.bodyMedium?.copyWith(
              color: AppColors.neutral400,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Get.to(() => const AddEventScreen()),
            icon: const Icon(Icons.add),
            label: const Text('Add Event'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.purpleButton,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
