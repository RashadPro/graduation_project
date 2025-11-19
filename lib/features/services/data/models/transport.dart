class Transport {
  final String id;
  final String driverName;
  final String phoneNumber;
  final String vehicleType;
  final String route;
  final double price;
  final String schedule;
  final int capacity;
  final String description;
  final double rating;
  final bool isAvailable;
  final DateTime createdAt;

  Transport({
    required this.id,
    required this.driverName,
    required this.phoneNumber,
    required this.vehicleType,
    required this.route,
    required this.price,
    required this.schedule,
    required this.capacity,
    required this.description,
    required this.rating,
    required this.isAvailable,
    required this.createdAt,
  });

  factory Transport.fromJson(Map<String, dynamic> json) {
    return Transport(
      id: json['id']?.toString() ?? '',
      driverName: json['driver_name']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      vehicleType: json['vehicle_type']?.toString() ?? '',
      route: json['route']?.toString() ?? '',
      price: _parseDouble(json['price']),
      schedule: json['schedule']?.toString() ?? '',
      capacity: _parseInt(json['capacity']),
      description: json['description']?.toString() ?? '',
      rating: _parseDouble(json['rating'], defaultValue: 4.5),
      isAvailable: json['is_available'] == true,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }

  static double _parseDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  static int _parseInt(dynamic value, {int defaultValue = 1}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_name': driverName,
      'phone_number': phoneNumber,
      'vehicle_type': vehicleType,
      'route': route,
      'price': price,
      'schedule': schedule,
      'capacity': capacity,
      'description': description,
      'rating': rating,
      'is_available': isAvailable,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Transport copyWith({
    String? id,
    String? driverName,
    String? phoneNumber,
    String? vehicleType,
    String? route,
    double? price,
    String? schedule,
    int? capacity,
    String? description,
    double? rating,
    bool? isAvailable,
    DateTime? createdAt,
  }) {
    return Transport(
      id: id ?? this.id,
      driverName: driverName ?? this.driverName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      route: route ?? this.route,
      price: price ?? this.price,
      schedule: schedule ?? this.schedule,
      capacity: capacity ?? this.capacity,
      description: description ?? this.description,
      rating: rating ?? this.rating,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
