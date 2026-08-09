import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../services/auth_service.dart';
import 'citizen_home_screen.dart';
import 'orphanage_home_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final userType = authService.currentUser?.userType;

    if (userType == AppConstants.userTypeOrphanage) {
      return const OrphanageHomeScreen();
    } else {
      return const CitizenHomeScreen();
    }
  }
}