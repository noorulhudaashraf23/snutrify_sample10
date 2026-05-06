import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:snutrify/auth/premium_screen.dart';
import 'package:snutrify/models/profile_data.dart';
import 'package:snutrify/screens/edit_profile_screen.dart';
import 'package:snutrify/screens/meal_log_store.dart';
import 'package:snutrify/screens/settings_bottom_sheet.dart';
import 'package:snutrify/screens/snutrify_side_panel.dart';
import 'package:snutrify/services/premium_store.dart';

import 'manual_nutrition_calculator_screen.dart';
import 'meal_log_screen.dart';
import 'meal_plans_screen.dart';
import 'weekly_analytics_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onScanTap;

  const HomeScreen({super.key, this.onScanTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const brandTeal = Color(0xFF00DFA2);
  static const brandBlue = Color(0xFF00E5FF);

  String _userName = 'User';
  String _email = '';
  String? _photoUrl;
  bool _loadingProfile = false;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  @override
  void initState() {
    super.initState();
    _listenUserHeader();
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    super.dispose();
  }

  void _listenUserHeader() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _profileSub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((doc) {
          final data = doc.data() ?? {};

          final name =
              (data['displayName'] ?? data['name'] ?? user.displayName ?? '')
                  .toString()
                  .trim();

          final email = (data['email'] ?? user.email ?? '').toString().trim();
          final photo = (data['photoUrl'] ?? user.photoURL ?? '')
              .toString()
              .trim();

          if (!mounted) return;

          setState(() {
            _userName = name.isNotEmpty
                ? name
                : email.contains('@')
                ? email.split('@').first
                : 'User';

            _email = email;
            _photoUrl = photo.isEmpty ? null : photo;
          });
        });
  }

  void _openPremium() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PremiumBottomSheet(),
    );
  }

  void _openMealLog() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MealLogScreen()),
    );
  }

  void _openSideDashboard() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return SafeArea(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.82,
              heightFactor: 1,
              child: SnutrifySidePanel(
                userName: _userName,
                photoUrl: _photoUrl,
                onViewSettings: _openSettingsSheet,
              ),
            ),
          ),
        );
      },
    );
  }

  void _openSettingsSheet() {
    Navigator.pop(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const SettingsSheet(),
    );
  }

  Future<void> _openEditProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _loadingProfile = true);

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = doc.data() ?? {};
      final profileMap = (data['profile'] is Map)
          ? Map<String, dynamic>.from(data['profile'] as Map)
          : <String, dynamic>{};

      final initial = ProfileData(
        fullName: _userName,
        email: _email,
        gender: (profileMap['gender'] ?? 'Other').toString(),
        age: profileMap['age'] is int
            ? profileMap['age'] as int
            : int.tryParse('${profileMap['age'] ?? ''}'),
        weightKg: (profileMap['weight'] as num?)?.toDouble(),
        heightCm: profileMap['height'] is int
            ? profileMap['height'] as int
            : int.tryParse('${profileMap['height'] ?? ''}'),
        activityLevel:
            (profileMap['activityLevel'] ?? 'Moderately active (3-5 days/week)')
                .toString(),
        goal: (profileMap['goal'] ?? 'Maintain').toString(),
        dietType: (profileMap['dietType'] ?? 'Balanced').toString(),
        allergies: (profileMap['allergies'] is List)
            ? List<String>.from(
                (profileMap['allergies'] as List).map((e) => e.toString()),
              )
            : <String>[],
        dislikedFoods: (profileMap['dislikedFoods'] is List)
            ? List<String>.from(
                (profileMap['dislikedFoods'] as List).map((e) => e.toString()),
              )
            : <String>[],
      );

      if (!mounted) return;

      final updated = await Navigator.push<ProfileData>(
        context,
        MaterialPageRoute(builder: (_) => EditProfileScreen(initial: initial)),
      );

      if (updated != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'displayName': updated.fullName,
          'email': updated.email,
          'profile': {
            'gender': updated.gender,
            'age': updated.age,
            'weight': updated.weightKg,
            'height': updated.heightCm,
            'activityLevel': updated.activityLevel,
            'goal': updated.goal,
            'dietType': updated.dietType,
            'allergies': updated.allergies,
            'dislikedFoods': updated.dislikedFoods,
          },
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  Widget _premiumBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0CE),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: 12, color: Colors.orange),
          SizedBox(width: 3),
          Text(
            'Premium',
            style: TextStyle(
              fontSize: 10,
              color: Colors.orange,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [brandTeal, brandBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: _openSideDashboard,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.menu,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                const Text(
                                  'Good Morning,',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _userName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: _loadingProfile ? null : _openEditProfile,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundImage:
                                  (_photoUrl != null && _photoUrl!.isNotEmpty)
                                  ? NetworkImage(_photoUrl!)
                                  : const AssetImage(
                                          'lib/assets/images/profile_image.jpg',
                                        )
                                        as ImageProvider,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      ValueListenableBuilder<List>(
                        valueListenable: MealLogStore.meals,
                        builder: (context, meals, _) {
                          final totalCalories = meals.fold<double>(
                            0,
                            (total, meal) => total + meal.calories,
                          );
                          final totalProtein = meals.fold<double>(
                            0,
                            (total, meal) => total + meal.protein,
                          );
                          final totalCarbs = meals.fold<double>(
                            0,
                            (total, meal) => total + meal.carbs,
                          );
                          final totalFats = meals.fold<double>(
                            0,
                            (total, meal) => total + meal.fats,
                          );

                          return Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _StatCard(
                                      icon:
                                          Icons.local_fire_department_outlined,
                                      iconColor: Colors.deepOrange,
                                      title: 'Calories',
                                      value: totalCalories.toStringAsFixed(0),
                                      subtitle: 'from scanned meals',
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _StatCard(
                                      icon: Icons.fitness_center_outlined,
                                      iconColor: Colors.redAccent,
                                      title: 'Protein',
                                      value: totalProtein.toStringAsFixed(0),
                                      subtitle: 'grams tracked',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _StatCard(
                                      icon: Icons.rice_bowl_outlined,
                                      iconColor: Colors.orange,
                                      title: 'Carbs',
                                      value: totalCarbs.toStringAsFixed(0),
                                      subtitle: 'grams tracked',
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _StatCard(
                                      icon: Icons.water_drop_outlined,
                                      iconColor: Colors.blueAccent,
                                      title: 'Fats',
                                      value: totalFats.toStringAsFixed(0),
                                      subtitle: 'grams tracked',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 135,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            image: const DecorationImage(
                              image: NetworkImage(
                                'https://images.unsplash.com/photo-1546069901-ba9599a7e63c',
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            alignment: Alignment.bottomLeft,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.55),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                            child: const Text(
                              "Stay Consistent!\nYou're 2200 cal away from today's goal.",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Quick Actions',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _QuickActionButton(
                              icon: Icons.camera_alt_outlined,
                              label: 'Scan\nFood',
                              onTap: widget.onScanTap,
                            ),
                            const SizedBox(width: 10),
                            _QuickActionButton(
                              icon: Icons.add,
                              label: 'Add Meal',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const ManualNutritionCalculatorScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 10),
                            _QuickActionButton(
                              icon: Icons.trending_up,
                              label: 'View\nPlans',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const MealPlansScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        ValueListenableBuilder<bool>(
                          valueListenable: PremiumStore.isPremium,
                          builder: (context, isPremium, _) {
                            return Column(
                              children: [
                                _aiMealSuggestionsSection(isPremium),
                                const SizedBox(height: 22),
                                _weeklyAnalyticsSection(isPremium),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          ValueListenableBuilder(
            valueListenable: MealLogStore.meals,
            builder: (context, meals, _) {
              return Positioned(
                right: 18,
                bottom: 82,
                child: GestureDetector(
                  onTap: _openMealLog,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [brandTeal, brandBlue],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Icon(
                          Icons.shopping_basket_outlined,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      if (meals.isNotEmpty)
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${meals.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _openWeeklyAnalytics() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WeeklyAnalyticsScreen()),
    );
  }

  Widget _aiMealSuggestionsSection(bool isPremium) {
    return Column(
      children: [
        Row(
          children: [
            const Text(
              'AI Meal Suggestions',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const Spacer(),
            if (isPremium)
              const Text(
                'See All',
                style: TextStyle(
                  color: brandTeal,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              )
            else
              _premiumBadge(),
          ],
        ),
        const SizedBox(height: 10),
        if (isPremium)
          SizedBox(
            height: 138,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                _MealSuggestionCard(
                  imagePath:
                      'lib/assets/images/meal_plan_balance_nutrition.jpg',
                  title: 'Healthy Breakfast Bowl',
                  calories: '420 kcal',
                ),
                _MealSuggestionCard(
                  imagePath: 'lib/assets/images/onboarding_grill.jpg',
                  title: 'Grilled Chicken Salad',
                  calories: '380 kcal',
                ),
                _MealSuggestionCard(
                  imagePath: 'lib/assets/images/meal_plan_plant_based.jpg',
                  title: 'Plant Protein Bowl',
                  calories: '460 kcal',
                ),
              ],
            ),
          )
        else
          _PremiumFeatureCard(
            icon: Icons.shopping_bag_outlined,
            title: 'Unlock AI Meal Suggestions',
            subtitle:
                'Get personalized meal recommendations\ntailored to your goals',
            buttonText: 'Upgrade to Premium',
            onTap: _openPremium,
          ),
      ],
    );
  }

  Widget _weeklyAnalyticsSection(bool isPremium) {
    return Column(
      children: [
        Row(
          children: [
            const Text(
              'Weekly Analytics',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const Spacer(),
            if (isPremium)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _openWeeklyAnalytics,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Text(
                    'View Details',
                    style: TextStyle(
                      color: brandTeal,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
            else
              _premiumBadge(),
          ],
        ),
        const SizedBox(height: 10),
        if (isPremium)
          ValueListenableBuilder<List>(
            valueListenable: MealLogStore.meals,
            builder: (context, meals, _) {
              final totalCalories = meals.fold<double>(
                0,
                (total, meal) => total + meal.calories,
              );
              final average = meals.isEmpty
                  ? 1920
                  : (totalCalories / 7).round();

              return _WeeklyAnalyticsPreview(
                averageCalories: average,
                weeklyChange: '-2.3%',
                onTap: _openWeeklyAnalytics,
              );
            },
          )
        else
          _PremiumFeatureCard(
            icon: Icons.trending_up,
            title: 'Unlock Weekly Analytics',
            subtitle: 'Track your progress with detailed charts\nand insights',
            buttonText: 'Upgrade for \$3',
            onTap: _openPremium,
          ),
      ],
    );
  }
}

class _MealSuggestionCard extends StatelessWidget {
  final String imagePath;
  final String title;
  final String calories;

  const _MealSuggestionCard({
    required this.imagePath,
    required this.title,
    required this.calories,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 138,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              imagePath,
              width: double.infinity,
              height: 86,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    calories,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyAnalyticsPreview extends StatelessWidget {
  final int averageCalories;
  final String weeklyChange;
  final VoidCallback onTap;

  const _WeeklyAnalyticsPreview({
    required this.averageCalories,
    required this.weeklyChange,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const brandTeal = Color(0xFF00DFA2);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _AnalyticsMetric(
                    label: 'Average Daily Intake',
                    value: '$averageCalories kcal',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _AnalyticsMetric(
                    label: 'Weekly Change',
                    value: weeklyChange,
                    accent: brandTeal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              height: 86,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE9FFF9),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.trending_up, color: brandTeal, size: 40),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color? accent;

  const _AnalyticsMetric({
    required this.label,
    required this.value,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black54),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: accent ?? Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String subtitle;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(fontSize: 11, color: Colors.black87),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 9.5, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const brandTeal = Color(0xFF00DFA2);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 84,
          decoration: BoxDecoration(
            color: const Color(0xFFEFFFF7),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: brandTeal, size: 26),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumFeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onTap;

  const _PremiumFeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const brandTeal = Color(0xFF00DFA2);
    const brandBlue = Color(0xFF00E5FF);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Transform.translate(
            offset: const Offset(0, -14),
            child: Container(
              width: 58,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFCFFFF1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: brandTeal, size: 24),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -6),
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [brandTeal, brandBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        buttonText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
