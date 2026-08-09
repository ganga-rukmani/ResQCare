import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_endpoints.dart';
import '../models/user.dart';

class AuthService extends ChangeNotifier {
  User? _currentUser;
  String? _token;

  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _currentUser != null;

  AuthService() {
    _loadUserFromStorage();
  }

  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('token');
      final userJson = prefs.getString('user');
      if (_token != null && userJson != null) {
        _currentUser = User.fromJson(jsonDecode(userJson));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.login}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final responseData = data['data'];
        _token = responseData['token']?.toString();
        _currentUser = User.fromJson(responseData['user']);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', _token!);
        await prefs.setString('user', jsonEncode(_currentUser!.toJson()));
        
        notifyListeners();
        return {'success': true};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String userType,
    String? organizationName,
    String? registrationNumber,
    String? address,
    double? latitude,
    double? longitude,
    String? type,
    int? capacity,
    int? currentOccupancy,
    String? emergencyPhone,
    String? website,
    String? description,
    List<String>? facilities,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'userType': userType.toUpperCase(),
      };

      if (organizationName != null) body['organizationName'] = organizationName;
      if (registrationNumber != null) body['registrationNumber'] = registrationNumber;
      if (address != null) body['address'] = address;
      if (latitude != null) body['latitude'] = latitude;
      if (longitude != null) body['longitude'] = longitude;
      if (type != null) body['type'] = type;
      if (capacity != null) body['capacity'] = capacity;
      if (currentOccupancy != null) body['currentOccupancy'] = currentOccupancy;
      if (emergencyPhone != null) body['emergencyPhone'] = emergencyPhone;
      if (website != null) body['website'] = website;
      if (description != null) body['description'] = description;
      if (facilities != null && facilities.isNotEmpty) body['facilities'] = facilities;

      final response = await http.post(
        Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.register}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = data['data'];
        if (responseData != null && responseData['token'] != null) {
          _token = responseData['token']?.toString();
          _currentUser = User.fromJson(responseData['user']);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', _token!);
          await prefs.setString('user', jsonEncode(_currentUser!.toJson()));
          notifyListeners();
        }
        return {'success': true};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Registration failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<void> logout() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
