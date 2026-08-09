import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/api_endpoints.dart';
import '../models/donation.dart';

class DonationService {
  final String? token;

  DonationService({this.token});

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> createDonation({
    required String orphanageId,
    required double amount,
    required String paymentMethod,
    String? message,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.createDonation}'),
        headers: _headers,
        body: jsonEncode({
          'orphanageId': int.parse(orphanageId),
          'amount': amount,
          'paymentMethod': paymentMethod,
          if (message != null) 'message': message,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'message': 'Donation successful'};
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'message': data['message'] ?? 'Failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> getDonationsByOrphanage(String orphanageId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.getDonationsByOrphanage(int.parse(orphanageId))}'),
        headers: _headers,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final donationsData = data['data'] as List?;
        if (donationsData == null) {
          return {'success': true, 'donations': [], 'totalAmount': 0.0};
        }
        
        final donations = donationsData.map((json) => Donation.fromJson(json)).toList();
        
        final totalAmount = donations.fold<double>(0.0, (sum, donation) => sum + donation.amount);

        return {'success': true, 'donations': donations, 'totalAmount': totalAmount};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to fetch donations'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
