// File: lib/services/matching_service.dart
// Smart Matching Algorithm - Find Best Care Home

import 'dart:math';

class MatchingService {
  /// Calculate distance between two coordinates using Haversine formula
  /// Returns distance in kilometers
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadiusKm = 6371.0;
    
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadiusKm * c;
  }

  static double _toRadians(double degree) {
    return degree * pi / 180;
  }

  /// Find best matching orphanages for a report
  /// Returns sorted list by score (best match first)
  static List<Map<String, dynamic>> findBestMatches({
    required String reportType, // CHILD or ELDERLY
    required double reportLat,
    required double reportLong,
    required List<Map<String, dynamic>> allOrphanages,
    double maxRadius = 50.0, // km
    int maxResults = 10,
  }) {
    List<Map<String, dynamic>> matches = [];

    for (var orphanage in allOrphanages) {
      // Skip if required fields missing
      if (orphanage['latitude'] == null || orphanage['longitude'] == null) {
        continue;
      }

      // Filter 1: Check if orphanage accepts this type
      final homeType = (orphanage['type'] ?? '').toString().toLowerCase();
      bool acceptsType = false;

      if (reportType == 'CHILD') {
        acceptsType = homeType.contains('orphanage') || 
                     homeType.contains('children') || 
                     homeType.contains('both');
      } else if (reportType == 'ELDERLY') {
        acceptsType = homeType.contains('old') || 
                     homeType.contains('elderly') || 
                     homeType.contains('both');
      }

      if (!acceptsType) continue;

      // Filter 2: Calculate distance
      final distance = calculateDistance(
        reportLat,
        reportLong,
        orphanage['latitude'],
        orphanage['longitude'],
      );

      if (distance > maxRadius) continue;

      // Filter 3: Check availability
      final capacity = orphanage['capacity'] ?? 0;
      final occupancy = orphanage['currentOccupancy'] ?? 0;
      final available = capacity - occupancy;

      if (available <= 0) continue; // Skip if full

      // Filter 4: Check verification status
      final isVerified = orphanage['isVerified'] ?? false;
      if (!isVerified) continue; // Only show verified homes

      // Calculate availability percentage
      final availabilityPercent = capacity > 0 ? (available / capacity) : 0.0;

      // Get rating (default 3.0 if not set)
      final rating = (orphanage['rating'] ?? 3.0).toDouble();

      // Calculate matching score
      // Higher score = better match
      final score = _calculateMatchScore(
        distance: distance,
        rating: rating,
        availabilityPercent: availabilityPercent,
        isVerified: isVerified,
      );

      matches.add({
        ...orphanage,
        'distance': distance,
        'available': available,
        'score': score,
      });
    }

    // Sort by score (highest first)
    matches.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));

    // Return top matches
    return matches.take(maxResults).toList();
  }

  /// Calculate matching score for an orphanage
  /// Higher score = better match
  static double _calculateMatchScore({
    required double distance,
    required double rating,
    required double availabilityPercent,
    required bool isVerified,
  }) {
    // Distance weight: Closer is better (max 100 points)
    // 0km = 100, 5km = 80, 10km = 60, 20km = 40, 50km+ = 0
    double distanceScore = 0;
    if (distance <= 5) {
      distanceScore = 100 - (distance * 4); // 100 at 0km, 80 at 5km
    } else if (distance <= 10) {
      distanceScore = 80 - ((distance - 5) * 4); // 80 at 5km, 60 at 10km
    } else if (distance <= 20) {
      distanceScore = 60 - ((distance - 10) * 2); // 60 at 10km, 40 at 20km
    } else if (distance <= 50) {
      distanceScore = 40 - ((distance - 20) * 1.33); // 40 at 20km, 0 at 50km
    }
    distanceScore = max(0, distanceScore);

    // Rating weight: 0-5 stars (max 50 points)
    double ratingScore = (rating / 5.0) * 50;

    // Availability weight: More space is better (max 30 points)
    double availabilityScore = availabilityPercent * 30;

    // Verification bonus (20 points)
    double verificationScore = isVerified ? 20 : 0;

    // Total score (max 200 points)
    return distanceScore + ratingScore + availabilityScore + verificationScore;
  }

  /// Group orphanages by distance brackets
  static Map<String, List<Map<String, dynamic>>> groupByDistance(
    List<Map<String, dynamic>> orphanages,
  ) {
    Map<String, List<Map<String, dynamic>>> groups = {
      'nearby': [], // 0-5km
      'close': [], // 5-10km
      'moderate': [], // 10-20km
      'far': [], // 20km+
    };

    for (var orphanage in orphanages) {
      final distance = orphanage['distance'] ?? 999.0;

      if (distance <= 5) {
        groups['nearby']!.add(orphanage);
      } else if (distance <= 10) {
        groups['close']!.add(orphanage);
      } else if (distance <= 20) {
        groups['moderate']!.add(orphanage);
      } else {
        groups['far']!.add(orphanage);
      }
    }

    return groups;
  }

  /// Get status color and text based on occupancy
  static Map<String, dynamic> getOccupancyStatus(int capacity, int occupancy) {
    if (capacity <= 0) {
      return {
        'status': 'Unknown',
        'color': 'grey',
        'percentage': 0,
      };
    }

    final percentage = (occupancy / capacity * 100).round();

    if (percentage < 80) {
      return {
        'status': 'Available',
        'color': 'green',
        'percentage': percentage,
        'icon': 'check_circle',
      };
    } else if (percentage < 95) {
      return {
        'status': 'Limited',
        'color': 'orange',
        'percentage': percentage,
        'icon': 'warning',
      };
    } else if (percentage < 100) {
      return {
        'status': 'Critical',
        'color': 'red',
        'percentage': percentage,
        'icon': 'error',
      };
    } else {
      return {
        'status': 'Full',
        'color': 'red',
        'percentage': percentage,
        'icon': 'block',
      };
    }
  }

  /// Suggest notification strategy based on urgency
  static Map<String, dynamic> getNotificationStrategy({
    required int matchCount,
    required String reportAge, // in minutes
    required String reportType,
  }) {
    final age = int.tryParse(reportAge) ?? 0;

    if (age < 30) {
      // CRITICAL - Less than 30 minutes
      return {
        'priority': 'CRITICAL',
        'notifyCount': min(matchCount, 5),
        'color': 'red',
        'message': 'Immediate response required',
      };
    } else if (age < 120) {
      // HIGH - 30 min to 2 hours
      return {
        'priority': 'HIGH',
        'notifyCount': min(matchCount, 3),
        'color': 'orange',
        'message': 'Quick response needed',
      };
    } else if (age < 360) {
      // MEDIUM - 2 to 6 hours
      return {
        'priority': 'MEDIUM',
        'notifyCount': min(matchCount, 2),
        'color': 'yellow',
        'message': 'Moderate urgency',
      };
    } else {
      // LOW - 6+ hours
      return {
        'priority': 'LOW',
        'notifyCount': 1,
        'color': 'blue',
        'message': 'Requires attention',
      };
    }
  }

  /// Format distance for display
  static String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).round()} m';
    } else if (distanceKm < 10) {
      return '${distanceKm.toStringAsFixed(1)} km';
    } else {
      return '${distanceKm.round()} km';
    }
  }

  /// Get time-based urgency level
  static String getUrgencyLevel(DateTime reportTime) {
    final now = DateTime.now();
    final difference = now.difference(reportTime);

    if (difference.inMinutes < 30) {
      return 'CRITICAL';
    } else if (difference.inHours < 2) {
      return 'HIGH';
    } else if (difference.inHours < 6) {
      return 'MEDIUM';
    } else {
      return 'LOW';
    }
  }

  /// Calculate ETA based on distance (rough estimate)
  static String calculateETA(double distanceKm) {
    // Assume average speed of 30 km/h in city
    final hours = distanceKm / 30;
    final minutes = (hours * 60).round();

    if (minutes < 60) {
      return '$minutes min';
    } else {
      final h = minutes ~/ 60;
      final m = minutes % 60;
      return m > 0 ? '${h}h ${m}m' : '${h}h';
    }
  }
}