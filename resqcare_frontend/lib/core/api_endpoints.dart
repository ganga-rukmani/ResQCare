// File: lib/core/api_endpoints.dart
// API Endpoints Configuration

class ApiEndpoints {
  // Base URL - Change this based on environment
  // For Android Emulator: Use 10.0.2.2
  // For iOS Simulator: Use localhost or your computer's IP
  // For Physical Device: Use your computer's IP address (e.g., 192.168.1.100)
  static const String baseUrl = 'http://10.0.2.2:8080/api';
  
  // Alternative URLs (comment/uncomment as needed)
  // static const String baseUrl = 'http://localhost:8080/api'; // For iOS Simulator
  // static const String baseUrl = 'http://192.168.1.100:8080/api'; // For Physical Device
  
  // ==================== AUTH ENDPOINTS ====================
  
  /// Login endpoint
  /// POST /api/auth/login
  /// Body: { "email": "user@example.com", "password": "password123" }
  static const String login = '/auth/login';
  
  /// Register endpoint
  /// POST /api/auth/register
  /// Body: { "name": "John", "email": "john@example.com", "phone": "1234567890", "password": "password", "userType": "CITIZEN" }
  static const String register = '/auth/register';
  
  /// Get user profile
  /// GET /api/auth/profile
  /// Headers: { "Authorization": "Bearer TOKEN" }
  static const String profile = '/auth/profile';
  
  /// Update user profile
  /// PUT /api/auth/profile
  /// Headers: { "Authorization": "Bearer TOKEN" }
  /// Body: { "name": "New Name", "phone": "9876543210" }
  static const String updateProfile = '/auth/profile';
  
  /// Logout endpoint (client-side only, no backend call needed)
  static const String logout = '/auth/logout';
  
  // ==================== REPORT ENDPOINTS ====================
  
  /// Create a new report
  /// POST /api/reports/create
  /// Headers: { "Authorization": "Bearer TOKEN" }
  /// Body: { "reportType": "CHILD", "description": "...", "imageUrl": "...", "latitude": 11.0, "longitude": 76.0, "location": "..." }
  static const String createReport = '/reports/create';
  
  /// Get all reports (with pagination)
  /// GET /api/reports?page=0&size=10&status=PENDING
  /// Headers: { "Authorization": "Bearer TOKEN" }
  static const String allReports = '/reports';
  
  /// Get my reports (reports created by current user)
  /// GET /api/reports/my-reports
  /// Headers: { "Authorization": "Bearer TOKEN" }
  static const String myReports = '/reports/my-reports';
  
  /// Get nearby reports (for orphanages)
  /// GET /api/reports/nearby?latitude=11.0&longitude=76.0&radius=10
  /// Headers: { "Authorization": "Bearer TOKEN" }
  static const String nearbyReports = '/reports/nearby';
  
  /// Get report by ID
  /// GET /api/reports/{id}
  /// Headers: { "Authorization": "Bearer TOKEN" }
  static String getReportById(int id) => '/reports/$id';
  
  /// Update report status (accept/reject/complete)
  /// PUT /api/reports/{id}/status
  /// Headers: { "Authorization": "Bearer TOKEN" }
  /// Body: { "status": "ACCEPTED", "rescueNotes": "...", "rescueProof": "..." }
  static String updateReportStatus(int id) => '/reports/$id/status';
  
  // ==================== ORPHANAGE ENDPOINTS ====================
  
  /// Get all orphanages (with filters)
  /// GET /api/orphanages?page=0&size=20&type=orphanage&verified=true&search=happy
  static const String orphanages = '/orphanages';
  
  /// Get nearby orphanages
  /// GET /api/orphanages/nearby?latitude=11.0&longitude=76.0&radius=10&type=orphanage
  static const String nearbyOrphanages = '/orphanages/nearby';
  
  /// Get orphanage by ID
  /// GET /api/orphanages/{id}
  static String getOrphanageById(int id) => '/orphanages/$id';
  
  /// Update orphanage profile
  /// PUT /api/orphanages/{id}
  /// Headers: { "Authorization": "Bearer TOKEN" }
  /// Body: { "name": "...", "capacity": 50, "currentOccupancy": 45, ... }
  static String updateOrphanage(int id) => '/orphanages/$id';
  
  // ==================== DONATION ENDPOINTS ====================
  
