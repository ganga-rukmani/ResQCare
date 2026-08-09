import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/donation_service.dart';
import '../../services/orphanage_service.dart';
import '../../models/orphanage.dart';
import '../../widgets/custom_button.dart';
import '../../core/constants.dart';

class DonationScreen extends StatefulWidget {
  final Orphanage? orphanage;

  const DonationScreen({super.key, this.orphanage});

  @override
  State<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customAmountController = TextEditingController();
  double? _selectedAmount;
  String _paymentMethod = 'upi';
  bool _isLoading = false;
  bool _useCustomAmount = false;
  Orphanage? _selectedOrphanage;
  List<Orphanage> _orphanages = [];
  bool _loadingOrphanages = false;

  @override
  void initState() {
    super.initState();
    _selectedOrphanage = widget.orphanage;
    if (_selectedOrphanage == null) {
      _loadOrphanages();
    }
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }

  Future<void> _loadOrphanages() async {
    setState(() => _loadingOrphanages = true);
    try {
      final auth = Provider.of<AuthService>(context, listen: false);
      final orphanageService = OrphanageService(token: auth.token);
      final result = await orphanageService.getOrphanages();
      if (result['success']) {
        setState(() {
          _orphanages = result['orphanages'] ?? [];
          _loadingOrphanages = false;
        });
      } else {
        setState(() => _loadingOrphanages = false);
      }
    } catch (e) {
      setState(() => _loadingOrphanages = false);
    }
  }

  Future<void> _donate() async {
    if (_useCustomAmount) {
      if (!_formKey.currentState!.validate()) return;
      _selectedAmount = double.tryParse(_customAmountController.text);
    }

    if (_selectedAmount == null || _selectedAmount! <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select or enter an amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedOrphanage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an orphanage'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final auth = Provider.of<AuthService>(context, listen: false);
      final donationService = DonationService(token: auth.token);

      final result = await donationService.createDonation(
        orphanageId: _selectedOrphanage!.id,
        amount: _selectedAmount!,
        paymentMethod: _paymentMethod,
        message: 'Donation via ResQCare',
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (result['success']) {
        _showSuccessDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 32),
            SizedBox(width: 12),
            Text('Success!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Thank you for your generous donation!'),
            const SizedBox(height: 12),
            Text(
              'Amount: ₹${_selectedAmount!.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('To: ${_selectedOrphanage!.name}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Close donation screen
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Make a Donation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Orphanage Selection
            if (widget.orphanage == null) ...[
              Text(
                'Select Orphanage',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              if (_loadingOrphanages)
                const Center(child: CircularProgressIndicator())
              else if (_orphanages.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No orphanages available'),
                  ),
                )
              else
                DropdownButtonFormField<Orphanage>(
                  value: _selectedOrphanage,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business),
                    hintText: 'Choose an orphanage',
                  ),
                  items: _orphanages.map((orphanage) {
                    return DropdownMenuItem(
                      value: orphanage,
                      child: Text(
                        orphanage.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedOrphanage = value);
                  },
                ),
              const SizedBox(height: 24),
            ] else ...[
              Card(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: const Icon(Icons.business, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Donating to:',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.grey[700],
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedOrphanage!.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Amount Selection
            Text(
              'Select Amount',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),

            // Preset Amounts
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: AppConstants.donationAmounts.map((amount) {
                final isSelected = !_useCustomAmount &&
                    _selectedAmount == amount.toDouble();
                return ChoiceChip(
                  label: Text('₹$amount'),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedAmount = amount.toDouble();
                        _useCustomAmount = false;
                        _customAmountController.clear();
                      });
                    }
                  },
                  selectedColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.2),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Custom Amount
            Row(
              children: [
                Checkbox(
                  value: _useCustomAmount,
                  onChanged: (value) {
                    setState(() {
                      _useCustomAmount = value ?? false;
                      if (_useCustomAmount) {
                        _selectedAmount = null;
                      }
                    });
                  },
                ),
                const Text('Custom Amount'),
              ],
            ),

            if (_useCustomAmount) ...[
              const SizedBox(height: 8),
              Form(
                key: _formKey,
                child: TextFormField(
                  controller: _customAmountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    prefixText: '₹ ',
                    hintText: 'Enter amount',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an amount';
                    }
                    final amount = double.tryParse(value);
                    if (amount == null || amount <= 0) {
                      return 'Please enter a valid amount';
                    }
                    if (amount < 10) {
                      return 'Minimum amount is ₹10';
                    }
                    return null;
                  },
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Payment Method
            Text(
              'Payment Method',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),

            RadioListTile<String>(
              title: const Row(
                children: [
                  Icon(Icons.account_balance_wallet),
                  SizedBox(width: 12),
                  Text('UPI'),
                ],
              ),
              value: 'upi',
              groupValue: _paymentMethod,
              onChanged: (value) {
                setState(() => _paymentMethod = value!);
              },
            ),
            RadioListTile<String>(
              title: const Row(
                children: [
                  Icon(Icons.credit_card),
                  SizedBox(width: 12),
                  Text('Credit/Debit Card'),
                ],
              ),
              value: 'card',
              groupValue: _paymentMethod,
              onChanged: (value) {
                setState(() => _paymentMethod = value!);
              },
            ),
            RadioListTile<String>(
              title: const Row(
                children: [
                  Icon(Icons.account_balance),
                  SizedBox(width: 12),
                  Text('Net Banking'),
                ],
              ),
              value: 'netbanking',
              groupValue: _paymentMethod,
              onChanged: (value) {
                setState(() => _paymentMethod = value!);
              },
            ),

            const SizedBox(height: 32),

            // Info Card
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your donation will directly help provide food, shelter, education, and care for those in need.',
                        style: TextStyle(color: Colors.blue.shade900),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Donate Button
            CustomButton(
              text: _selectedAmount != null || _useCustomAmount
                  ? 'Donate ₹${_useCustomAmount ? _customAmountController.text : _selectedAmount!.toStringAsFixed(0)}'
                  : 'Donate',
              onPressed: _donate,
              isLoading: _isLoading,
              icon: Icons.volunteer_activism,
            ),
          ],
        ),
      ),
    );
  }
}