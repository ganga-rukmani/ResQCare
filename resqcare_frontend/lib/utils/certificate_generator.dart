import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math';

class CertificateGenerator {
  static String generateSignature(String reportId, String orphanageName) {
    final random = Random(reportId.hashCode + orphanageName.hashCode);
    final signature = List.generate(8, (i) => random.nextInt(16).toRadixString(16)).join().toUpperCase();
    return 'SIG-$signature';
  }

  static Widget buildCertificate({
    required String reportId,
    required String orphanageName,
    required String reportType,
    required DateTime completedAt,
  }) {
    final signature = generateSignature(reportId, orphanageName);
    final formattedDate = DateFormat('dd MMM yyyy, hh:mm a').format(completedAt);

    return SingleChildScrollView(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.blue.shade700, width: 3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.verified, size: 64, color: Colors.green.shade600),
            const SizedBox(height: 16),
            Text(
              'COMPLETION CERTIFICATE',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              height: 2,
              width: 100,
              color: Colors.blue.shade700,
            ),
            const SizedBox(height: 24),
            _buildRow('Report ID', reportId),
            _buildRow('Report Type', reportType.toUpperCase()),
            _buildRow('Completed By', orphanageName),
            _buildRow('Date & Time', formattedDate),
            _buildRow('Digital Signature', signature),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade700, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Verified & Completed',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
