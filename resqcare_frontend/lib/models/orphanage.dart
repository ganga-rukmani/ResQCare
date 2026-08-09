class Orphanage {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final double latitude;
  final double longitude;
  final String registrationNumber;
  final String type; // 'orphanage' or 'old_age_home' or 'both'
  final int capacity;
  final int currentOccupancy;
  final List<String> facilities;
  final String description;
  final String? imageUrl;
  final bool isVerified;
  final double rating;
  final int totalDonations;
  final DateTime createdAt;

  Orphanage({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.registrationNumber,
    required this.type,
    required this.capacity,
    required this.currentOccupancy,
    required this.facilities,
    required this.description,
    this.imageUrl,
    this.isVerified = false,
    this.rating = 0.0,
    this.totalDonations = 0,
    required this.createdAt,
  });

  factory Orphanage.fromJson(Map<String, dynamic> json) {
    String parseString(dynamic value, String defaultValue) {
      if (value == null) return defaultValue;
      return value.toString();
    }
    
    return Orphanage(
      id: parseString(json['_id'] ?? json['id'], ''),
      name: parseString(json['name'], ''),
      email: parseString(json['email'], ''),
      phone: parseString(json['phone'], ''),
      address: parseString(json['address'], ''),
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      registrationNumber: parseString(json['registrationNumber'] ?? json['registration_number'], ''),
      type: parseString(json['type'], 'orphanage'),
      capacity: json['capacity'] ?? 0,
      currentOccupancy: json['currentOccupancy'] ?? json['current_occupancy'] ?? 0,
      facilities: json['facilities'] != null
          ? List<String>.from(json['facilities'])
          : [],
      description: parseString(json['description'], ''),
      imageUrl: json['imageUrl'] != null ? parseString(json['imageUrl'], '') : (json['image_url'] != null ? parseString(json['image_url'], '') : null),
      isVerified: json['isVerified'] ?? json['is_verified'] ?? false,
      rating: (json['rating'] ?? 0.0).toDouble(),
      totalDonations: json['totalDonations'] ?? json['total_donations'] ?? 0,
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
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'registrationNumber': registrationNumber,
      'type': type,
      'capacity': capacity,
      'currentOccupancy': currentOccupancy,
      'facilities': facilities,
      'description': description,
      'imageUrl': imageUrl,
      'isVerified': isVerified,
      'rating': rating,
      'totalDonations': totalDonations,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Calculate availability percentage
  double get availabilityPercentage {
    if (capacity == 0) return 0;
    return ((capacity - currentOccupancy) / capacity * 100).clamp(0, 100);
  }

  // Check if orphanage has available space
  bool get hasAvailableSpace => currentOccupancy < capacity;

  // Get distance from a point (to be calculated externally)
  String getDistanceText(double distance) {
    if (distance < 1) {
      return '${(distance * 1000).toStringAsFixed(0)}m away';
    }
    return '${distance.toStringAsFixed(1)}km away';
  }

  Orphanage copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    double? latitude,
    double? longitude,
    String? registrationNumber,
    String? type,
    int? capacity,
    int? currentOccupancy,
    List<String>? facilities,
    String? description,
    String? imageUrl,
    bool? isVerified,
    double? rating,
    int? totalDonations,
    DateTime? createdAt,
  }) {
    return Orphanage(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      type: type ?? this.type,
      capacity: capacity ?? this.capacity,
      currentOccupancy: currentOccupancy ?? this.currentOccupancy,
      facilities: facilities ?? this.facilities,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      totalDonations: totalDonations ?? this.totalDonations,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}