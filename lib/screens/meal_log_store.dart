import 'package:flutter/foundation.dart';

import '../models/saved_meal.dart';
import '../services/storage_service.dart';

class MealLogStore {
  MealLogStore._();

  static final ValueNotifier<List<SavedMeal>> meals =
      ValueNotifier<List<SavedMeal>>([]);

  static Future<void> initialize() async {
    final loaded = await StorageService().getSavedMeals();
    meals.value = loaded;
  }

  static void addMeal(SavedMeal meal) {
    meals.value = [...meals.value, meal];
    StorageService().saveMeals(meals.value);
  }

  static void deleteMeal(String id) {
    meals.value = meals.value.where((m) => m.id != id).toList();
    StorageService().saveMeals(meals.value);
  }

  static void clearAll() {
    meals.value = [];
    StorageService().saveMeals(meals.value);
  }
}
