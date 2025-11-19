import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/data/models/healthcare.dart';
import 'package:nudge/features/services/data/services/healthcare_service.dart';
import 'package:nudge/features/services/presentation/screens/widgets/healthcare_card.dart';

class HealthcareScreen extends StatefulWidget {
  const HealthcareScreen({super.key});

  @override
  State<HealthcareScreen> createState() => _HealthcareScreenState();
}

class _HealthcareScreenState extends State<HealthcareScreen> {
  final TextEditingController _searchController = TextEditingController();
  final HealthcareService _service = HealthcareService();
  
  var isLoading = false.obs;
  var healthcares = <Healthcare>[].obs;
  var selectedFilter = 'الكل'.obs;

  final List<String> filters = ['الكل', 'صيدلية', 'مستشفى', 'معمل', 'طوارئ', 'تأمين'];

  @override
  void initState() {
    super.initState();
    loadHealthcares();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadHealthcares() async {
    try {
      isLoading.value = true;
      final result = await _service.getAllItems();
      healthcares.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل مؤسسات الرعاية الصحية: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      loadHealthcares();
    } else {
      _searchHealthcares(query);
    }
  }

  Future<void> _searchHealthcares(String query) async {
    try {
      isLoading.value = true;
      final result = await _service.searchHealthcare(query);
      healthcares.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في البحث: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _applyFilter(String filter) {
    selectedFilter.value = filter;
    switch (filter) {
      case 'صيدلية':
      case 'مستشفى':
      case 'معمل':
        _filterByType(filter);
        break;
      case 'طوارئ':
        _filterByEmergency();
        break;
      case 'تأمين':
        _filterByInsurance();
        break;
      default:
        loadHealthcares();
    }
  }

  Future<void> _filterByType(String type) async {
    try {
      isLoading.value = true;
      final result = await _service.getHealthcareByType(type);
      healthcares.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل مؤسسات الرعاية الصحية: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _filterByEmergency() async {
    try {
      isLoading.value = true;
      final result = await _service.getHealthcareWithEmergency();
      healthcares.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل مؤسسات الرعاية الصحية: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _filterByInsurance() async {
    try {
      isLoading.value = true;
      final result = await _service.getHealthcareWithInsurance();
      healthcares.value = result;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل مؤسسات الرعاية الصحية: $e');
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
          'الرعاية الصحية',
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
                      color: Color(0xFF5AC8FA),
                    ),
                  )
                : const Icon(
                    Icons.refresh,
                    color: Color(0xFF5AC8FA),
                  ),
            onPressed: isLoading.value
                ? null
                : () {
                    _searchController.clear();
                    selectedFilter.value = 'الكل';
                    loadHealthcares();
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
                  hintText: 'ابحث عن صيدلية أو مستشفى أو طبيب...',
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
                    selectedColor: const Color(0xFF5AC8FA).withOpacity(0.2),
                    checkmarkColor: const Color(0xFF5AC8FA),
                    labelStyle: TextStyle(
                      color: selectedFilter.value == filter
                          ? const Color(0xFF5AC8FA)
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
                  Icons.local_hospital,
                  color: Color(0xFF5AC8FA),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${healthcares.length} مؤسسة صحية متاحة',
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
                          color: Color(0xFF5AC8FA),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'تحديث...',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF5AC8FA),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'رعاية صحية متميزة',
                    style: context.text.bodySmall?.copyWith(
                      color: const Color(0xFF8F9AB0),
                      fontSize: 12,
                    ),
                  ),
              ],
            )),
          ),
          
          // Healthcare List
          Expanded(
            child: Obx(() {
              if (isLoading.value && healthcares.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF5AC8FA),
                  ),
                );
              }
              
              if (healthcares.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.local_hospital_outlined,
                        size: 64,
                        color: const Color(0xFF8F9AB0).withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد مؤسسات صحية',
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
                          loadHealthcares();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة تحميل'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5AC8FA),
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
                  await loadHealthcares();
                },
                color: const Color(0xFF5AC8FA),
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: healthcares.length,
                  itemBuilder: (context, index) {
                    final healthcare = healthcares[index];
                    return HealthcareCard(
                      healthcare: healthcare,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تم اختيار ${healthcare.name}'),
                            backgroundColor: const Color(0xFF5AC8FA),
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
