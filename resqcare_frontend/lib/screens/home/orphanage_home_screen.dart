// File: lib/screens/home/orphanage_home_screen.dart
// Orphanage Dashboard - After Login

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/report_service.dart';


class OrphanageHomeScreen extends StatefulWidget {
  const OrphanageHomeScreen({Key? key}) : super(key: key);

  @override
  State<OrphanageHomeScreen> createState() => _OrphanageHomeScreenState();
}

class _OrphanageHomeScreenState extends State<OrphanageHomeScreen> {
  int _selectedIndex = 0;
  bool _isLoading = true;
  Map<String, dynamic>? _orphanageProfile;
  List<dynamic> _pendingRequests = [];
  List<dynamic> _activeRescues = [];
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final reportService = Provider.of<ReportService>(context, listen: false);
      
      final user = authService.currentUser;
      final lat = user?.latitude ?? 11.0168;
      final long = user?.longitude ?? 76.9558;
      
      final reports = await reportService.getNearbyReports(
        latitude: lat,
        longitude: long,
        radius: 50.0,
      );
      
      // Add demo reports if empty
      if (reports.isEmpty) {
        reports.addAll([
          {
            'id': 1,
            'reportType': 'CHILD',
            'location': 'RS Puram, Coimbatore',
            'description': 'Found child near bus stand',
            'status': 'PENDING',
            'createdAt': DateTime.now().subtract(const Duration(minutes: 15)).toIso8601String(),
            'latitude': 11.0168,
            'longitude': 76.9558,
          },
          {
            'id': 2,
            'reportType': 'ELDERLY',
            'location': 'Gandhipuram, Coimbatore',
            'description': 'Elderly person needs assistance',
            'status': 'PENDING',
            'createdAt': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
            'latitude': 11.0168,
            'longitude': 76.9674,
          },
        ]);
      }
      
