class Supermarket {
  final String id;
  final String name;
  final String phoneNumber;
  final String address;
  final String iconPath;
  final double rating;
  final bool isAvailable;
  final String description;
  final String openingHours;
  final bool hasDelivery;
  final double deliveryFee;
  final List<String> categories; // فئات المنتجات
  final bool hasOnlineOrdering; // طلب أونلاين
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Supermarket({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.address,
    required this.iconPath,
    this.rating = 0.0,
    this.isAvailable = true,
    this.description = '',
    this.openingHours = '',
    this.hasDelivery = false,
    this.deliveryFee = 0.0,
    this.categories = const [],
    this.hasOnlineOrdering = false,
    this.createdAt,
    this.updatedAt,
  });

  factory Supermarket.fromJson(Map<String, dynamic> json) {
    return Supermarket(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      address: json['address'] ?? '',
      iconPath: json['icon_path'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      isAvailable: json['is_available'] ?? true,
      description: json['description'] ?? '',
      openingHours: json['opening_hours'] ?? '',
      hasDelivery: json['has_delivery'] ?? false,
      deliveryFee: (json['delivery_fee'] ?? 0.0).toDouble(),
      categories: json['categories'] != null 
          ? List<String>.from(json['categories']) 
          : [],
      hasOnlineOrdering: json['has_online_ordering'] ?? false,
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
      'opening_hours': openingHours,
      'has_delivery': hasDelivery,
      'delivery_fee': deliveryFee,
      'categories': categories,
      'has_online_ordering': hasOnlineOrdering,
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
