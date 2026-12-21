import 'package:flutter/material.dart';
import 'core/constants/app_theme.dart';
import 'features/auth/screens/login_screen.dart';

void main() {
  runApp(const DevUpApp());
}

class DevUpApp extends StatelessWidget {
  const DevUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    
    return MaterialApp(
      title: 'DevUp',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}
