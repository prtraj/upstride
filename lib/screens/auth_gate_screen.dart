import 'package:flutter/material.dart';

import '../data/repositories/auth_repository.dart';
import 'coach_dashboard_screen.dart';
import 'kid_dashboard_screen.dart';
import 'login_screen.dart';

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