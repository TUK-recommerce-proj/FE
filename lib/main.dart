import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/login_screen.dart';

void main() {
  runApp(const UeApp());
}

class UeApp extends StatelessWidget {
  const UeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '유이 (UE: University Ecosystem)',
      debugShowCheckedModeBanner: false,
      theme: buildUeTheme(),
      home: const LoginScreen(),
    );
  }
}
