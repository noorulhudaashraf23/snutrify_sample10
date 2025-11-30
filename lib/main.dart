import 'package:flutter/material.dart';
import 'screens/onboarding_flow.dart';

void main() {
  runApp(const SnutrifyApp());
}

class SnutrifyApp extends StatelessWidget {
  const SnutrifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snutrify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00DFA2),
        ),
        fontFamily: 'Roboto', 
      ),
      home: const OnboardingFlow(),
    );
  }
}
