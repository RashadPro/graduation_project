import 'package:get/get.dart';
import 'package:nudge/features/places/data/source/places_remote_source.dart';
import 'package:nudge/features/admin/data/models/housing_model.dart';
import 'package:nudge/features/admin/data/services/housing_service.dart';

class PlacesController extends GetxController {
  PlacesController({required this.remoteSource});

  final PlacesRemoteSource remoteSource;
  final HousingService _housingService = HousingService();

  // Observable lists
  final RxList<HousingModel> allHousing = <HousingModel>[].obs;
  final RxList<HousingModel> filteredHousing = <HousingModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString selectedCategory = 'All'.obs;

  @override
  void onInit() {
    super.onInit();
    loadHousing();
  }

  // Load housing from database
  Future<void> loadHousing() async {
    try {
      isLoading.value = true;
      allHousing.value = await _housingService.getAllHousing(available: true);
      filteredHousing.value = allHousing;
    } catch (e) {
      print('Error loading housing: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Filter by category
  void filterByCategory(String category) {
    selectedCategory.value = category;
    
    if (category == 'All' || category.isEmpty) {
      filteredHousing.value = allHousing;
    } else {
      filteredHousing.value = allHousing
          .where((housing) => 
              housing.propertyType?.toLowerCase() == category.toLowerCase())
          .toList();
    }
  }

  // Get recommended housing (first 5)
  List<HousingModel> get recommendedHousing {
    return filteredHousing.take(5).toList();
  }

  // Get nearby housing (next 5)
  List<HousingModel> get nearbyHousing {
    return filteredHousing.skip(5).take(5).toList();
  }

  // Refresh data
  Future<void> refresh() async {
    await loadHousing();
  }
}
