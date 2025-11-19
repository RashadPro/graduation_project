class Industrial {
  final String id;
  final String name;
  final String profession; // المهنة
  final String phoneNumber;
  final String address;
  final String iconPath;
  final double rating;
  final bool isAvailable;
  final String description;
  final List<String> services; // الخدمات المتاحة
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Industrial({
    required this.id,
    required this.name,
    required this.profession,
    required this.phoneNumber,
    required this.address,
    required this.iconPath,
    this.rating = 0.0,
    this.isAvailable = true,
    this.description = '',
    this.services = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Industrial.fromJson(Map<String, dynamic> json) {
    return Industrial(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      profession: json['profession'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      address: json['address'] ?? '',
      iconPath: json['icon_path'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      isAvailable: json['is_available'] ?? true,
      description: json['description'] ?? '',
      services: json['services'] != null 
          ? List<String>.from(json['services']) 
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
      'profession': profession,
      'phone_number': phoneNumber,
      'address': address,
      'icon_path': iconPath,
      'rating': rating,
      'is_available': isAvailable,
      'description': description,
      'services': services,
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
