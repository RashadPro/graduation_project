class Transport {
  final String id;
  final String driverName;
  final String phoneNumber;
  final String vehicleType; // نوع المركبة
  final String route; // المسار
  final String iconPath;
  final double rating;
  final bool isAvailable;
  final String description;
  final List<String> schedule; // المواعيد
  final double pricePerKm; // السعر لكل كيلو
  final String licensePlate; // رقم اللوحة
  final int capacity; // السعة
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Transport({
    required this.id,
    required this.driverName,
    required this.phoneNumber,
    required this.vehicleType,
    required this.route,
    required this.iconPath,
    this.rating = 0.0,
    this.isAvailable = true,
    this.description = '',
    this.schedule = const [],
    this.pricePerKm = 0.0,
    this.licensePlate = '',
    this.capacity = 1,
    this.createdAt,
    this.updatedAt,
  });

  factory Transport.fromJson(Map<String, dynamic> json) {
    return Transport(
      id: json['id'] ?? '',
      driverName: json['driver_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      vehicleType: json['vehicle_type'] ?? '',
      route: json['route'] ?? '',
      iconPath: json['icon_path'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      isAvailable: json['is_available'] ?? true,
      description: json['description'] ?? '',
      schedule: json['schedule'] != null 
          ? List<String>.from(json['schedule']) 
          : [],
      pricePerKm: (json['price_per_km'] ?? 0.0).toDouble(),
      licensePlate: json['license_plate'] ?? '',
      capacity: json['capacity'] ?? 1,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'driver_name': driverName,
      'phone_number': phoneNumber,
      'vehicle_type': vehicleType,
      'route': route,
      'icon_path': iconPath,
      'rating': rating,
      'is_available': isAvailable,
      'description': description,
      'schedule': schedule,
      'price_per_km': pricePerKm,
      'license_plate': licensePlate,
      'capacity': capacity,
    };
    
    if (id.isNotEmpty) {
      json['id'] = id;
    }
    
    if (createdAt != null) {
      json['created_at'] = createdAt!.toIso8601String();
    }
    if (updatedAt != null) {
      json['updated_at'] = updatedAt!.toIso8601String();
    }
    
    return json;
  }
}
