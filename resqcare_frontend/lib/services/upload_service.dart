// File: lib/services/upload_service.dart
// File Upload Service

import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../core/api_endpoints.dart';

class UploadService {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// Upload image and return URL
  Future<String> uploadImage(File imageFile) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiEndpoints.baseUrl}/upload/image'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data']['url'];
      } else {
        throw Exception('Failed to upload image: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Upload error: ${e.toString()}');
    }
  }

  /// Upload multiple images
  Future<List<String>> uploadMultipleImages(List<File> imageFiles) async {
    List<String> urls = [];
    
    for (var file in imageFiles) {
      try {
        final url = await uploadImage(file);
        urls.add(url);
      } catch (e) {
        // Continue with other files even if one fails
        print('Failed to upload ${file.path}: $e');
      }
    }
    
    return urls;
  }
}