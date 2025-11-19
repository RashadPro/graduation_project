import 'package:nudge/features/services/data/models/healthcare.dart';
import 'package:nudge/features/services/data/services/general_services_service.dart';

class HealthcareService extends GeneralServicesService<Healthcare> {
  HealthcareService() : super(
    tableName: 'healthcare',
    fromJson: Healthcare.fromJson,
  );

  // Get healthcare by type (صيدلية، مستشفى، معمل)
  Future<List<Healthcare>> getHealthcareByType(String type) async {
    return await getItemsByField('type', type);
  }

  // Get healthcare with emergency service
  Future<List<Healthcare>> getHealthcareWithEmergency() async {
    return await getItemsByField('has_emergency_service', true);
  }

  // Get healthcare that accepts insurance
  Future<List<Healthcare>> getHealthcareWithInsurance() async {
    return await getItemsByField('accepts_insurance', true);
  }

  // Search healthcare
  Future<List<Healthcare>> searchHealthcare(String query) async {
    return await searchItems(query, ['name', 'type', 'address', 'doctor_name']);
  }

  // Get available types
  Future<List<String>> getAvailableTypes() async {
    try {
      final allHealthcare = await getAvailableItems();
      final types = allHealthcare
          .map((healthcare) => healthcare.type)
          .toSet()
          .toList();

      return types;
    } catch (e) {
      throw Exception('Failed to fetch healthcare types: $e');
    }
  }

  // Get available specialties
  Future<List<String>> getAvailableSpecialties() async {
    try {
      final allHealthcare = await getAvailableItems();
      final allSpecialties = <String>[];
      
      for (final healthcare in allHealthcare) {
        allSpecialties.addAll(healthcare.specialties);
      }
      
      return allSpecialties.toSet().toList();
    } catch (e) {
      throw Exception('Failed to fetch specialties: $e');
    }
  }
}
