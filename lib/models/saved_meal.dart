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

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
    };
  }

  factory SavedIngredient.fromJson(Map<String, dynamic> json) {
    return SavedIngredient(
      name: json['name'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? '',
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
      fats: (json['fats'] as num?)?.toDouble() ?? 0,
    );
  }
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mealName': mealName,
      'mealType': mealType,
      'createdAt': createdAt.toIso8601String(),
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
    };
  }

  factory SavedMeal.fromJson(Map<String, dynamic> json) {
    final ingredients = <SavedIngredient>[];
    if (json['ingredients'] is List) {
      for (final item in json['ingredients'] as List) {
        if (item is Map<String, dynamic>) {
          ingredients.add(SavedIngredient.fromJson(item));
        }
      }
    }

    return SavedMeal(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      mealName: json['mealName'] as String? ?? 'Unknown Meal',
      mealType: json['mealType'] as String? ?? 'Scan',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      ingredients: ingredients,
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
      fats: (json['fats'] as num?)?.toDouble() ?? 0,
    );
  }
}
