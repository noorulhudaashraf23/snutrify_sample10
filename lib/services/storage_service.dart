import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_meal.dart';

class StorageService {
  Future<void> saveMeals(List<SavedMeal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = meals.map((meal) => jsonEncode(meal.toJson())).toList();
    await prefs.setStringList('savedMeals', encoded);
  }

  Future<List<SavedMeal>> getSavedMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('savedMeals') ?? [];
    return stored
        .map((item) {
          try {
            final decoded = jsonDecode(item) as Map<String, dynamic>;
            return SavedMeal.fromJson(decoded);
          } catch (_) {
            return null;
          }
        })
        .whereType<SavedMeal>()
        .toList();
  }

  Future<void> saveMeal(String meal) async {
    final prefs = await SharedPreferences.getInstance();
    final meals = prefs.getStringList('meals') ?? [];
    meals.add(meal);
    await prefs.setStringList('meals', meals);
  }

  Future<List<String>> getMeals() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('meals') ?? [];
  }
}
