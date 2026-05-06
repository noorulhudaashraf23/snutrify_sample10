import 'dart:math';

class FoodItem {
  final String name;
  final int calories;
  final double protein;
  final double carbs;
  final double fats;
  final List<String> aliases;
  final double servingGrams;
  final bool isDrink;

  const FoodItem({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    this.aliases = const [],
    this.servingGrams = 100,
    this.isDrink = false,
  });

  bool matches(String query) {
    final lower = query.toLowerCase().trim();
    if (name.toLowerCase() == lower) return true;
    if (aliases.any((alias) => alias.toLowerCase() == lower)) return true;
    if (lower.contains(name.toLowerCase())) return true;
    for (final alias in aliases) {
      if (lower.contains(alias.toLowerCase())) return true;
    }
    return false;
  }

  double nutritionScaleFor(double grams) {
    return grams / servingGrams;
  }
}

final Map<String, FoodItem> foodDB = {
  "mixed meal": FoodItem(
    name: "Mixed Meal",
    calories: 180,
    protein: 8,
    carbs: 22,
    fats: 7,
    aliases: const ["food", "meal", "unknown food"],
  ),
  "biryani": FoodItem(
    name: "Biryani",
    calories: 290,
    protein: 10,
    carbs: 35,
    fats: 12,
    aliases: const ["biriyani"],
  ),
  "pulao": FoodItem(
    name: "Pulao",
    calories: 250,
    protein: 6,
    carbs: 40,
    fats: 8,
    aliases: const ["palaw", "palau", "pilaf"],
  ),
  "french fries": FoodItem(
    name: "French Fries",
    calories: 320,
    protein: 4,
    carbs: 42,
    fats: 15,
    aliases: const ["fries"],
  ),
  "chicken roll": FoodItem(
    name: "Chicken Roll",
    calories: 300,
    protein: 14,
    carbs: 28,
    fats: 12,
    aliases: const ["roll"],
  ),
  "grilled chicken breast": FoodItem(
    name: "Grilled Chicken Breast",
    calories: 165,
    protein: 31,
    carbs: 0,
    fats: 3.6,
    aliases: const ["grilled chicken", "chicken breast"],
  ),
  "samosa": FoodItem(
    name: "Samosa",
    calories: 260,
    protein: 5,
    carbs: 30,
    fats: 14,
    aliases: const ["samoosa"],
  ),
  "macaroni": FoodItem(
    name: "Macaroni",
    calories: 220,
    protein: 6,
    carbs: 35,
    fats: 7,
  ),
  "daal chana": FoodItem(
    name: "Daal Chana",
    calories: 180,
    protein: 9,
    carbs: 25,
    fats: 5,
    aliases: const ["dal chana", "chana dal"],
  ),
  "shake": FoodItem(
    name: "Shake",
    calories: 200,
    protein: 8,
    carbs: 30,
    fats: 6,
    aliases: const ["milkshake"],
    servingGrams: 300,
    isDrink: true,
  ),
  "juice": FoodItem(
    name: "Juice",
    calories: 120,
    protein: 1,
    carbs: 28,
    fats: 0,
    aliases: const ["fruit juice"],
    servingGrams: 250,
    isDrink: true,
  ),
  "brownie": FoodItem(
    name: "Brownie",
    calories: 280,
    protein: 3,
    carbs: 35,
    fats: 14,
  ),
  "eggs": FoodItem(
    name: "Eggs",
    calories: 155,
    protein: 13,
    carbs: 1,
    fats: 11,
    aliases: const ["egg"],
  ),
  "bread": FoodItem(
    name: "Bread",
    calories: 80,
    protein: 3,
    carbs: 15,
    fats: 1,
    aliases: const ["break"],
  ),
  "paratha": FoodItem(
    name: "Paratha",
    calories: 260,
    protein: 5,
    carbs: 30,
    fats: 12,
  ),
  "chai": FoodItem(
    name: "Chai",
    calories: 90,
    protein: 2,
    carbs: 10,
    fats: 3,
    aliases: const ["tea"],
    servingGrams: 180,
    isDrink: true,
  ),
  "coffee": FoodItem(
    name: "Coffee",
    calories: 60,
    protein: 1,
    carbs: 5,
    fats: 2,
    servingGrams: 180,
    isDrink: true,
  ),
  "green tea": FoodItem(
    name: "Green Tea",
    calories: 5,
    protein: 0,
    carbs: 1,
    fats: 0,
    servingGrams: 180,
    isDrink: true,
  ),
  "vegetable rice": FoodItem(
    name: "Vegetable Rice",
    calories: 210,
    protein: 5,
    carbs: 38,
    fats: 6,
  ),
  "fried rice": FoodItem(
    name: "Fried Rice",
    calories: 300,
    protein: 8,
    carbs: 45,
    fats: 10,
    aliases: const [
      "fried rice with chicken manchurian",
      "fried rice with chilli chicken",
    ],
  ),
  "chicken manchurian": FoodItem(
    name: "Chicken Manchurian",
    calories: 280,
    protein: 18,
    carbs: 20,
    fats: 14,
    aliases: const ["manchurian"],
  ),
  "chilli chicken": FoodItem(
    name: "Chilli Chicken",
    calories: 260,
    protein: 20,
    carbs: 15,
    fats: 14,
    aliases: const ["chicken chilli", "chilli chicken dry"],
  ),
};

FoodItem? findFoodItem(String query) {
  if (query.isEmpty) return null;
  final lower = query.toLowerCase().trim();
  if (foodDB.containsKey(lower)) {
    return foodDB[lower];
  }

  for (final item in foodDB.values) {
    if (item.name.toLowerCase() == lower ||
        item.aliases.any((alias) => alias.toLowerCase() == lower)) {
      return item;
    }
  }

  final rankedItems = foodDB.values.toList()
    ..sort((a, b) => _longestFoodTerm(b).compareTo(_longestFoodTerm(a)));

  for (final item in rankedItems) {
    if (lower.contains(item.name.toLowerCase()) ||
        item.aliases.any((alias) => lower.contains(alias.toLowerCase()))) {
      return item;
    }
  }
  return null;
}

int _longestFoodTerm(FoodItem item) {
  final aliasLength = item.aliases.fold<int>(
    0,
    (longest, alias) => max(longest, alias.length),
  );
  return max(item.name.length, aliasLength);
}

FoodItem getRandomFood() {
  final values = foodDB.values.toList();
  return values[Random().nextInt(values.length)];
}

List<String> getFoodSuggestions() {
  return foodDB.values.map((item) => item.name).toList();
}
