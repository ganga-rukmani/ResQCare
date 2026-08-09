import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/api_endpoints.dart';
import '../models/orphanage.dart';

class OrphanageService {
  final String? token;

  OrphanageService({this.token});

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> getOrphanages({
    String? type,
    bool? verified,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      String url = '${ApiEndpoints.baseUrl}${ApiEndpoints.orphanages}?page=${page - 1}&size=$limit';
      if (type != null) url += '&type=$type';
      if (verified != null) url += '&verified=$verified';

      final response = await http.get(Uri.parse(url), headers: _headers);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final responseData = data['data'];
        List orphanagesList = [];
        
        if (responseData != null) {
          if (responseData is Map && responseData['content'] != null) {
            orphanagesList = responseData['content'];
          } else if (responseData is List) {
            orphanagesList = responseData;
          }
        }
        
        final orphanages = orphanagesList.map((json) => Orphanage.fromJson(json)).toList();

        return {
          'success': true,
          'orphanages': orphanages,
          'total': responseData is Map ? (responseData['totalElements'] ?? orphanages.length) : orphanages.length,
        };
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to fetch orphanages'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
