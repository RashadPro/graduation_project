import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/data/models/supermarket_model.dart';
import 'package:nudge/features/services/data/services/supermarkets_service.dart';
import 'package:nudge/features/services/presentation/screens/widgets/supermarket_card.dart';

class SupermarketsScreen extends StatefulWidget {
  const SupermarketsScreen({super.key});

  @override
  State<SupermarketsScreen> createState() => _SupermarketsScreenState();
}

class _SupermarketsScreenState extends State<SupermarketsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final SupermarketsService _service = SupermarketsService();
  
  var isLoading = false.obs;
  var supermarkets = <Supermarket>[].obs;
  var selectedFilter = 'الكل'.obs;

  final List<String> filters = ['الكل', 'توصيل متاح', 'طلب أونلاين', 'مفتوح الآن'];

  @override
  void initState() {
    super.initState();
    loadSupermarkets();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadSupermarkets() async {
    try {
      isLoading.value = true;
      final result = await _service.getAllItems();
      supermarkets.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل السوبر ماركت: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      loadSupermarkets();
    } else {
      _searchSupermarkets(query);
    }
  }

  Future<void> _searchSupermarkets(String query) async {
    try {
      isLoading.value = true;
      final result = await _service.searchSupermarkets(query);
      supermarkets.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في البحث: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _applyFilter(String filter) {
    selectedFilter.value = filter;
    switch (filter) {
      case 'توصيل متاح':
        _filterByDelivery();
        break;
      case 'طلب أونلاين':
        _filterByOnlineOrdering();
        break;
      case 'مفتوح الآن':
        // TODO: Implement opening hours filter
        loadSupermarkets();
        break;
      default:
        loadSupermarkets();
    }
  }

  Future<void> _filterByDelivery() async {
    try {
      isLoading.value = true;
      final result = await _service.getSupermarketsWithDelivery();
      supermarkets.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل السوبر ماركت: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _filterByOnlineOrdering() async {
    try {
      isLoading.value = true;
      final result = await _service.getSupermarketsWithOnlineOrdering();
      supermarkets.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل السوبر ماركت: $e');
    } finally {
      isLoading.value = false;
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
          'السوبر ماركت والمتاجر',
          style: context.text.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        centerTitle: true,
        actions: [
          Obx(() => IconButton(
            icon: isLoading.value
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
            onPressed: isLoading.value
                ? null
                : () {
                    _searchController.clear();
                    selectedFilter.value = 'الكل';
                    loadSupermarkets();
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
                  hintText: 'ابحث عن سوبر ماركت أو متجر...',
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
          
          // Filters
          Container(
            color: Colors.white,
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: filters.length,
              itemBuilder: (context, index) {
                final filter = filters[index];
                return Obx(() => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: selectedFilter.value == filter,
                    onSelected: (selected) => _applyFilter(filter),
                    selectedColor: const Color(0xFF6C7B7F).withOpacity(0.2),
                    checkmarkColor: const Color(0xFF6C7B7F),
                    labelStyle: TextStyle(
                      color: selectedFilter.value == filter
                          ? const Color(0xFF6C7B7F)
                          : const Color(0xFF8F9AB0),
                      fontWeight: selectedFilter.value == filter
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ));
              },
            ),
          ),
          
          // Header Info
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Obx(() => Row(
              children: [
                const Icon(
                  Icons.shopping_cart,
                  color: Color(0xFF6C7B7F),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${supermarkets.length} متجر متاح',
                  style: context.text.bodyMedium?.copyWith(
                    color: const Color(0xFF8F9AB0),
                  ),
                ),
                const Spacer(),
                if (isLoading.value)
                  Row(
                    children: [
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF6C7B7F),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'تحديث...',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF6C7B7F),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'تسوق آمن',
                    style: context.text.bodySmall?.copyWith(
                      color: const Color(0xFF8F9AB0),
                      fontSize: 12,
                    ),
                  ),
              ],
            )),
          ),
          
          // Supermarkets List
          Expanded(
            child: Obx(() {
              if (isLoading.value && supermarkets.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF6C7B7F),
                  ),
                );
              }
              
              if (supermarkets.isEmpty) {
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
                        'جرب البحث بكلمات أخرى أو غير الفلتر',
                        style: context.text.bodyMedium?.copyWith(
                          color: const Color(0xFF8F9AB0),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          _searchController.clear();
                          selectedFilter.value = 'الكل';
                          loadSupermarkets();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة تحميل'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C7B7F),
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
                  selectedFilter.value = 'الكل';
                  await loadSupermarkets();
                },
                color: const Color(0xFF6C7B7F),
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: supermarkets.length,
                  itemBuilder: (context, index) {
                    final supermarket = supermarkets[index];
                    return SupermarketCard(
                      supermarket: supermarket,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تم اختيار ${supermarket.name}'),
                            backgroundColor: const Color(0xFF6C7B7F),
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
