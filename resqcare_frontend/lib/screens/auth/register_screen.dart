import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../services/auth_service.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_input_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Orphanage-specific controllers
  final _organizationNameController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pinCodeController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _capacityController = TextEditingController();
  final _currentOccupancyController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _websiteController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedUserType = 'Citizen';
  String _selectedOrganizationType = 'NGO';
  String _selectedHomeType = 'Children';
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  double? _latitude;
  double? _longitude;
  int _currentStep = 0;

  // Multi-select facilities
  final Set<String> _selectedFacilities = {};
  
  // Available facilities
  final List<String> _basicFacilities = [
    'Food & Nutrition',
    'Clothing',
    'Shelter',
    '24x7 Security',
  ];
  
  final List<String> _healthcareFacilities = [
    'Medical Room',
    'In-house Doctor',
    'First Aid',
    'Ambulance',
    'Pharmacy',
  ];
  
  final List<String> _educationFacilities = [
    'School/Education',
    'Computer Lab',
    'Library',
    'Vocational Training',
  ];
  
  final List<String> _recreationFacilities = [
    'Playground',
    'Sports Facilities',
    'TV/Entertainment',
    'Music/Art Classes',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _organizationNameController.dispose();
    _registrationNumberController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinCodeController.dispose();
    _landmarkController.dispose();
    _capacityController.dispose();
    _currentOccupancyController.dispose();
    _emergencyPhoneController.dispose();
    _websiteController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      setState(() => _isLoading = true);
      
      // Try to get real location
      try {
        final status = await Permission.location.request();
        
        if (status.isGranted) {
          Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
          ).timeout(const Duration(seconds: 5));
          
          setState(() {
            _latitude = position.latitude;
            _longitude = position.longitude;
            _isLoading = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location captured successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          return;
        }
      } catch (e) {
        // Continue to demo location
      }
      
      // Use demo location if permission denied or error
      setState(() {
        _latitude = 11.0168;
        _longitude = 76.9558;
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo location set (Coimbatore)'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Password match validation
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Orphanage-specific validations
    if (_selectedUserType == 'Orphanage') {
      if (_organizationNameController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Organization name is required'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      if (_registrationNumberController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration number is required'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      if (_latitude == null || _longitude == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please capture your location'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      
      // Prepare full address for orphanage
      String? fullAddress;
      if (_selectedUserType == 'Orphanage') {
        fullAddress = '${_addressController.text}, ${_cityController.text}, ${_stateController.text} - ${_pinCodeController.text}';
      }

      final result = await authService.register(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
        userType: _selectedUserType.toUpperCase(),
        organizationName: _selectedUserType == 'Orphanage' 
            ? _organizationNameController.text 
            : null,
        registrationNumber: _selectedUserType == 'Orphanage'
            ? _registrationNumberController.text
            : null,
        address: _selectedUserType == 'Orphanage' ? fullAddress : null,
        latitude: _latitude,
        longitude: _longitude,
        type: _selectedUserType == 'Orphanage' ? _selectedHomeType : null,
        capacity: _selectedUserType == 'Orphanage' && _capacityController.text.isNotEmpty
            ? int.tryParse(_capacityController.text)
            : null,
        currentOccupancy: _selectedUserType == 'Orphanage' && _currentOccupancyController.text.isNotEmpty
            ? int.tryParse(_currentOccupancyController.text)
            : null,
        emergencyPhone: _selectedUserType == 'Orphanage' && _emergencyPhoneController.text.isNotEmpty
            ? _emergencyPhoneController.text
            : null,
        website: _selectedUserType == 'Orphanage' && _websiteController.text.isNotEmpty
            ? _websiteController.text
            : null,
        description: _selectedUserType == 'Orphanage' && _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        facilities: _selectedUserType == 'Orphanage' && _selectedFacilities.isNotEmpty
            ? _selectedFacilities.toList()
            : null,
      );

      setState(() => _isLoading = false);

      if (result['success']) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration successful!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Navigate to home or appropriate screen
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Registration failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Create Account',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    const Text(
                      'Join ResQCare',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedUserType == 'Citizen'
                          ? 'Help save lives by reporting emergencies'
                          : 'Register your care home to help those in need',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // User Type Selection
                    _buildUserTypeSelector(),
                    const SizedBox(height: 24),

                    // Common Fields
                    _buildCommonFields(),

                    // Orphanage-specific fields
                    if (_selectedUserType == 'Orphanage') ...[
                      const SizedBox(height: 24),
                      _buildOrphanageFields(),
                    ],

                    const SizedBox(height: 32),

                    // Register Button
                    CustomButton(
                      text: 'Register',
                      onPressed: _handleRegister,
                      isLoading: _isLoading,
                    ),

                    const SizedBox(height: 16),

                    // Login Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              color: Color(0xFF00897B),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildUserTypeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedUserType = 'Citizen'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedUserType == 'Citizen'
                      ? const Color(0xFF00897B)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person,
                      color: _selectedUserType == 'Citizen'
                          ? Colors.white
                          : Colors.grey[600],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Citizen',
                      style: TextStyle(
                        color: _selectedUserType == 'Citizen'
                            ? Colors.white
                            : Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedUserType = 'Orphanage'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedUserType == 'Orphanage'
                      ? const Color(0xFF00897B)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.home_work,
                      color: _selectedUserType == 'Orphanage'
                          ? Colors.white
                          : Colors.grey[600],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Care Home',
                      style: TextStyle(
                        color: _selectedUserType == 'Orphanage'
                            ? Colors.white
                            : Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommonFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomInputField(
          controller: _nameController,
          label: 'Full Name',
          hint: 'Enter your full name',
          prefixIcon: Icons.person_outline,
          validator: Validators.validateName,
        ),
        const SizedBox(height: 16),
        
        CustomInputField(
          controller: _emailController,
          label: 'Email',
          hint: 'Enter your email',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: Validators.validateEmail,
        ),
        const SizedBox(height: 16),
        
        CustomInputField(
          controller: _phoneController,
          label: 'Phone Number',
          hint: 'Enter 10-digit phone number',
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          validator: Validators.validatePhone,
        ),
        const SizedBox(height: 16),
        
        CustomInputField(
          controller: _passwordController,
          label: 'Password',
          hint: 'Enter password (min 6 characters)',
          prefixIcon: Icons.lock_outline,
          obscureText: _obscurePassword,
          validator: Validators.validatePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey,
            ),
            onPressed: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
          ),
        ),
        const SizedBox(height: 16),
        
        CustomInputField(
          controller: _confirmPasswordController,
          label: 'Confirm Password',
          hint: 'Re-enter your password',
          prefixIcon: Icons.lock_outline,
          obscureText: _obscureConfirmPassword,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please confirm your password';
            }
            if (value != _passwordController.text) {
              return 'Passwords do not match';
            }
            return null;
          },
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey,
            ),
            onPressed: () {
              setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOrphanageFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        _buildSectionHeader('🏥 Organization Details'),
        const SizedBox(height: 16),

        CustomInputField(
          controller: _organizationNameController,
          label: 'Organization Name *',
          hint: 'e.g., Happy Home Orphanage',
          prefixIcon: Icons.business,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Organization name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        CustomInputField(
          controller: _registrationNumberController,
          label: 'Registration Number *',
          hint: 'e.g., ORG2024-12345',
          prefixIcon: Icons.badge,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Registration number is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),

        // Home Type
        _buildSectionHeader('🏠 Home Type'),
        const SizedBox(height: 12),
        
        _buildHomeTypeSelector(),
        const SizedBox(height: 24),

        // Capacity
        _buildSectionHeader('📊 Capacity Information'),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: CustomInputField(
                controller: _capacityController,
                label: 'Total Capacity',
                hint: '50',
                prefixIcon: Icons.group,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Required';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Invalid';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomInputField(
                controller: _currentOccupancyController,
                label: 'Current Occupancy',
                hint: '30',
                prefixIcon: Icons.people,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Required';
                  }
                  final occupancy = int.tryParse(value);
                  final capacity = int.tryParse(_capacityController.text);
                  if (occupancy == null || occupancy < 0) {
                    return 'Invalid';
                  }
                  if (capacity != null && occupancy > capacity) {
                    return 'Cannot exceed capacity';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Location
        _buildSectionHeader('📍 Location'),
        const SizedBox(height: 16),

        CustomInputField(
          controller: _addressController,
          label: 'Street Address *',
          hint: '123, Gandhi Road',
          prefixIcon: Icons.home,
          maxLines: 2,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Address is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: CustomInputField(
                controller: _cityController,
                label: 'City *',
                hint: 'Coimbatore',
                prefixIcon: Icons.location_city,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Required';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomInputField(
                controller: _stateController,
                label: 'State *',
                hint: 'Tamil Nadu',
                prefixIcon: Icons.map,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Required';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: CustomInputField(
                controller: _pinCodeController,
                label: 'PIN Code *',
                hint: '641002',
                prefixIcon: Icons.pin_drop,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Required';
                  }
                  if (value.length != 6) {
                    return 'Invalid PIN';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomInputField(
                controller: _landmarkController,
                label: 'Landmark',
                hint: 'Near Railway Station',
                prefixIcon: Icons.place,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // GPS Location Button
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _getCurrentLocation,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.my_location,
                      color: _latitude != null && _longitude != null
                          ? Colors.green
                          : const Color(0xFF00897B),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _latitude != null && _longitude != null
                                ? 'Location Captured ✓'
                                : 'Capture GPS Location *',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _latitude != null && _longitude != null
                                  ? Colors.green
                                  : Colors.black87,
                            ),
                          ),
                          if (_latitude != null && _longitude != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Lat: ${_latitude!.toStringAsFixed(6)}, Long: ${_longitude!.toStringAsFixed(6)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ] else ...[
                            const SizedBox(height: 4),
                            Text(
                              'Tap to use current location',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Contact Information
        _buildSectionHeader('📞 Contact Information'),
        const SizedBox(height: 16),

        CustomInputField(
          controller: _emergencyPhoneController,
          label: 'Emergency Contact (24x7)',
          hint: '+91 9876543210',
          prefixIcon: Icons.phone_in_talk,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),

        CustomInputField(
          controller: _websiteController,
          label: 'Website (Optional)',
          hint: 'www.yourorganization.org',
          prefixIcon: Icons.language,
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: 24),

        // Facilities
        _buildSectionHeader('🏥 Facilities'),
        const SizedBox(height: 16),
        _buildFacilitiesSection(),
        const SizedBox(height: 24),

        // Description
        _buildSectionHeader('ℹ️ About Your Organization'),
        const SizedBox(height: 16),

        CustomInputField(
          controller: _descriptionController,
          label: 'Description',
          hint: 'Tell us about your mission, vision, and impact...',
          prefixIcon: Icons.description,
          maxLines: 4,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Description is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildHomeTypeSelector() {
    final homeTypes = [
      {'value': 'Children', 'icon': Icons.child_care, 'label': 'Children\'s Home'},
      {'value': 'Elderly', 'icon': Icons.elderly, 'label': 'Old Age Home'},
      {'value': 'Both', 'icon': Icons.groups, 'label': 'Both'},
    ];

    return Column(
      children: homeTypes.map((type) {
        final isSelected = _selectedHomeType == type['value'];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => setState(() => _selectedHomeType = type['value'] as String),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? const Color(0xFF00897B) : Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: isSelected ? const Color(0xFF00897B).withOpacity(0.05) : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      type['icon'] as IconData,
                      color: isSelected ? const Color(0xFF00897B) : Colors.grey[600],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        type['label'] as String,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected ? const Color(0xFF00897B) : Colors.black87,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFF00897B),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFacilitiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFacilityCategory('Basic Facilities', _basicFacilities),
        const SizedBox(height: 12),
        _buildFacilityCategory('Healthcare', _healthcareFacilities),
        const SizedBox(height: 12),
        if (_selectedHomeType == 'Children' || _selectedHomeType == 'Both')
          _buildFacilityCategory('Education', _educationFacilities),
        if (_selectedHomeType == 'Children' || _selectedHomeType == 'Both')
          const SizedBox(height: 12),
        _buildFacilityCategory('Recreation', _recreationFacilities),
      ],
    );
  }

  Widget _buildFacilityCategory(String category, List<String> facilities) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          category,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: facilities.map((facility) {
            final isSelected = _selectedFacilities.contains(facility);
            return FilterChip(
              label: Text(facility),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedFacilities.add(facility);
                  } else {
                    _selectedFacilities.remove(facility);
                  }
                });
              },
              selectedColor: const Color(0xFF00897B).withOpacity(0.2),
              checkmarkColor: const Color(0xFF00897B),
              labelStyle: TextStyle(
                color: isSelected ? const Color(0xFF00897B) : Colors.black87,
                fontSize: 12,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}