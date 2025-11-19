import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/presentation/screens/widgets/water_company_card.dart';
import 'package:nudge/features/admin/presentation/controllers/water_companies_controller.dart';

class WaterCompaniesScreen extends StatefulWidget {
  const WaterCompaniesScreen({super.key});

  @override
  State<WaterCompaniesScreen> createState() => _WaterCompaniesScreenState();
}

class _WaterCompaniesScreenState extends State<WaterCompaniesScreen> {
  final TextEditingController _searchController = TextEditingController();
  late WaterCompaniesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(WaterCompaniesController());
    // تحميل البيانات من Backend عند فتح الشاشة
    _controller.loadWaterCompanies();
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
      _controller.loadWaterCompanies();
    } else {
      _controller.searchWaterCompanies(query);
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
          'شركات المياه',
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
                      color: Color(0xFF4A90E2),
                    ),
                  )
                : const Icon(
                    Icons.refresh,
                    color: Color(0xFF4A90E2),
                  ),
            onPressed: _controller.isLoading.value
                ? null
                : () {
                    _searchController.clear();
                    _controller.loadWaterCompanies();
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
                  hintText: 'ابحث عن شركة مياه...',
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
                  Icons.water_drop,
                  color: Color(0xFF4A90E2),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${_controller.waterCompanies.length} شركة متاحة',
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
                          color: Color(0xFF4A90E2),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'تحديث...',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF4A90E2),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'الأسعار بالجنيه المصري',
                    style: context.text.bodySmall?.copyWith(
                      color: const Color(0xFF8F9AB0),
                      fontSize: 12,
                    ),
                  ),
              ],
            )),
          ),
          
          // Companies List
          Expanded(
            child: Obx(() {
              if (_controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF4A90E2),
                  ),
                );
              }
              
              if (_controller.waterCompanies.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.water_drop_outlined,
                        size: 64,
                        color: const Color(0xFF8F9AB0).withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد شركات مياه',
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
                          _controller.loadWaterCompanies();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة تحميل'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A90E2),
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
                  await _controller.loadWaterCompanies();
                },
                color: const Color(0xFF4A90E2),
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: _controller.waterCompanies.length,
                  itemBuilder: (context, index) {
                    final company = _controller.waterCompanies[index];
                    return WaterCompanyCard(
                      company: company,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تم اختيار ${company.name}'),
                            backgroundColor: const Color(0xFF4A90E2),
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
