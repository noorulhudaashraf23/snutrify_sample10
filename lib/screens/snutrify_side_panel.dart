import 'package:flutter/material.dart';

import 'package:snutrify/models/saved_meal.dart';
import 'package:snutrify/screens/meal_log_store.dart';

class SnutrifySidePanel extends StatelessWidget {
  static const brandTeal = Color(0xFF00DFA2);
  static const brandBlue = Color(0xFF00E5FF);

  final String userName;
  final String? photoUrl;
  final VoidCallback onViewSettings;

  const SnutrifySidePanel({
    super.key,
    required this.userName,
    required this.photoUrl,
    required this.onViewSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(22),
        bottomRight: Radius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: Column(
        children: [
          Container(
            height: 54,
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [brandTeal, brandBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.eco, color: Colors.white, size: 17),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Snutrify',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.close, size: 18),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<List<SavedMeal>>(
              valueListenable: MealLogStore.meals,
              builder: (context, meals, _) {
                final chats = meals
                    .where(
                      (meal) => meal.mealType.toLowerCase().contains('chat'),
                    )
                    .toList()
                    .reversed
                    .take(3)
                    .toList();

                final recentMeals = meals.reversed.toList();

                return Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                  child: Column(
                    children: [
                      _sectionTitle(Icons.chat_bubble_outline, 'Chat History'),
                      const SizedBox(height: 8),
                      _chatHistory(chats),
                      const SizedBox(height: 14),
                      Divider(color: Colors.grey.shade200),
                      const SizedBox(height: 10),
                      _mealHistoryTitle(recentMeals.isNotEmpty),
                      const SizedBox(height: 10),
                      Expanded(child: _mealHistory(recentMeals)),
                      const SizedBox(height: 14),
                      _userSettingsCard(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.black45),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mealHistoryTitle(bool hasMeals) {
    return Row(
      children: [
        const Icon(Icons.camera_alt_outlined, size: 15, color: Colors.black45),
        const SizedBox(width: 6),
        const Text(
          'Meal History',
          style: TextStyle(
            fontSize: 12,
            color: Colors.black54,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        if (hasMeals)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: MealLogStore.clearAll,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(
                'Clear',
                style: TextStyle(
                  fontSize: 10.5,
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _chatHistory(List<SavedMeal> chats) {
    if (chats.isEmpty) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(left: 22, top: 2),
          child: Text(
            'No chats yet',
            style: TextStyle(fontSize: 10.5, color: Colors.black38),
          ),
        ),
      );
    }

    return Column(
      children: chats.map((meal) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.chat_bubble_outline,
                  size: 14,
                  color: Colors.black38,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.mealName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                        height: 1.18,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatShortDate(meal.createdAt),
                      style: TextStyle(
                        fontSize: 9.5,
                        color: Colors.black.withValues(alpha: 0.35),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => MealLogStore.deleteMeal(meal.id),
                child: const SizedBox(
                  width: 28,
                  height: 28,
                  child: Icon(
                    Icons.delete_outline,
                    size: 17,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _mealHistory(List<SavedMeal> meals) {
    if (meals.isEmpty) {
      return Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 26),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.camera_alt_outlined, size: 34, color: Colors.black26),
              SizedBox(height: 8),
              Text(
                'No meals scanned yet',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black45,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Start scanning food to build your history',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: Colors.black38),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: meals.length,
      itemBuilder: (context, index) {
        final meal = meals[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Color(0xFFD8FFF3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.restaurant_outlined,
                  size: 16,
                  color: brandTeal,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.mealName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${meal.calories.toStringAsFixed(0)} kcal - ${_formatShortDate(meal.createdAt)}',
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => MealLogStore.deleteMeal(meal.id),
                child: const SizedBox(
                  width: 30,
                  height: 30,
                  child: Icon(
                    Icons.delete_outline,
                    size: 17,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _userSettingsCard() {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onViewSettings,
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [brandTeal, brandBlue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: brandTeal.withValues(alpha: 0.22),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: (photoUrl != null && photoUrl!.isNotEmpty)
                  ? NetworkImage(photoUrl!)
                  : const AssetImage('lib/assets/images/profile_image.jpg')
                        as ImageProvider,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'View Settings',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }

  String _formatShortDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}';
  }
}
