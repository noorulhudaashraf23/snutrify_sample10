import 'package:flutter/material.dart';
import 'package:snutrify/auth/premium_screen.dart';

class MealPlansScreen extends StatefulWidget {
  const MealPlansScreen({super.key});

  @override
  State<MealPlansScreen> createState() => _MealPlansScreenState();
}

class _MealPlansScreenState extends State<MealPlansScreen> {
  static const brandTeal = Color(0xFF00DFA2);
  static const brandBlue = Color(0xFF00E5FF);

  bool _balancedExpanded = false;
  int _selectedDay = 1;

  void _openPremium(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PremiumBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plans = [
      MealPlanData(
        title: 'Balanced Nutrition',
        subtitle: 'A well-rounded meal plan for overall health',
        imagePath: 'lib/assets/images/meal_plan_balance_nutrition.jpg',
        duration: '7 days',
        calories: '2,000 kcal/day',
        macro: 'P:25% C:50% F:25%',
        locked: false,
      ),
      MealPlanData(
        title: 'Weight Loss Pro',
        subtitle: 'Calorie deficit plan for sustainable fat loss',
        imagePath: 'lib/assets/images/meal_plan_weight_loss.jpg',
        duration: '14 days',
        calories: '1,600 kcal/day',
        macro: 'P:35% C:35% F:30%',
        locked: true,
      ),
      MealPlanData(
        title: 'Muscle Builder',
        subtitle: 'High protein plan for muscle growth & recovery',
        imagePath: 'lib/assets/images/meal_plan_muscle.jpg',
        duration: '21 days',
        calories: '2,500 kcal/day',
        macro: 'P:40% C:40% F:20%',
        locked: true,
      ),
      MealPlanData(
        title: 'Keto Lifestyle',
        subtitle: 'Low-carb, high-fat plan for ketosis',
        imagePath: 'lib/assets/images/meal_plan_protein_based_power.jpg',
        duration: '30 days',
        calories: '1,800 kcal/day',
        macro: 'P:25% C:5% F:70%',
        locked: true,
      ),
      MealPlanData(
        title: 'Plant-Based Power',
        subtitle: '100% vegan nutrition plan',
        imagePath: 'lib/assets/images/meal_plan_plant_based.jpg',
        duration: '14 days',
        calories: '1,900 kcal/day',
        macro: 'P:20% C:55% F:25%',
        locked: true,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [brandTeal, brandBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(26),
                  topRight: Radius.circular(26),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      _circleBack(context),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Meal Plans',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 36),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Choose a personalized plan to reach your goals',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                children: [
                  _premiumBanner(context),
                  const SizedBox(height: 18),

                  _mealPlanCard(
                    context: context,
                    plan: plans[0],
                    expanded: _balancedExpanded,
                    onTap: () {
                      setState(() {
                        _balancedExpanded = !_balancedExpanded;
                      });
                    },
                  ),

                  if (_balancedExpanded) _balancedDetails(),

                  const SizedBox(height: 16),

                  ...plans.skip(1).map(
                        (plan) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _mealPlanCard(
                            context: context,
                            plan: plan,
                            expanded: false,
                            onTap: () => _openPremium(context),
                          ),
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

  Widget _circleBack(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: () => Navigator.pop(context),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.22),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _premiumBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E8),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFFFE7BA),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lock_outline, color: Colors.orange, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Unlock Premium Plans',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Get access to specialized meal plans designed by nutrition experts',
                  style: TextStyle(fontSize: 11.5, color: Colors.black54),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ElevatedButton(
                    onPressed: () => _openPremium(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandTeal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Upgrade Now',
                      style: TextStyle(fontSize: 12, color: Colors.white),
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

  Widget _mealPlanCard({
    required BuildContext context,
    required MealPlanData plan,
    required bool expanded,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: expanded
              ? Border.all(color: brandTeal, width: 1.5)
              : Border.all(color: Colors.transparent),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Image.asset(
                    plan.imagePath,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  if (plan.locked)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withOpacity(0.36),
                        child: const Center(
                          child: CircleAvatar(
                            radius: 23,
                            backgroundColor: Color(0x80FFFFFF),
                            child: Icon(Icons.lock_outline, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(plan.duration, style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            plan.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (plan.locked)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0CE),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.lock_outline, color: Colors.orange, size: 12),
                                SizedBox(width: 3),
                                Text(
                                  'Premium',
                                  style: TextStyle(fontSize: 10, color: Colors.orange),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plan.subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department_outlined,
                          size: 14,
                          color: Colors.black45,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          plan.calories,
                          style: const TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.track_changes, size: 14, color: Colors.black45),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            plan.macro,
                            style: const TextStyle(fontSize: 11, color: Colors.black54),
                          ),
                        ),
                      ],
                    ),
                    if (!plan.locked) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            expanded ? 'Hide Details' : 'View Details',
                            style: const TextStyle(
                              fontSize: 12,
                              color: brandTeal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            expanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: brandTeal,
                            size: 22,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _balancedDetails() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFFFF7),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final day = index + 1;
                final selected = _selectedDay == day;

                return GestureDetector(
                  onTap: () => setState(() => _selectedDay = day),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: selected ? brandTeal : Colors.white,
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 12,
                        color: selected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 14),
          Text(
            'Day $_selectedDay Meals',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          const _MealItem(
            icon: '🍳',
            title: 'Breakfast',
            meal: 'Oatmeal with berries & almonds',
          ),
          const SizedBox(height: 10),
          const _MealItem(
            icon: '🥗',
            title: 'Lunch',
            meal: 'Grilled chicken salad with quinoa',
          ),
          const SizedBox(height: 10),
          const _MealItem(
            icon: '🍽️',
            title: 'Dinner',
            meal: 'Baked salmon with sweet potato\n& broccoli',
          ),
          const SizedBox(height: 10),
          const _MealItem(
            icon: '🍎',
            title: 'Snacks',
            meal: 'Greek yogurt, apple, mixed nuts',
          ),

          const SizedBox(height: 16),

          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Balanced Nutrition plan activated')),
              );
            },
            child: Container(
              height: 44,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [brandTeal, brandBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Activate This Plan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealItem extends StatelessWidget {
  final String icon;
  final String title;
  final String meal;

  const _MealItem({
    required this.icon,
    required this.title,
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
                const SizedBox(height: 6),
                Text(
                  meal,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    height: 1.35,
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

class MealPlanData {
  final String title;
  final String subtitle;
  final String imagePath;
  final String duration;
  final String calories;
  final String macro;
  final bool locked;

  MealPlanData({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.duration,
    required this.calories,
    required this.macro,
    required this.locked,
  });
}