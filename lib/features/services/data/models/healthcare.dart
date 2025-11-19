import 'dart:convert';

class Healthcare {
  final String id;
  final String name;
  final String phoneNumber;
  final String address;
  final String type;
  final List<String> specialties;
  final String workingHours;
  final String description;
  final double rating;
  final bool isAvailable;
  final DateTime createdAt;

  Healthcare({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.address,
    required this.type,
    required this.specialties,
    required this.workingHours,
    required this.description,
    required this.rating,
    required this.isAvailable,
    required this.createdAt,
  });

  factory Healthcare.fromJson(Map<String, dynamic> json) {
    return Healthcare(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      type: json['type']?.toString() ?? 'صيدلية',
      specialties: _parseSpecialties(json['specialties']),
      workingHours: json['working_hours']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      rating: _parseDouble(json['rating'], defaultValue: 4.5),
      isAvailable: json['is_available'] == true,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }

  static List<String> _parseSpecialties(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      try {
        // إذا كانت JSON string
        final decoded = json.decode(value);
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (e) {
        // إذا لم تكن JSON، قسمها بالفاصلة
        return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      }
    }
    return [];
  }

  static double _parseDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'address': address,
      'type': type,
      'specialties': specialties,
      'working_hours': workingHours,
      'description': description,
      'rating': rating,
      'is_available': isAvailable,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Healthcare copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? address,
    String? type,
    List<String>? specialties,
    String? workingHours,
    String? description,
    double? rating,
    bool? isAvailable,
    DateTime? createdAt,
  }) {
    return Healthcare(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      type: type ?? this.type,
      specialties: specialties ?? this.specialties,
      workingHours: workingHours ?? this.workingHours,
      description: description ?? this.description,
      rating: rating ?? this.rating,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
