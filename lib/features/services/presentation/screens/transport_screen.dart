import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/data/models/transport.dart';
import 'package:nudge/features/services/data/services/transport_service.dart';
import 'package:nudge/features/services/presentation/screens/widgets/transport_card.dart';

class TransportScreen extends StatefulWidget {
  const TransportScreen({super.key});

  @override
  State<TransportScreen> createState() => _TransportScreenState();
}

class _TransportScreenState extends State<TransportScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TransportService _service = TransportService();
  
  var isLoading = false.obs;
  var transports = <Transport>[].obs;
  var selectedFilter = 'الكل'.obs;

  final List<String> filters = ['الكل', 'ميكروباص', 'تاكسي', 'أتوبيس', 'متاح الآن'];

  @override
  void initState() {
    super.initState();
    loadTransports();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadTransports() async {
    try {
      isLoading.value = true;
      final result = await _service.getAllItems();
      transports.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل وسائل النقل: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      loadTransports();
    } else {
      _searchTransports(query);
    }
  }

  Future<void> _searchTransports(String query) async {
    try {
      isLoading.value = true;
      final result = await _service.searchTransport(query);
      transports.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في البحث: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _applyFilter(String filter) {
    selectedFilter.value = filter;
    switch (filter) {
      case 'ميكروباص':
      case 'تاكسي':
      case 'أتوبيس':
        _filterByVehicleType(filter);
        break;
      case 'متاح الآن':
        _filterByAvailability();
        break;
      default:
        loadTransports();
    }
  }

  Future<void> _filterByVehicleType(String vehicleType) async {
    try {
      isLoading.value = true;
      final result = await _service.getTransportByVehicleType(vehicleType);
      transports.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل وسائل النقل: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _filterByAvailability() async {
    try {
      isLoading.value = true;
      final result = await _service.getAvailableItems();
      transports.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل وسائل النقل: $e');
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
          'النقل والمواصلات',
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
                      color: Color(0xFFFF9500),
                    ),
                  )
                : const Icon(
                    Icons.refresh,
                    color: Color(0xFFFF9500),
                  ),
            onPressed: isLoading.value
                ? null
                : () {
                    _searchController.clear();
                    selectedFilter.value = 'الكل';
                    loadTransports();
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
                  hintText: 'ابحث عن سائق أو مسار...',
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
                    selectedColor: const Color(0xFFFF9500).withOpacity(0.2),
                    checkmarkColor: const Color(0xFFFF9500),
                    labelStyle: TextStyle(
                      color: selectedFilter.value == filter
                          ? const Color(0xFFFF9500)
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
                  Icons.directions_bus,
                  color: Color(0xFFFF9500),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${transports.length} وسيلة نقل متاحة',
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
                          color: Color(0xFFFF9500),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'تحديث...',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFFFF9500),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'نقل آمن',
                    style: context.text.bodySmall?.copyWith(
                      color: const Color(0xFF8F9AB0),
                      fontSize: 12,
                    ),
                  ),
              ],
            )),
          ),
          
          // Transport List
          Expanded(
            child: Obx(() {
              if (isLoading.value && transports.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFFFF9500),
                  ),
                );
              }
              
              if (transports.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.directions_bus_outlined,
                        size: 64,
                        color: const Color(0xFF8F9AB0).withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد وسائل نقل',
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
                          loadTransports();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة تحميل'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF9500),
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
                  await loadTransports();
                },
                color: const Color(0xFFFF9500),
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: transports.length,
                  itemBuilder: (context, index) {
                    final transport = transports[index];
                    return TransportCard(
                      transport: transport,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تم اختيار ${transport.driverName}'),
                            backgroundColor: const Color(0xFFFF9500),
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
