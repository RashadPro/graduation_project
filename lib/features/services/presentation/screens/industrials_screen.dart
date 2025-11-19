import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/industrials_controller.dart';
import 'package:nudge/features/services/presentation/screens/widgets/industrial_card.dart';

class IndustrialsScreen extends StatefulWidget {
  const IndustrialsScreen({super.key});

  @override
  State<IndustrialsScreen> createState() => _IndustrialsScreenState();
}

class _IndustrialsScreenState extends State<IndustrialsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late IndustrialsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(IndustrialsController());
    _controller.loadItems();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      _controller.loadItems();
    } else {
      _controller.searchIndustrials(query);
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
          'الصناعيين والحرفيين',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        centerTitle: true,
        actions: [
          Obx(() => IconButton(
            icon: _controller.isLoading.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF8E8E93),
                    ),
                  )
                : const Icon(
                    Icons.refresh,
                    color: Color(0xFF8E8E93),
                  ),
            onPressed: _controller.isLoading.value
                ? null
                : () {
                    _searchController.clear();
                    _controller.loadItems();
                  },
          )),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  hintText: 'ابحث عن صناعي أو مهنة...',
                  hintStyle: context.text.bodyMedium?.copyWith(
                    color: const Color(0xFF8F9AB0),
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF8F9AB0),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          
          // Header Info
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Obx(() => Row(
              children: [
                const Icon(
                  Icons.build,
                  color: Color(0xFF8E8E93),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${_controller.items.length} صناعي متاح',
                  style: context.text.bodyMedium?.copyWith(
                    color: const Color(0xFF8F9AB0),
                  ),
                ),
                const Spacer(),
                if (_controller.isLoading.value)
                  Row(
                    children: [
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF8E8E93),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'تحديث...',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF8E8E93),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'خدمات متنوعة',
                    style: context.text.bodySmall?.copyWith(
                      color: const Color(0xFF8F9AB0),
                      fontSize: 12,
                    ),
                  ),
              ],
            )),
          ),
          
          // Industrials List
          Expanded(
            child: Obx(() {
              if (_controller.isLoading.value && _controller.items.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF8E8E93),
                  ),
                );
              }
              
              if (_controller.items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.build_outlined,
                        size: 64,
                        color: const Color(0xFF8F9AB0).withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد صناعيين',
                        style: context.text.titleMedium?.copyWith(
                          color: const Color(0xFF8F9AB0),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'جرب البحث بكلمات أخرى أو تحقق من الاتصال',
                        style: context.text.bodyMedium?.copyWith(
                          color: const Color(0xFF8F9AB0),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          _searchController.clear();
                          _controller.loadItems();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة تحميل'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8E8E93),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              return RefreshIndicator(
                onRefresh: () async {
                  _searchController.clear();
                  await _controller.loadItems();
                },
                color: const Color(0xFF8E8E93),
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: _controller.items.length,
                  itemBuilder: (context, index) {
                    final industrial = _controller.items[index];
                    return IndustrialCard(
                      industrial: industrial,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تم اختيار ${industrial.name}'),
                            backgroundColor: const Color(0xFF8E8E93),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
