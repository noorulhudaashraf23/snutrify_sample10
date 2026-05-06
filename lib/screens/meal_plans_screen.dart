import 'package:flutter/material.dart';
import 'package:snutrify/auth/premium_screen.dart';
import 'package:snutrify/services/premium_store.dart';

class MealPlansScreen extends StatefulWidget {
  const MealPlansScreen({super.key});

  @override
  State<MealPlansScreen> createState() => _MealPlansScreenState();
}

class _MealPlansScreenState extends State<MealPlansScreen> {
  static const brandTeal = Color(0xFF00DFA2);
  static const brandBlue = Color(0xFF00E5FF);

  int? _expandedIndex;
  int _selectedDay = 1;
  String? _activePlan;

  final List<MealPlanData> _plans = const [
    MealPlanData(
      title: 'Balanced Nutrition',
      subtitle: 'A well-rounded meal plan for overall health',
      imagePath: 'lib/assets/images/meal_plan_balance_nutrition.jpg',
      duration: '7 days',
      calories: '2,000 kcal/day',
      macro: 'P:25% C:50% F:25%',
      requiresPremium: false,
    ),
    MealPlanData(
      title: 'Weight Loss Pro',
      subtitle: 'Calorie deficit plan for sustainable fat loss',
      imagePath: 'lib/assets/images/meal_plan_weight_loss.jpg',
      duration: '14 days',
      calories: '1,600 kcal/day',
      macro: 'P:35% C:35% F:30%',
      requiresPremium: true,
    ),
    MealPlanData(
      title: 'Muscle Builder',
      subtitle: 'High protein plan for muscle growth & recovery',
      imagePath: 'lib/assets/images/meal_plan_muscle.jpg',
      duration: '21 days',
      calories: '2,500 kcal/day',
      macro: 'P:40% C:40% F:20%',
      requiresPremium: true,
    ),
    MealPlanData(
      title: 'Keto Lifestyle',
      subtitle: 'Low-carb, high-fat plan for ketosis',
      imagePath: 'lib/assets/images/meal_plan_protein_based_power.jpg',
      duration: '30 days',
      calories: '1,800 kcal/day',
      macro: 'P:25% C:5% F:70%',
      requiresPremium: true,
    ),
    MealPlanData(
      title: 'Plant-Based Power',
      subtitle: '100% vegan nutrition plan',
      imagePath: 'lib/assets/images/meal_plan_plant_based.jpg',
      duration: '14 days',
      calories: '1,900 kcal/day',
      macro: 'P:20% C:55% F:25%',
      requiresPremium: true,
    ),
  ];

