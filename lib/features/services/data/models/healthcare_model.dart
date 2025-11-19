class Healthcare {
  final String id;
  final String name;
  final String type; // نوع المؤسسة: صيدلية، مستشفى، معمل
  final String phoneNumber;
  final String address;
  final String iconPath;
  final double rating;
  final bool isAvailable;
  final String description;
  final String openingHours;
  final bool hasEmergencyService; // خدمة طوارئ
  final List<String> specialties; // التخصصات
  final bool acceptsInsurance; // يقبل التأمين
  final String doctorName; // اسم الطبيب (للعيادات)
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Healthcare({
    required this.id,
    required this.name,
    required this.type,
    required this.phoneNumber,
    required this.address,
    required this.iconPath,
    this.rating = 0.0,
    this.isAvailable = true,
    this.description = '',
    this.openingHours = '',
    this.hasEmergencyService = false,
    this.specialties = const [],
    this.acceptsInsurance = false,
    this.doctorName = '',
    this.createdAt,
    this.updatedAt,
  });

  factory Healthcare.fromJson(Map<String, dynamic> json) {
    return Healthcare(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      address: json['address'] ?? '',
      iconPath: json['icon_path'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      isAvailable: json['is_available'] ?? true,
      description: json['description'] ?? '',
      openingHours: json['opening_hours'] ?? '',
      hasEmergencyService: json['has_emergency_service'] ?? false,
      specialties: json['specialties'] != null 
          ? List<String>.from(json['specialties']) 
          : [],
      acceptsInsurance: json['accepts_insurance'] ?? false,
      doctorName: json['doctor_name'] ?? '',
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
      'type': type,
      'phone_number': phoneNumber,
      'address': address,
      'icon_path': iconPath,
      'rating': rating,
      'is_available': isAvailable,
      'description': description,
      'opening_hours': openingHours,
      'has_emergency_service': hasEmergencyService,
      'specialties': specialties,
      'accepts_insurance': acceptsInsurance,
      'doctor_name': doctorName,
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