      setState(() {
        _orphanageProfile = user?.toJson();
        _pendingRequests = reports.where((r) => r['status'] == 'PENDING').toList();
        _activeRescues = reports.where((r) => r['status'] == 'ACCEPTED' || r['status'] == 'IN_PROGRESS').toList();
        _stats = {
          'totalRequests': reports.length,
          'accepted': _activeRescues.length,
          'completed': reports.where((r) => r['status'] == 'COMPLETED').length,
        };
        _isLoading = false;
      });
    } catch (e) {
      // Load demo data on error
      setState(() {
        _orphanageProfile = Provider.of<AuthService>(context, listen: false).currentUser?.toJson();
        _pendingRequests = [
          {
            'id': 1,
            'reportType': 'CHILD',
            'location': 'RS Puram, Coimbatore',
            'description': 'Found child near bus stand',
            'status': 'PENDING',
            'createdAt': DateTime.now().subtract(const Duration(minutes: 15)).toIso8601String(),
          },
          {
            'id': 2,
            'reportType': 'ELDERLY',
            'location': 'Gandhipuram, Coimbatore',
            'description': 'Elderly person needs assistance',
            'status': 'PENDING',
            'createdAt': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
          },
        ];
        _activeRescues = [];
        _stats = {'totalRequests': 2, 'accepted': 0, 'completed': 0};
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ResQCare Dashboard',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_orphanageProfile != null)
              Text(
                _orphanageProfile!['organizationName'] ?? '',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Colors.black87),
                onPressed: () {},
              ),
              if (_pendingRequests.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${_pendingRequests.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF00897B),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Requests'),
          BottomNavigationBarItem(icon: Icon(Icons.volunteer_activism), label: 'Donations'),
          BottomNavigationBarItem(icon: Icon(Icons.business), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardTab();
      case 1:
        return _buildRequestsTab();
      case 2:
        return _buildDonationsTab();
      case 3:
        return _buildProfileTab();
      default:
        return _buildDashboardTab();
    }
  }

  Widget _buildDashboardTab() {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Capacity Overview
            _buildCapacityCard(),
            const SizedBox(height: 16),

            // Pending Requests
            _buildSectionHeader('🚨 Pending Requests', '${_pendingRequests.length}'),
            const SizedBox(height: 12),
            _pendingRequests.isEmpty
                ? _buildEmptyState('No pending requests', Icons.check_circle)
                : Column(
                    children: _pendingRequests
                        .take(3)
                        .map((req) => _buildRequestCard(req))
                        .toList(),
                  ),
            const SizedBox(height: 16),

            // Active Rescues
            if (_activeRescues.isNotEmpty) ...[
              _buildSectionHeader('🎯 Active Rescues', '${_activeRescues.length}'),
              const SizedBox(height: 12),
              Column(
                children: _activeRescues
                    .map((req) => _buildActiveRescueCard(req))
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],

            // Today's Stats
            _buildStatsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildCapacityCard() {
    final capacity = 50; // TODO: Get from profile
    final occupied = 45; // TODO: Get from profile
    final available = capacity - occupied;
    final occupancyPercent = (occupied / capacity * 100).round();
    
    Color statusColor;
    String statusText;
    if (occupancyPercent < 80) {
      statusColor = Colors.green;
      statusText = 'Available';
    } else if (occupancyPercent < 95) {
      statusColor = Colors.orange;
      statusText = 'Limited';
    } else {
      statusColor = Colors.red;
      statusText = 'Critical';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00897B), Color(0xFF00695C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '📊 Capacity Overview',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildCapacityStat('Total', '$capacity', Icons.group),
              ),
              Expanded(
                child: _buildCapacityStat('Occupied', '$occupied', Icons.people),
              ),
              Expanded(
                child: _buildCapacityStat('Available', '$available', Icons.person_add),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: occupied / capacity,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Occupancy: $occupancyPercent%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white),
                foregroundColor: Colors.white,
              ),
              child: const Text('Update Capacity'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapacityStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildRequestCard(dynamic request) {
    final type = request['reportType'] ?? 'CHILD';
    final location = request['location'] ?? 'Unknown';
    final distance = '2.3'; // TODO: Calculate
    final timeAgo = _getTimeAgo(request['createdAt'] ?? '');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.warning, size: 14, color: Colors.red),
                    SizedBox(width: 4),
                    Text(
                      'URGENT',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                timeAgo,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                type == 'CHILD' ? Icons.child_care : Icons.elderly,
                color: const Color(0xFF00897B),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                type == 'CHILD' ? 'Child Emergency' : 'Elderly Emergency',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  location,
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.route, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                '$distance km away',
                style: TextStyle(color: Colors.grey[700], fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _acceptRequest(request['id']),
                  icon: const Icon(Icons.check_circle, size: 18),
                  label: const Text('ACCEPT'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _rejectRequest(request['id']),
                  icon: const Icon(Icons.cancel, size: 18),
                  label: const Text('REJECT'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveRescueCard(dynamic request) {
    final type = request['reportType'] ?? 'CHILD';
    final location = request['location'] ?? 'Unknown';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sync, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  type == 'CHILD' ? 'Child Rescue in Progress' : 'Elderly Rescue in Progress',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(location, style: TextStyle(color: Colors.grey[700])),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => _showCompleteDialog(request['id']),
            icon: const Icon(Icons.check_circle),
            label: const Text('Mark as Completed'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📈 Today\'s Statistics',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Received', '5', Icons.inbox),
              _buildStatItem('Accepted', '2', Icons.check_circle),
              _buildStatItem('Completed', '1', Icons.done_all),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF00897B), size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF00897B).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            count,
            style: const TextStyle(
              color: Color(0xFF00897B),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsTab() {
    return const Center(child: Text('Requests Tab'));
  }

  Widget _buildDonationsTab() {
    return const Center(child: Text('Donations Tab'));
  }

  Widget _buildProfileTab() {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 50,
            backgroundColor: const Color(0xFF00897B),
            child: Text(
              user?.organizationName?.substring(0, 1).toUpperCase() ?? 'O',
              style: const TextStyle(
                fontSize: 36,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user?.organizationName ?? 'Organization',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            user?.email ?? '',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF00897B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'ORPHANAGE',
              style: TextStyle(
                color: Color(0xFF00897B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text('Phone'),
            subtitle: Text(user?.phone ?? 'Not provided'),
          ),
          ListTile(
            leading: const Icon(Icons.badge),
            title: const Text('Registration Number'),
            subtitle: Text(user?.registrationNumber ?? 'Not provided'),
          ),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text('Address'),
            subtitle: Text(user?.address ?? 'Not provided'),
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await authService.logout();
              if (mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _acceptRequest(int requestId) async {
    try {
      final reportService = Provider.of<ReportService>(context, listen: false);
      final result = await reportService.acceptReport(reportId: requestId);
      
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request accepted!'),
            backgroundColor: Colors.green,
          ),
        );
        _loadDashboardData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Failed to accept')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _rejectRequest(int requestId) async {
    final reportService = Provider.of<ReportService>(context, listen: false);
    await reportService.updateReportStatus(
      reportId: requestId,
      status: 'REJECTED',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request rejected')),
    );
    _loadDashboardData();
  }

  void _showCompleteDialog(int requestId) {
    final notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete Rescue'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Rescue Notes',
                hintText: 'Enter details about the rescue...',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            const Text(
              'Upload proof document (Demo)',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final reportService = Provider.of<ReportService>(context, listen: false);
              final result = await reportService.updateReportStatus(
                reportId: requestId,
                status: 'COMPLETED',
                rescueNotes: notesController.text,
                rescueProof: 'demo_proof.pdf',
              );
              
              if (result['success']) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Rescue completed successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadDashboardData();
              }
            },
            child: const Text('Complete'),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(String dateString) {
    if (dateString.isEmpty) return 'Just now';
    try {
      final date = DateTime.parse(dateString);
      final difference = DateTime.now().difference(date);
      
      if (difference.inDays > 0) return '${difference.inDays}d ago';
      if (difference.inHours > 0) return '${difference.inHours}h ago';
      if (difference.inMinutes > 0) return '${difference.inMinutes}m ago';
      return 'Just now';
    } catch (e) {
      return 'Recently';
    }
  }
}