import 'package:flutter/foundation.dart';
import '../models/saved_meal.dart';

class MealLogStore {
  MealLogStore._();

  static final ValueNotifier<List<SavedMeal>> meals =
      ValueNotifier<List<SavedMeal>>([]);

  static void addMeal(SavedMeal meal) {
    meals.value = [...meals.value, meal];
  }

  static void deleteMeal(String id) {
    meals.value = meals.value.where((m) => m.id != id).toList();
  }

  static void clearAll() {
    meals.value = [];
  }
}