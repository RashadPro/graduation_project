import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/supermarkets_controller.dart';
import 'package:nudge/features/admin/presentation/screens/add_supermarket_screen.dart';

class AdminSupermarketsScreen extends StatelessWidget {
  const AdminSupermarketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SupermarketsController());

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
          'إدارة السوبر ماركت',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        centerTitle: true,
        actions: [
          Obx(() => IconButton(
            icon: controller.isLoading.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF6C7B7F),
                    ),
                  )
                : const Icon(
                    Icons.refresh,
                    color: Color(0xFF6C7B7F),
                  ),
            onPressed: controller.isLoading.value
                ? null
                : () => controller.loadItems(),
          )),
        ],
      ),
      body: Column(
        children: [
          // Stats Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6C7B7F), Color(0xFF7A8A8F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6C7B7F).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shopping_cart,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إجمالي المتاجر',
                        style: context.text.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Obx(() => Text(
                        '${controller.items.length}',
                        style: context.text.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      )),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Obx(() {
                    final availableCount = controller.items
                        .where((supermarket) => supermarket.isAvailable)
                        .length;
                    return Text(
                      '$availableCount متاح',
                      style: context.text.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          // Search Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  Icons.search,
                  color: Color(0xFF8F9AB0),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن سوبر ماركت...',
                      hintStyle: context.text.bodyMedium?.copyWith(
                        color: const Color(0xFF8F9AB0),
                      ),
                      border: InputBorder.none,
                    ),
                    onChanged: (value) {
                      if (value.isEmpty) {
                        controller.loadItems();
                      } else {
                        controller.searchSupermarkets(value);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Supermarkets List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.items.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF6C7B7F),
                  ),
                );
              }

              if (controller.items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 64,
                        color: const Color(0xFF8F9AB0).withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد متاجر',
                        style: context.text.titleMedium?.copyWith(
                          color: const Color(0xFF8F9AB0),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'ابدأ بإضافة أول متجر',
                        style: context.text.bodyMedium?.copyWith(
                          color: const Color(0xFF8F9AB0),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.items.length,
                itemBuilder: (context, index) {
                  final supermarket = controller.items[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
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
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C7B7F).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.shopping_cart,
                          color: Color(0xFF6C7B7F),
                        ),
                      ),
                      title: Text(
                        supermarket.name,
                        style: context.text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            supermarket.address,
                            style: context.text.bodySmall?.copyWith(
                              color: const Color(0xFF8F9AB0),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              if (supermarket.hasDelivery)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6C7B7F).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'توصيل',
                                    style: context.text.bodySmall?.copyWith(
                                      color: const Color(0xFF6C7B7F),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              if (supermarket.hasOnlineOrdering) ...[
                                if (supermarket.hasDelivery) const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF007AFF).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'أونلاين',
                                    style: context.text.bodySmall?.copyWith(
                                      color: const Color(0xFF007AFF),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: supermarket.isAvailable
                                      ? const Color(0xFF6C7B7F)
                                      : const Color(0xFFFF3B30),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                supermarket.isAvailable ? 'مفتوح' : 'مغلق',
                                style: context.text.bodySmall?.copyWith(
                                  color: supermarket.isAvailable
                                      ? const Color(0xFF6C7B7F)
                                      : const Color(0xFFFF3B30),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: PopupMenuButton(
                        icon: const Icon(Icons.more_vert),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            child: const Row(
                              children: [
                                Icon(Icons.edit, color: Color(0xFF007AFF)),
                                SizedBox(width: 8),
                                Text('تعديل'),
                              ],
                            ),
                            onTap: () {
                              Future.delayed(const Duration(milliseconds: 100), () {
                                Get.to(() => AddSupermarketScreen(supermarketId: supermarket.id));
                              });
                            },
                          ),
                          PopupMenuItem(
                            child: Row(
                              children: [
                                Icon(
                                  supermarket.isAvailable ? Icons.visibility_off : Icons.visibility,
                                  color: const Color(0xFFFF9500),
                                ),
                                const SizedBox(width: 8),
                                Text(supermarket.isAvailable ? 'إخفاء' : 'إظهار'),
                              ],
                            ),
                            onTap: () => controller.toggleAvailability(supermarket.id),
                          ),
                          PopupMenuItem(
                            child: const Row(
                              children: [
                                Icon(Icons.delete, color: Color(0xFFFF3B30)),
                                SizedBox(width: 8),
                                Text('حذف'),
                              ],
                            ),
                            onTap: () {
                              Get.dialog(
                                AlertDialog(
                                  title: const Text('تأكيد الحذف'),
                                  content: Text('هل تريد حذف ${supermarket.name}؟'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Get.back(),
                                      child: const Text('إلغاء'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Get.back();
                                        controller.deleteItem(supermarket.id);
                                      },
                                      child: const Text(
                                        'حذف',
                                        style: TextStyle(color: Color(0xFFFF3B30)),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddSupermarketScreen()),
        backgroundColor: const Color(0xFF6C7B7F),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
