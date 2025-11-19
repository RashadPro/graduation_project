class WaterCompany {
  final String id;
  final String name;
  final String iconPath;
  final String phoneNumber;
  final double pricePerGallon;
  final String address;
  final double rating;
  final bool isAvailable;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  WaterCompany({
    required this.id,
    required this.name,
    required this.iconPath,
    required this.phoneNumber,
    required this.pricePerGallon,
    required this.address,
    this.rating = 0.0,
    this.isAvailable = true,
    this.createdAt,
    this.updatedAt,
  });

  factory WaterCompany.fromJson(Map<String, dynamic> json) {
    return WaterCompany(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      iconPath: json['icon_path'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      pricePerGallon: (json['price_per_gallon'] ?? 0.0).toDouble(),
      address: json['address'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      isAvailable: json['is_available'] ?? true,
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
      'icon_path': iconPath,
      'phone_number': phoneNumber,
      'price_per_gallon': pricePerGallon,
      'address': address,
      'rating': rating,
      'is_available': isAvailable,
    };
    
    // إضافة ID فقط إذا لم يكن فارغاً
    if (id.isNotEmpty) {
      json['id'] = id;
    }
    
    // إضافة التواريخ فقط إذا كانت موجودة
    if (createdAt != null) {
      json['created_at'] = createdAt!.toIso8601String();
    }
    if (updatedAt != null) {
      json['updated_at'] = updatedAt!.toIso8601String();
    }
    
    return json;
  }
}
