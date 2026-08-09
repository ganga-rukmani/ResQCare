class AppConstants {
  // App Info
  static const String appName = 'ResQCare';
  static const String appTagline = 'Connecting Hearts, Saving Lives';
  
  // User Types
  static const String userTypeCitizen = 'CITIZEN';
  static const String userTypeOrphanage = 'ORPHANAGE';
  
  // Report Status
  static const String statusPending = 'pending';
  static const String statusAccepted = 'accepted';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusRejected = 'rejected';
  
  // Report Types
  static const String reportTypeChild = 'CHILD';
  static const String reportTypeElderly = 'ELDERLY';
  
  // Storage Keys
  static const String keyToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserType = 'user_type';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  
  // API Configuration
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000;
  
  // Map Configuration
  static const double defaultLatitude = 11.0168; // Coimbatore
  static const double defaultLongitude = 76.9558;
  static const double defaultZoom = 14.0;
  static const double searchRadius = 10.0; // km
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 20;
  static const int minPhoneLength = 10;
  static const int maxPhoneLength = 15;
  
  // UI
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  static const double buttonHeight = 50.0;
  
  // Donation
  static const List<int> donationAmounts = [100, 500, 1000, 2000, 5000];
}