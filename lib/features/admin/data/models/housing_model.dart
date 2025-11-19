class HousingModel {
  final String? id;
  final String title;
  final String? description;
  final double price;
  final String location;
  final String? address;
  final double? latitude;
  final double? longitude;
  final int? bedrooms;
  final int? bathrooms;
  final double? area;
  final String? propertyType;
  final List<String>? amenities;
  final List<String>? images;
  final String? mainImage;
  final bool available;
  final String? ownerId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  HousingModel({
    this.id,
    required this.title,
    this.description,
    required this.price,
    required this.location,
    this.address,
    this.latitude,
    this.longitude,
    this.bedrooms,
    this.bathrooms,
    this.area,
    this.propertyType,
    this.amenities,
    this.images,
    this.mainImage,
    this.available = true,
    this.ownerId,
    this.createdAt,
    this.updatedAt,
  });

  factory HousingModel.fromJson(Map<String, dynamic> json) {
    return HousingModel(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'],
      price: (json['price'] ?? 0).toDouble(),
      location: json['location'] ?? '',
      address: json['address'],
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      bedrooms: json['bedrooms'],
      bathrooms: json['bathrooms'],
      area: json['area'] != null ? (json['area'] as num).toDouble() : null,
      propertyType: json['property_type'],
      amenities: json['amenities'] != null 
          ? List<String>.from(json['amenities']) 
          : null,
      images: json['images'] != null 
          ? List<String>.from(json['images']) 
          : null,
      mainImage: json['main_image'],
      available: json['available'] ?? true,
      ownerId: json['owner_id'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'price': price,
      'location': location,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'area': area,
      'property_type': propertyType,
      'amenities': amenities,
      'images': images,
      'main_image': mainImage,
      'available': available,
      'owner_id': ownerId,
    };
  }

  HousingModel copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    String? location,
    String? address,
    double? latitude,
    double? longitude,
    int? bedrooms,
    int? bathrooms,
    double? area,
    String? propertyType,
    List<String>? amenities,
    List<String>? images,
    String? mainImage,
    bool? available,
    String? ownerId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HousingModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      location: location ?? this.location,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      area: area ?? this.area,
      propertyType: propertyType ?? this.propertyType,
      amenities: amenities ?? this.amenities,
      images: images ?? this.images,
      mainImage: mainImage ?? this.mainImage,
      available: available ?? this.available,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
