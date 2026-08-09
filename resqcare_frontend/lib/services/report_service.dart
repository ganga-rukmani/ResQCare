// File: lib/services/report_service.dart (UPDATED)
// Report Service with Smart Matching

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_endpoints.dart';
import 'matching_service.dart';

class ReportService {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// Create a new report with smart matching
  Future<Map<String, dynamic>> createReport({
    required String reportType,
    required String description,
    required String imageUrl,
    required double latitude,
    required double longitude,
    required String location,
  }) async {
    try {
      final token = await _getToken();
      
      // For demo: proceed without authentication
      if (token == null) {
        // Simulate successful report creation
        await Future.delayed(const Duration(seconds: 1));
        return {
          'success': true,
          'data': {
            'id': DateTime.now().millisecondsSinceEpoch,
            'reportType': reportType,
            'description': description,
            'location': location,
            'status': 'PENDING',
          },
          'message': 'Report created successfully (Demo mode)',
        };
      }

      final response = await http.post(
        Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.createReport}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'reportType': reportType,
          'description': description,
          'imageUrl': imageUrl,
          'latitude': latitude,
          'longitude': longitude,
          'location': location,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        
        return {
          'success': true,
          'data': data['data'],
          'message': 'Report created and sent to nearby homes',
        };
      } else {
        final error = json.decode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Failed to create report',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  /// Get all my reports
  Future<List<dynamic>> getMyReports() async {
    try {
      final token = await _getToken();
      if (token == null) return [];

      final response = await http.get(
        Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.myReports}'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'] ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get nearby reports (for orphanage)
  Future<List<dynamic>> getNearbyReports({
    required double latitude,
    required double longitude,
    double radius = 10.0,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) return [];

      final response = await http.get(
        Uri.parse(
          '${ApiEndpoints.baseUrl}${ApiEndpoints.nearbyReports}?latitude=$latitude&longitude=$longitude&radius=$radius',
        ),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'] ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Accept a report (orphanage only)
  Future<Map<String, dynamic>> acceptReport({
    required int reportId,
    String? notes,
  }) async {
    try {
      final token = await _getToken();
      
      // For demo: simulate acceptance
      if (token == null) {
        await Future.delayed(const Duration(milliseconds: 500));
        return {
          'success': true,
          'message': 'Report accepted successfully (Demo mode)',
        };
      }

      final response = await http.put(
        Uri.parse('${ApiEndpoints.baseUrl}/reports/$reportId/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'status': 'ACCEPTED',
          'rescueNotes': notes,
        }),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Report accepted successfully',
        };
      } else {
        final error = json.decode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Failed to accept report',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Update report status
  Future<Map<String, dynamic>> updateReportStatus({
    required int reportId,
    required String status,
    String? rescueNotes,
    String? rescueProof,
  }) async {
    try {
      final token = await _getToken();
      
      // For demo: simulate status update
      if (token == null) {
        await Future.delayed(const Duration(milliseconds: 500));
        return {
          'success': true,
          'message': 'Status updated successfully (Demo mode)',
        };
      }

      final response = await http.put(
        Uri.parse('${ApiEndpoints.baseUrl}/reports/$reportId/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'status': status,
          'rescueNotes': rescueNotes,
          'rescueProof': rescueProof,
        }),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Status updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to update status',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Get report details by ID
  Future<Map<String, dynamic>?> getReportById(int reportId) async {
    try {
      final token = await _getToken();
      if (token == null) return null;

      final response = await http.get(
        Uri.parse('${ApiEndpoints.baseUrl}/reports/$reportId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Find best matching orphanages for a report (client-side calculation)
  Future<List<Map<String, dynamic>>> findMatchingOrphanages({
    required String reportType,
    required double latitude,
    required double longitude,
    required List<Map<String, dynamic>> allOrphanages,
  }) async {
    return MatchingService.findBestMatches(
      reportType: reportType,
      reportLat: latitude,
      reportLong: longitude,
      allOrphanages: allOrphanages,
      maxRadius: 50.0,
      maxResults: 10,
    );
  }
}