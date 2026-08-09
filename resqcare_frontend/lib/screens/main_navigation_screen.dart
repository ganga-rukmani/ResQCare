// File: lib/screens/main_navigation_screen.dart
// Main Navigation Screen - Routes to appropriate dashboard based on user type

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home/citizen_home_screen.dart';
import 'home/orphanage_home_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  bool _isLoading = true;
  String _userType = 'CITIZEN';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _determineUserType();
  }

  Future<void> _determineUserType() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Check if user data exists
      final userData = prefs.getString('user_data');
      
      if (userData != null) {
        final user = json.decode(userData);
        setState(() {
          _userType = user['userType'] ?? 'CITIZEN';
          _isLoading = false;
        });
      } else {
        // No user data found, redirect to login
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading user data: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading...'),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/login');
                },
                child: const Text('Back to Login'),
              ),
            ],
          ),
        ),
      );
    }

    // Route to appropriate dashboard based on user type
    if (_userType == 'CITIZEN') {
      return const CitizenHomeScreen();
    } else if (_userType == 'ORPHANAGE') {
      return const OrphanageHomeScreen();
    } else {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.warning, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              Text(
                'Unknown user type: $_userType',
                style: const TextStyle(color: Colors.orange),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/login');
                },
                child: const Text('Back to Login'),
              ),
            ],
          ),
        ),
      );
    }
  }
}