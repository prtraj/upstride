import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/role_selector_screen.dart';
import 'widgets/app_ui.dart';
import 'screens/login_screen.dart';
import 'screens/auth_gate_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SquashJourneyApp());
}

class SquashJourneyApp extends StatelessWidget {
  const SquashJourneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UpStride',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          background: AppColors.cream,
        ),
        scaffoldBackgroundColor: AppColors.cream,
      ),
      //home: const AuthGateScreen(),
      home: const RoleSelectorScreen(),
    );
  }
}
