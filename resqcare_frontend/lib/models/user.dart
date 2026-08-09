class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String userType; // 'citizen' or 'orphanage'
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? organizationName;
  final String? registrationNumber;
  final bool isVerified;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.userType,
    this.address,
    this.latitude,
    this.longitude,
    this.organizationName,
    this.registrationNumber,
    this.isVerified = false,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    String parseString(dynamic value, String defaultValue) {
      if (value == null) return defaultValue;
      return value.toString();
    }
    
    return User(
      id: parseString(json['_id'] ?? json['id'], ''),
      name: parseString(json['name'], ''),
      email: parseString(json['email'], ''),
      phone: parseString(json['phone'], ''),
      userType: parseString(json['userType'] ?? json['user_type'], 'citizen'),
      address: json['address'] != null ? parseString(json['address'], '') : null,
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      organizationName: json['organizationName'] != null ? parseString(json['organizationName'], '') : (json['organization_name'] != null ? parseString(json['organization_name'], '') : null),
      registrationNumber: json['registrationNumber'] != null ? parseString(json['registrationNumber'], '') : (json['registration_number'] != null ? parseString(json['registration_number'], '') : null),
      isVerified: json['isVerified'] ?? json['is_verified'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'userType': userType,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'organizationName': organizationName,
      'registrationNumber': registrationNumber,
      'isVerified': isVerified,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? userType,
    String? address,
    double? latitude,
    double? longitude,
    String? organizationName,
    String? registrationNumber,
    bool? isVerified,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      organizationName: organizationName ?? this.organizationName,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}