  /// Create a donation
  /// POST /api/donations/create
  /// Headers: { "Authorization": "Bearer TOKEN" }
  /// Body: { "orphanageId": 1, "amount": 5000, "paymentMethod": "upi", "message": "..." }
  static const String createDonation = '/donations/create';
  
  /// Get all donations (with pagination)
  /// GET /api/donations?page=0&size=20&myDonations=true
  /// Headers: { "Authorization": "Bearer TOKEN" }
  static const String donations = '/donations';
  
  /// Get donations by orphanage
  /// GET /api/donations/orphanage/{id}
  static String getDonationsByOrphanage(int id) => '/donations/orphanage/$id';
  
  /// Initiate payment (mock endpoint)
  /// POST /api/donations/payment/initiate
  /// Body: { "orphanageId": 1, "amount": 5000, "paymentMethod": "upi" }
  static const String initiatePayment = '/donations/payment/initiate';
  
  /// Verify payment (mock endpoint)
  /// POST /api/donations/payment/verify
  /// Body: { "transactionId": "TXN123", "paymentId": "PAY123" }
  static const String verifyPayment = '/donations/payment/verify';
  
  // ==================== UPLOAD ENDPOINTS ====================
  
  /// Upload image
  /// POST /api/upload/image
  /// Headers: { "Authorization": "Bearer TOKEN" }
  /// Content-Type: multipart/form-data
  /// Body: FormData with 'image' field
  static const String uploadImage = '/upload/image';
  
  // ==================== STATIC FILE ACCESS ====================
  
  /// Access uploaded files
  /// GET /uploads/{filename}
  static String getUploadedFile(String filename) => '/uploads/$filename';
  
  // ==================== HELPER METHODS ====================
  
  /// Build full URL
  static String fullUrl(String endpoint) {
    return baseUrl + endpoint;
  }
  
  /// Build URL with query parameters
  static String buildUrl(String endpoint, Map<String, dynamic> params) {
    final uri = Uri.parse(baseUrl + endpoint);
    final newUri = uri.replace(queryParameters: params.map((key, value) => MapEntry(key, value.toString())));
    return newUri.toString();
  }
  
  // ==================== PAGINATION HELPERS ====================
  
  /// Build paginated URL
  static String paginated(String endpoint, {int page = 0, int size = 10}) {
    return buildUrl(endpoint, {'page': page, 'size': size});
  }
  
  /// Build filtered orphanages URL
  static String filteredOrphanages({
    int page = 0,
    int size = 20,
    String? type,
    bool? verified,
    String? search,
  }) {
    Map<String, dynamic> params = {'page': page, 'size': size};
    if (type != null) params['type'] = type;
    if (verified != null) params['verified'] = verified;
    if (search != null && search.isNotEmpty) params['search'] = search;
    return buildUrl(orphanages, params);
  }
  
  /// Build nearby reports URL
  static String buildNearbyReports({
    required double latitude,
    required double longitude,
    double radius = 10.0,
  }) {
    return buildUrl(nearbyReports, {
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
    });
  }
  
  /// Build nearby orphanages URL
  static String buildNearbyOrphanages({
    required double latitude,
    required double longitude,
    double radius = 10.0,
    String? type,
  }) {
    Map<String, dynamic> params = {
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
    };
    if (type != null) params['type'] = type;
    return buildUrl(nearbyOrphanages, params);
  }
}

// ==================== API RESPONSE STRUCTURE ====================

/// Standard API Response Format
/// All API responses follow this structure:
/// {
///   "success": true/false,
///   "message": "Success message or error",
///   "data": { ... },
///   "timestamp": "2026-02-15T12:00:00"
/// }

// ==================== HTTP STATUS CODES ====================

class HttpStatusCodes {
  static const int ok = 200;
  static const int created = 201;
  static const int badRequest = 400;
  static const int unauthorized = 401;
  static const int forbidden = 403;
  static const int notFound = 404;
  static const int internalServerError = 500;
}

// ==================== ENVIRONMENT CONFIG ====================

class Environment {
  static const bool isDevelopment = true;
  static const bool isProduction = false;
  
  /// Get appropriate base URL based on environment
  static String get apiBaseUrl {
    if (isProduction) {
      return 'https://api.resqcare.com/api'; // Production URL
    } else {
      return ApiEndpoints.baseUrl; // Development URL
    }
  }
}