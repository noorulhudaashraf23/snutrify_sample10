import 'package:flutter/material.dart';
import 'package:snutrify/screens/meal_log_store.dart';

import '../models/saved_meal.dart';

class ManualNutritionCalculatorScreen extends StatefulWidget {
  const ManualNutritionCalculatorScreen({super.key});

  @override
  State<ManualNutritionCalculatorScreen> createState() =>
      _ManualNutritionCalculatorScreenState();
}

class _ManualNutritionCalculatorScreenState
    extends State<ManualNutritionCalculatorScreen> {
  static const brandTeal = Color(0xFF00DFA2);
  static const brandBlue = Color(0xFF00E5FF);

  final mealNameCtrl = TextEditingController();

  String selectedMealType = 'Breakfast';

  final List<_IngredientEntry> ingredients = [];

  final Map<String, Map<String, double>> foodData = {
    'Eggs': {'calories': 155, 'protein': 13, 'carbs': 1.1, 'fats': 11},
    'Apple': {'calories': 52, 'protein': 0.3, 'carbs': 14, 'fats': 0.2},
    'Banana': {'calories': 89, 'protein': 1.1, 'carbs': 23, 'fats': 0.3},
    'Chicken': {'calories': 165, 'protein': 31, 'carbs': 0, 'fats': 3.6},
    'Rice': {'calories': 130, 'protein': 2.7, 'carbs': 28, 'fats': 0.3},
  };

  double get totalCalories => ingredients.fold(0, (sum, i) => sum + i.calories);

  double get totalProtein => ingredients.fold(0, (sum, i) => sum + i.protein);

  double get totalCarbs => ingredients.fold(0, (sum, i) => sum + i.carbs);

  double get totalFats => ingredients.fold(0, (sum, i) => sum + i.fats);

  @override
  void dispose() {
    mealNameCtrl.dispose();
    super.dispose();
  }

  void _addIngredient(String name) {
    if (!foodData.containsKey(name)) return;

    setState(() {
      ingredients.add(
        _IngredientEntry(
          name: name,
          quantity: name == 'Eggs' ? 80 : 100,
          unit: 'g',
          base: foodData[name]!,
        ),
      );
    });
  }

  void _deleteIngredient(int index) {
    setState(() => ingredients.removeAt(index));
  }

  void _saveMeal() {
    if (ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one ingredient')),
      );
      return;
    }

    final mealName = mealNameCtrl.text.trim().isEmpty
        ? ingredients.first.name.toLowerCase()
        : mealNameCtrl.text.trim();

    final meal = SavedMeal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mealName: mealName,
      mealType: selectedMealType,
      createdAt: DateTime.now(),
      ingredients: ingredients.map((i) {
        return SavedIngredient(
          name: i.name,
          quantity: i.quantity,
          unit: i.unit,
          calories: i.calories,
          protein: i.protein,
          carbs: i.carbs,
          fats: i.fats,
        );
      }).toList(),
      calories: totalCalories,
      protein: totalProtein,
      carbs: totalCarbs,
      fats: totalFats,
    );

    MealLogStore.addMeal(meal);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Meal saved to basket')));

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [brandTeal, brandBlue]),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(26),
                  topRight: Radius.circular(26),
                ),
              ),
              child: Row(
                children: [
                  _circleBack(),
                  const SizedBox(width: 18),
                  const Text(
                    'Manual Nutrition Calculator',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
                child: Column(
                  children: [
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Meal Name'),
                          const SizedBox(height: 10),
                          _input(controller: mealNameCtrl, hint: 'e.g., eggs'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Meal Type'),
                          const SizedBox(height: 14),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            childAspectRatio: 1.45,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            children: [
                              _mealTypeBox('Breakfast', '🍳'),
                              _mealTypeBox('Lunch', '🥗'),
                              _mealTypeBox('Dinner', '🍽️'),
                              _mealTypeBox('Snack', '🍎'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Ingredients'),
                          const SizedBox(height: 12),
                          _searchBox(),
                          const SizedBox(height: 14),
                          if (ingredients.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 34),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.restaurant,
                                      size: 42,
                                      color: Colors.black26,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'No ingredients added yet',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.black45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            Column(
                              children: List.generate(ingredients.length, (i) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _ingredientRow(i),
                                );
                              }),
                            ),
                        ],
                      ),
                    ),
                    if (ingredients.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      _summaryCard(),
                    ],
                    const SizedBox(height: 22),
                    _gradientButton('Save Meal', _saveMeal),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleBack() {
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

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: brandTeal),
        ),
      ),
    );
  }

  Widget _searchBox() {
    return Autocomplete<String>(
      optionsBuilder: (value) {
        if (value.text.trim().length < 2) return const Iterable.empty();
        return foodData.keys.where(
          (item) => item.toLowerCase().contains(value.text.toLowerCase()),
        );
      },
      onSelected: _addIngredient,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search, size: 20),
            hintText: 'Type ingredient name (2+ letters)',
            hintStyle: const TextStyle(fontSize: 12, color: Colors.black38),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        );
      },
    );
  }

  Widget _ingredientRow(int index) {
    final item = ingredients[index];

    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: item.name,
            decoration: _miniInput(),
            items: foodData.keys
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) {
              if (v == null) return;
              setState(() {
                item.name = v;
                item.base = foodData[v]!;
              });
            },
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 58,
          child: TextFormField(
            initialValue: item.quantity.toStringAsFixed(0),
            keyboardType: TextInputType.number,
            decoration: _miniInput(),
            onChanged: (v) {
              setState(() {
                item.quantity = double.tryParse(v.trim()) ?? item.quantity;
              });
            },
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 68,
          child: DropdownButtonFormField<String>(
            initialValue: item.unit,
            decoration: _miniInput(),
            items: const [
              DropdownMenuItem(value: 'g', child: Text('g')),
              DropdownMenuItem(value: 'ml', child: Text('ml')),
            ],
            onChanged: (v) => setState(() => item.unit = v ?? 'g'),
          ),
        ),
        IconButton(
          onPressed: () => _deleteIngredient(index),
          icon: const Icon(Icons.delete_outline, color: Colors.red, size: 19),
        ),
      ],
    );
  }

  InputDecoration _miniInput() {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  Widget _mealTypeBox(String title, String emoji) {
    final selected = selectedMealType == title;

    return GestureDetector(
      onTap: () => setState(() => selectedMealType = title),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFFFF7) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? brandTeal : const Color(0xFFE0E0E0),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFFFF7),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Nutrition Summary'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  'Calories',
                  '${totalCalories.toStringAsFixed(0)} kcal',
                ),
              ),
              Expanded(
                child: _summaryItem(
                  'Protein',
                  '${totalProtein.toStringAsFixed(1)}g',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  'Carbs',
                  '${totalCarbs.toStringAsFixed(1)}g',
                ),
              ),
              Expanded(
                child: _summaryItem('Fats', '${totalFats.toStringAsFixed(1)}g'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _gradientButton(String text, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [brandTeal, brandBlue]),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    );
  }
}

class _IngredientEntry {
  String name;
  double quantity;
  String unit;
  Map<String, double> base;

  _IngredientEntry({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.base,
  });

  double get factor => quantity / 100;
  double get calories => (base['calories'] ?? 0) * factor;
  double get protein => (base['protein'] ?? 0) * factor;
  double get carbs => (base['carbs'] ?? 0) * factor;
  double get fats => (base['fats'] ?? 0) * factor;
}
