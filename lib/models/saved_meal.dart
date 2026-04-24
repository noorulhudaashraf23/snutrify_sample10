class SavedIngredient {
  final String name;
  final double quantity;
  final String unit;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;

  SavedIngredient({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });
}

class SavedMeal {
  final String id;
  final String mealName;
  final String mealType;
  final DateTime createdAt;
  final List<SavedIngredient> ingredients;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;

  SavedMeal({
    required this.id,
    required this.mealName,
    required this.mealType,
    required this.createdAt,
    required this.ingredients,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });
}