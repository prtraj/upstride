import 'package:flutter/material.dart';

import 'package:squash_journey/data/repositories/auth_repository.dart';
import 'package:squash_journey/screens/coach/dashboard/coach_dashboard_screen.dart';
import 'package:squash_journey/screens/kid/dashboard/kid_dashboard_screen.dart';
import 'package:squash_journey/screens/shared/auth/login_screen.dart';

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  final authRepository = AuthRepository();

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final user = await authRepository.getCurrentAppUser();

    if (!mounted) return;

    if (user == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
      return;
    }

    if (user.role == 'coach') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const CoachDashboardScreen(),
        ),
      );
    } else if (user.role == 'kid') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const KidDashboardScreen(),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}