import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/meal_log_store.dart';
import 'screens/onboarding_flow.dart';
import 'services/premium_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await MealLogStore.initialize();
  await PremiumStore.initialize();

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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00DFA2)),
        fontFamily: 'Roboto',
      ),
      home: const OnboardingFlow(),
    );
  }
}
