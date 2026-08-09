class Report {
  final String id;
  final String reportedBy;
  final String reporterName;
  final String reportType; // 'child' or 'elderly'
  final String description;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final String location;
  final String status; // 'pending', 'accepted', 'in_progress', 'completed', 'rejected'
  final String? acceptedBy;
  final String? orphanageName;
  final String? rescueProof;
  final String? rescueNotes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Report({
    required this.id,
    required this.reportedBy,
    required this.reporterName,
    required this.reportType,
    required this.description,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.location,
    required this.status,
    this.acceptedBy,
    this.orphanageName,
    this.rescueProof,
    this.rescueNotes,
    required this.createdAt,
    this.updatedAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    String parseString(dynamic value, String defaultValue) {
      if (value == null) return defaultValue;
      return value.toString();
    }
    
    return Report(
      id: parseString(json['_id'] ?? json['id'], ''),
      reportedBy: parseString(json['reportedBy'] ?? json['reported_by'], ''),
      reporterName: parseString(json['reporterName'] ?? json['reporter_name'], 'Anonymous'),
      reportType: parseString(json['reportType'] ?? json['report_type'], 'child'),
      description: parseString(json['description'], ''),
      imageUrl: parseString(json['imageUrl'] ?? json['image_url'], ''),
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      location: parseString(json['location'], ''),
      status: parseString(json['status'], 'pending'),
      acceptedBy: json['acceptedBy'] != null ? parseString(json['acceptedBy'], '') : (json['accepted_by'] != null ? parseString(json['accepted_by'], '') : null),
      orphanageName: json['orphanageName'] != null ? parseString(json['orphanageName'], '') : (json['orphanage_name'] != null ? parseString(json['orphanage_name'], '') : null),
      rescueProof: json['rescueProof'] != null ? parseString(json['rescueProof'], '') : (json['rescue_proof'] != null ? parseString(json['rescue_proof'], '') : null),
      rescueNotes: json['rescueNotes'] != null ? parseString(json['rescueNotes'], '') : (json['rescue_notes'] != null ? parseString(json['rescue_notes'], '') : null),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reportedBy': reportedBy,
      'reporterName': reporterName,
      'reportType': reportType,
      'description': description,
      'imageUrl': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'location': location,
      'status': status,
      'acceptedBy': acceptedBy,
      'orphanageName': orphanageName,
      'rescueProof': rescueProof,
      'rescueNotes': rescueNotes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  Report copyWith({
    String? id,
    String? reportedBy,
    String? reporterName,
    String? reportType,
    String? description,
    String? imageUrl,
    double? latitude,
    double? longitude,
    String? location,
    String? status,
    String? acceptedBy,
    String? orphanageName,
    String? rescueProof,
    String? rescueNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Report(
      id: id ?? this.id,
      reportedBy: reportedBy ?? this.reportedBy,
      reporterName: reporterName ?? this.reporterName,
      reportType: reportType ?? this.reportType,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      location: location ?? this.location,
      status: status ?? this.status,
      acceptedBy: acceptedBy ?? this.acceptedBy,
      orphanageName: orphanageName ?? this.orphanageName,
      rescueProof: rescueProof ?? this.rescueProof,
      rescueNotes: rescueNotes ?? this.rescueNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}