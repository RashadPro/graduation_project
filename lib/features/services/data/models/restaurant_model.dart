class Restaurant {
  final String id;
  final String name;
  final String phoneNumber;
  final String address;
  final String iconPath;
  final double rating;
  final bool isAvailable;
  final String description;
  final String cuisine; // نوع المطبخ
  final String openingHours; // ساعات العمل
  final bool hasDelivery; // توصيل
  final double deliveryFee; // رسوم التوصيل
  final List<String> specialties; // التخصصات
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Restaurant({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.address,
    required this.iconPath,
    this.rating = 0.0,
    this.isAvailable = true,
    this.description = '',
    this.cuisine = '',
    this.openingHours = '',
    this.hasDelivery = false,
    this.deliveryFee = 0.0,
    this.specialties = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      address: json['address'] ?? '',
      iconPath: json['icon_path'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      isAvailable: json['is_available'] ?? true,
      description: json['description'] ?? '',
      cuisine: json['cuisine'] ?? '',
      openingHours: json['opening_hours'] ?? '',
      hasDelivery: json['has_delivery'] ?? false,
      deliveryFee: (json['delivery_fee'] ?? 0.0).toDouble(),
      specialties: json['specialties'] != null 
          ? List<String>.from(json['specialties']) 
          : [],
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
      'name': name,
      'phone_number': phoneNumber,
      'address': address,
      'icon_path': iconPath,
      'rating': rating,
      'is_available': isAvailable,
      'description': description,
      'cuisine': cuisine,
      'opening_hours': openingHours,
      'has_delivery': hasDelivery,
      'delivery_fee': deliveryFee,
      'specialties': specialties,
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
