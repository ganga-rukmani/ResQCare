import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/donation_service.dart';
import '../../models/donation.dart';

class DonationsReceivedScreen extends StatefulWidget {
  const DonationsReceivedScreen({super.key});

  @override
  State<DonationsReceivedScreen> createState() => _DonationsReceivedScreenState();
}

class _DonationsReceivedScreenState extends State<DonationsReceivedScreen> {
  List<Donation> _donations = [];
  bool _isLoading = true;
  double _totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _loadDonations();
  }

  Future<void> _loadDonations() async {
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthService>(context, listen: false);
      final donationService = DonationService(token: auth.token);
      final orphanageId = auth.currentUser?.id ?? '';
      
      print('Loading donations for orphanage ID: $orphanageId');
      
      final result = await donationService.getDonationsByOrphanage(orphanageId);
      
      print('Donation result: $result');
      
      if (result['success']) {
        setState(() {
          _donations = result['donations'] ?? [];
          _totalAmount = result['totalAmount']?.toDouble() ?? 0.0;
          _isLoading = false;
        });
        print('Loaded ${_donations.length} donations, total: $_totalAmount');
      } else {
        setState(() => _isLoading = false);
        print('Failed to load donations: ${result['message']}');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error loading donations: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Donations Received'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Card(
                  margin: const EdgeInsets.all(16),
                  color: Colors.green.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Donations',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '₹${_totalAmount.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade700,
                                  ),
                            ),
                          ],
                        ),
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.green.shade700,
                          child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 30),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Donations (${_donations.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _donations.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'No donations received yet',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadDonations,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _donations.length,
                            itemBuilder: (context, index) {
                              final donation = _donations[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.green.shade100,
                                    child: Icon(Icons.person, color: Colors.green.shade700),
                                  ),
                                  title: Text(
                                    donation.donorName,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(
                                    '${donation.createdAt.day}/${donation.createdAt.month}/${donation.createdAt.year}',
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${donation.amount.toStringAsFixed(2)}',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green.shade700,
                                            ),
                                      ),
                                      Text(
                                        donation.paymentMethod.toUpperCase(),
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
