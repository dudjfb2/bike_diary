import 'package:flutter/material.dart';
import 'ui/core/app_theme.dart';
import 'ui/features/login/login_screen.dart';

void main() {
  runApp(const BikeDiaryApp());
}

/// Root widget for the Bike Diary application.
class BikeDiaryApp extends StatelessWidget {
  const BikeDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Щоденник велосипедиста',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const LoginScreen(),
    );
  }
}