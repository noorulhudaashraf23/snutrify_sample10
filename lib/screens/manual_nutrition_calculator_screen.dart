import 'package:flutter/material.dart';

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
  final ingredientCtrl = TextEditingController();

  String selectedMealType = 'Breakfast';
  String selectedIngredient = '';
  double quantity = 100;
  String unit = 'g';

  double calories = 0;
  double protein = 0;
  double carbs = 0;
  double fats = 0;

  final Map<String, Map<String, double>> foodData = {
    'Apple': {
      'calories': 52,
      'protein': 0.3,
      'carbs': 14,
      'fats': 0.2,
    },
    'Banana': {
      'calories': 89,
      'protein': 1.1,
      'carbs': 23,
      'fats': 0.3,
    },
    'Chicken': {
      'calories': 165,
      'protein': 31,
      'carbs': 0,
      'fats': 3.6,
    },
    'Rice': {
      'calories': 130,
      'protein': 2.7,
      'carbs': 28,
      'fats': 0.3,
    },
    'Egg': {
      'calories': 155,
      'protein': 13,
      'carbs': 1.1,
      'fats': 11,
    },
  };

  @override
  void dispose() {
    mealNameCtrl.dispose();
    ingredientCtrl.dispose();
    super.dispose();
  }

  void _calculateNutrition(String food) {
    final data = foodData[food];
    if (data == null) return;

    final factor = quantity / 100;

    setState(() {
      selectedIngredient = food;
      calories = (data['calories'] ?? 0) * factor;
      protein = (data['protein'] ?? 0) * factor;
      carbs = (data['carbs'] ?? 0) * factor;
      fats = (data['fats'] ?? 0) * factor;
    });
  }

  void _saveMeal() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Meal saved successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasIngredient = selectedIngredient.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [brandTeal, brandBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(0),
                  bottomRight: Radius.circular(0),
                  topLeft: Radius.circular(26),
                  topRight: Radius.circular(26),
                ),
              ),
              child: Row(
                children: [
                  _circleBack(context),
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
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                child: Column(
                  children: [
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Meal Name'),
                          const SizedBox(height: 10),
                          _input(
                            controller: mealNameCtrl,
                            hint: 'e.g., Grilled Chicken Bowl',
                          ),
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
                          if (!hasIngredient)
                            Column(
                              children: const [
                                SizedBox(height: 28),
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
                                SizedBox(height: 4),
                                Text(
                                  'Click “Add” to search and add ingredients',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black38,
                                  ),
                                ),
                              ],
                            )
                          else
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    selectedIngredient,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                                SizedBox(
                                  width: 64,
                                  child: TextField(
                                    keyboardType: TextInputType.number,
                                    controller: TextEditingController(
                                      text: quantity.toStringAsFixed(0),
                                    ),
                                    onChanged: (v) {
                                      quantity =
                                          double.tryParse(v.trim()) ?? 100;
                                      _calculateNutrition(selectedIngredient);
                                    },
                                    decoration: _miniDecoration(),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: const Color(0xFFE0E0E0),
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: unit,
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'g',
                                          child: Text('g'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'ml',
                                          child: Text('ml'),
                                        ),
                                      ],
                                      onChanged: (v) {
                                        setState(() => unit = v ?? 'g');
                                      },
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      selectedIngredient = '';
                                      calories = 0;
                                      protein = 0;
                                      carbs = 0;
                                      fats = 0;
                                    });
                                  },
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    if (hasIngredient) ...[
                      const SizedBox(height: 18),
                      Container(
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
                            const Text(
                              'Nutrition Summary',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _summaryItem(
                                    'Calories',
                                    '${calories.toStringAsFixed(0)} kcal',
                                  ),
                                ),
                                Expanded(
                                  child: _summaryItem(
                                    'Protein',
                                    '${protein.toStringAsFixed(1)}g',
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
                                    '${carbs.toStringAsFixed(1)}g',
                                  ),
                                ),
                                Expanded(
                                  child: _summaryItem(
                                    'Fats',
                                    '${fats.toStringAsFixed(1)}g',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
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
        child: const Icon(
          Icons.arrow_back,
          color: Colors.white,
          size: 20,
        ),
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
        hintStyle: const TextStyle(fontSize: 13, color: Colors.black38),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
      ),
    );
  }

  Widget _searchBox() {
    return Autocomplete<String>(
      optionsBuilder: (value) {
        if (value.text.trim().length < 2) return const Iterable<String>.empty();
        return foodData.keys.where(
          (item) => item.toLowerCase().contains(value.text.toLowerCase()),
        );
      },
      onSelected: _calculateNutrition,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search, size: 20),
            hintText: 'Type ingredient name (2+ letters)',
            hintStyle: const TextStyle(fontSize: 12, color: Colors.black38),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
          ),
        );
      },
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

  InputDecoration _miniDecoration() {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _summaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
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
          gradient: const LinearGradient(
            colors: [brandTeal, brandBlue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}