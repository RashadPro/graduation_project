import 'package:nudge/features/services/data/models/industrial_model.dart';
import 'package:nudge/features/services/data/services/general_services_service.dart';

class IndustrialsService extends GeneralServicesService<Industrial> {
  IndustrialsService() : super(
    tableName: 'industrials',
    fromJson: Industrial.fromJson,
  );

  // Get industrials by profession
  Future<List<Industrial>> getIndustrialsByProfession(String profession) async {
    return await getItemsByField('profession', profession);
  }

  // Search industrials by name, profession, or services
  Future<List<Industrial>> searchIndustrials(String query) async {
    return await searchItems(query, ['name', 'profession', 'address']);
  }

  // Get available professions
  Future<List<String>> getAvailableProfessions() async {
    try {
      final allIndustrials = await getAvailableItems();
      final professions = allIndustrials
          .map((industrial) => industrial.profession)
          .toSet()
          .toList();

      return professions;
    } catch (e) {
      throw Exception('Failed to fetch professions: $e');
    }
  }
}
