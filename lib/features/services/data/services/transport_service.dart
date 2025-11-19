import 'package:nudge/features/services/data/models/transport.dart';
import 'package:nudge/features/services/data/services/general_services_service.dart';

class TransportService extends GeneralServicesService<Transport> {
  TransportService() : super(
    tableName: 'transport',
    fromJson: Transport.fromJson,
  );

  // Get transport by vehicle type
  Future<List<Transport>> getTransportByVehicleType(String vehicleType) async {
    return await getItemsByField('vehicle_type', vehicleType);
  }

  // Search transport
  Future<List<Transport>> searchTransport(String query) async {
    return await searchItems(query, ['driver_name', 'vehicle_type', 'route']);
  }

  // Get available vehicle types
  Future<List<String>> getAvailableVehicleTypes() async {
    try {
      final allTransport = await getAvailableItems();
      final vehicleTypes = allTransport
          .map((transport) => transport.vehicleType)
          .toSet()
          .toList();

      return vehicleTypes;
    } catch (e) {
      throw Exception('Failed to fetch vehicle types: $e');
    }
  }

  // Get available routes
  Future<List<String>> getAvailableRoutes() async {
    try {
      final allTransport = await getAvailableItems();
      final routes = allTransport
          .map((transport) => transport.route)
          .toSet()
          .toList();

      return routes;
    } catch (e) {
      throw Exception('Failed to fetch routes: $e');
    }
  }
}