  void _openPremium(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PremiumBottomSheet(),
    );
  }

  void _handlePlanTap({required int index, required bool isPremium}) {
    final plan = _plans[index];
    final locked = plan.requiresPremium && !isPremium;

    if (locked) {
      _openPremium(context);
      return;
    }

    setState(() {
      _selectedDay = 1;
      _expandedIndex = _expandedIndex == index ? null : index;
    });
  }

  void _activatePlan(MealPlanData plan) {
    setState(() {
      _activePlan = plan.title;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${plan.title} activated')));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: PremiumStore.isPremium,
      builder: (context, isPremium, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF7F8FA),
          body: SafeArea(
            child: Column(
              children: [
                _header(context),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                    itemCount: _plans.length + (isPremium ? 0 : 1),
                    itemBuilder: (context, rawIndex) {
                      if (!isPremium && rawIndex == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: _premiumBanner(context),
                        );
                      }

                      final index = rawIndex - (isPremium ? 0 : 1);
                      final plan = _plans[index];
                      final expanded = _expandedIndex == index;
                      final locked = plan.requiresPremium && !isPremium;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          children: [
                            _mealPlanCard(
                              plan: plan,
                              locked: locked,
                              expanded: expanded,
                              active: _activePlan == plan.title,
                              onTap: () => _handlePlanTap(
                                index: index,
                                isPremium: isPremium,
                              ),
                            ),
                            if (expanded)
                              _planDetails(
                                plan: plan,
                                active: _activePlan == plan.title,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context) {
    return Container(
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
          color: Colors.white.withValues(alpha: 0.22),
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
            color: Colors.black.withValues(alpha: 0.05),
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
            child: const Icon(
              Icons.lock_outline,
              color: Colors.orange,
              size: 20,
            ),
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
    required MealPlanData plan,
    required bool locked,
    required bool expanded,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: expanded || active
              ? Border.all(color: brandTeal, width: 1.5)
              : Border.all(color: Colors.transparent),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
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
                  if (locked)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.38),
                        child: const Center(
                          child: CircleAvatar(
                            radius: 23,
                            backgroundColor: Color(0x80FFFFFF),
                            child: Icon(
                              Icons.lock_outline,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        plan.duration,
                        style: const TextStyle(fontSize: 10),
                      ),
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
                        if (active)
                          const Icon(
                            Icons.check_circle,
                            color: brandTeal,
                            size: 18,
                          )
                        else if (locked)
                          _premiumBadge(),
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
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.track_changes,
                          size: 14,
                          color: Colors.black45,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            plan.macro,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          locked
                              ? 'Premium'
                              : expanded
                              ? 'View Details'
                              : 'Tap to view',
                          style: TextStyle(
                            fontSize: 12,
                            color: locked ? Colors.orange : brandTeal,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          locked
                              ? Icons.lock_outline
                              : expanded
                              ? Icons.keyboard_arrow_down_rounded
                              : Icons.chevron_right,
                          color: locked ? Colors.orange : brandTeal,
                          size: 22,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _premiumBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0CE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.lock_outline, color: Colors.orange, size: 12),
          SizedBox(width: 3),
          Text('Premium', style: TextStyle(fontSize: 10, color: Colors.orange)),
        ],
      ),
    );
  }

  Widget _planDetails({required MealPlanData plan, required bool active}) {
    final totalDays = _durationDays(plan.duration);
    final meals = _mealsFor(plan.title, _selectedDay);

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFFFF7),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: totalDays,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final day = index + 1;
                final selected = _selectedDay == day;

                return GestureDetector(
                  onTap: () => setState(() => _selectedDay = day),
                  child: CircleAvatar(
                    radius: 17,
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
          _MealItem(
            icon: Icons.breakfast_dining_outlined,
            title: 'Breakfast',
            meal: meals.breakfast,
          ),
          const SizedBox(height: 10),
          _MealItem(
            icon: Icons.lunch_dining_outlined,
            title: 'Lunch',
            meal: meals.lunch,
          ),
          const SizedBox(height: 10),
          _MealItem(
            icon: Icons.dinner_dining_outlined,
            title: 'Dinner',
            meal: meals.dinner,
          ),
          const SizedBox(height: 10),
          _MealItem(
            icon: Icons.apple_outlined,
            title: 'Snacks',
            meal: meals.snacks,
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: active ? null : () => _activatePlan(plan),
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
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      active ? Icons.check_circle : Icons.check_circle_outline,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      active ? 'Active Plan' : 'Activate This Plan',
                      style: const TextStyle(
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

  int _durationDays(String duration) {
    return int.tryParse(duration.split(' ').first) ?? 7;
  }

  _PlanMeals _mealsFor(String title, int day) {
    switch (title) {
      case 'Weight Loss Pro':
        return const _PlanMeals(
          breakfast: 'Egg white omelet with spinach',
          lunch: 'Turkey breast with mixed greens',
          dinner: 'Grilled fish with asparagus',
          snacks: 'Carrot sticks, protein shake',
        );
      case 'Muscle Builder':
        return const _PlanMeals(
          breakfast: 'Greek yogurt, eggs, whole-grain toast',
          lunch: 'Chicken breast with brown rice & veggies',
          dinner: 'Lean beef with pasta & greens',
          snacks: 'Protein bar, cottage cheese, banana',
        );
      case 'Keto Lifestyle':
        return const _PlanMeals(
          breakfast: 'Avocado & eggs with bacon',
          lunch: 'Caesar salad with grilled chicken',
          dinner: 'Ribeye steak with cauliflower mash',
          snacks: 'Cheese, macadamia nuts, pork rinds',
        );
      case 'Plant-Based Power':
        return const _PlanMeals(
          breakfast: 'Smoothie bowl with chia seeds',
          lunch: 'Buddha bowl with tofu & quinoa',
          dinner: 'Lentil curry with brown rice',
          snacks: 'Hummus with veggies, fruit, nuts',
        );
      default:
        return const _PlanMeals(
          breakfast: 'Oatmeal with berries & almonds',
          lunch: 'Grilled chicken salad with quinoa',
          dinner: 'Baked salmon with sweet potato & broccoli',
          snacks: 'Greek yogurt, apple, mixed nuts',
        );
    }
  }
}

class _MealItem extends StatelessWidget {
  final IconData icon;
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
          Icon(icon, color: _MealPlansScreenState.brandTeal, size: 22),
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
  final bool requiresPremium;

  const MealPlanData({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.duration,
    required this.calories,
    required this.macro,
    required this.requiresPremium,
  });
}

class _PlanMeals {
  final String breakfast;
  final String lunch;
  final String dinner;
  final String snacks;

  const _PlanMeals({
    required this.breakfast,
    required this.lunch,
    required this.dinner,
    required this.snacks,
  });
}
