import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:snutrify/models/saved_meal.dart';
import 'package:snutrify/nutrition/food_database.dart';
import 'package:snutrify/screens/meal_log_store.dart';
import 'package:snutrify/services/allergy_service.dart';

class FoodDetectedScreen extends StatefulWidget {
  final File? imageFile;
  final String detectedLabel;
  final double confidence;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final int? servingWeightGrams;
  final String portionDescription;
  final String analysisSummary;
  final List<String> allergyWarnings;

  const FoodDetectedScreen({
    super.key,
    this.imageFile,
    this.detectedLabel = 'Detected Food',
    this.confidence = 0.0,
    this.calories = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fats = 0,
    this.servingWeightGrams,
    this.portionDescription = '',
    this.analysisSummary = '',
    this.allergyWarnings = const [],
  });

  @override
  State<FoodDetectedScreen> createState() => _FoodDetectedScreenState();
}

class _FoodDetectedScreenState extends State<FoodDetectedScreen> {
  static const Color _teal = Color(0xFF00C8B8);
  static const Color _tealLight = Color(0xFFE7FFF9);
  static const Color _pageBg = Color(0xFFF8F8F8);

  final TextEditingController _ingredientCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _aiQuestionCtrl = TextEditingController();
  final TextEditingController _dishNameCtrl = TextEditingController();
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  late List<_DetectedIngredient> _ingredients;
  late String _mealName;
  late String _aiResponse;
  List<String> _dishSuggestions = [];
  List<String> _ingredientSuggestions = [];
  List<String> _profileAllergies = [];
  bool _isEditingDishName = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _mealName = widget.detectedLabel;
    _dishNameCtrl.text = _mealName;
    _ingredients = _initialIngredients();
    _aiResponse = _buildAiResponse();
    _listenProfileAllergies();
  }

  @override
  void dispose() {
    _ingredientCtrl.dispose();
    _weightCtrl.dispose();
    _aiQuestionCtrl.dispose();
    _dishNameCtrl.dispose();
    _profileSub?.cancel();
    super.dispose();
  }

  double get _totalCalories =>
      _ingredients.fold(0, (total, item) => total + item.calories);
  double get _totalProtein =>
      _ingredients.fold(0, (total, item) => total + item.protein);
  double get _totalCarbs =>
      _ingredients.fold(0, (total, item) => total + item.carbs);
  double get _totalFats =>
      _ingredients.fold(0, (total, item) => total + item.fats);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, size: 20),
        ),
        title: const Text(
          'Food Detected',
          style: TextStyle(
            color: Colors.black,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _rescan,
                  icon: const Icon(Icons.refresh, size: 17),
                  label: const Text('Rescan'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    side: const BorderSide(color: Color(0xFFE2E2E2)),
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _saved ? null : _saveMeal,
                  icon: Icon(_saved ? Icons.check : Icons.add, size: 18),
                  label: Text(_saved ? 'Saved' : 'Save to Meal History'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _teal,
                    disabledBackgroundColor: const Color(0xFF9CE6DE),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(44),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _imageHeader(),
            const SizedBox(height: 16),
            _titleCard(),
            const SizedBox(height: 16),
            _nutritionCard(),
            const SizedBox(height: 16),
            _allergenCard(),
            const SizedBox(height: 16),
            _ingredientsCard(),
            const SizedBox(height: 16),
            _addIngredientCard(),
            const SizedBox(height: 16),
            _aiCard(),
          ],
        ),
      ),
    );
  }

  Widget _imageHeader() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          Container(
            height: 150,
            width: double.infinity,
            color: Colors.white,
            child: widget.imageFile != null
                ? Image.file(widget.imageFile!, fit: BoxFit.cover)
                : const Center(
                    child: Icon(
                      Icons.restaurant_outlined,
                      color: Colors.black26,
                      size: 44,
                    ),
                  ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _teal,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome, size: 12, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    widget.confidence > 0
                        ? 'Detected ${(widget.confidence * 100).round()}%'
                        : 'Detected',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _titleCard() {
    return _card(
      child: _isEditingDishName ? _editDishNameContent() : _dishTitleContent(),
    );
  }

  Widget _dishTitleContent() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _mealName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                widget.portionDescription.isNotEmpty
                    ? widget.portionDescription
                    : 'with detected ingredients',
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _startDishNameEdit,
          icon: const Icon(Icons.edit_outlined, color: _teal, size: 20),
        ),
      ],
    );
  }

  Widget _editDishNameContent() {
    final suggestions = _dishSuggestions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Edit Dish Name',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: _cancelDishNameEdit,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  'Cancel',
                  style: TextStyle(fontSize: 10.5, color: Colors.black54),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 42,
          child: TextField(
            controller: _dishNameCtrl,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onChanged: _updateDishSuggestions,
            onSubmitted: (value) => _applyDishName(value.trim()),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _teal),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _teal),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _teal, width: 1.2),
              ),
            ),
            style: const TextStyle(fontSize: 12.5),
          ),
        ),
        const SizedBox(height: 12),
        if (suggestions.isEmpty)
          const Padding(
            padding: EdgeInsets.only(left: 2),
            child: Text(
              'No matching dishes found',
              style: TextStyle(fontSize: 11.5, color: Colors.black38),
            ),
          )
        else
          ...suggestions.map(
            (name) => InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _applyDishName(name),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                child: Text(
                  name,
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _nutritionCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nutrition Summary',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.55,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              _nutritionTile(
                label: 'Calories',
                value: '${_totalCalories.toStringAsFixed(0)} kcal',
                fill: const Color(0xFFFFF5E8),
                border: const Color(0xFFFFCB8C),
              ),
              _nutritionTile(
                label: 'Protein',
                value: '${_totalProtein.toStringAsFixed(1)}g',
                fill: const Color(0xFFFFEFEF),
                border: const Color(0xFFFFBABA),
              ),
              _nutritionTile(
                label: 'Carbs',
                value: '${_totalCarbs.toStringAsFixed(1)}g',
                fill: const Color(0xFFEFF7FF),
                border: const Color(0xFFB9D8FF),
              ),
              _nutritionTile(
                label: 'Fats',
                value: '${_totalFats.toStringAsFixed(1)}g',
                fill: const Color(0xFFF1FFF4),
                border: const Color(0xFFACE8B9),
              ),
            ],
          ),
          if (widget.analysisSummary.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              widget.analysisSummary,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black54,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _nutritionTile({
    required String label,
    required String value,
    required Color fill,
    required Color border,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Colors.black54),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _allergenCard() {
    final allergens = _possibleAllergens();
    final hasAllergens = allergens.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCED),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFF0B8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            hasAllergens ? Icons.warning_amber_rounded : Icons.info_outline,
            color: hasAllergens ? const Color(0xFFE79216) : Colors.orange,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Possible Allergens',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 7),
                Text(
                  hasAllergens ? allergens.join(', ') : _noAllergenMessage(),
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.35,
                    color: hasAllergens
                        ? const Color(0xFF7A4B00)
                        : Colors.black54,
                  ),
                ),
                if (widget.allergyWarnings.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Matches saved allergies: ${widget.allergyWarnings.join(', ')}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ingredientsCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detected Ingredients',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (_ingredients.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No ingredients detected. Add one below to continue.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            )
          else
            ...List.generate(_ingredients.length, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == _ingredients.length - 1 ? 0 : 8,
                ),
                child: _ingredientRow(index),
              );
            }),
        ],
      ),
    );
  }

  Widget _ingredientRow(int index) {
    final item = _ingredients[index];

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE3E3E3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, height: 1.2),
            ),
          ),
          _roundIcon(Icons.remove, () => _changeIngredientAmount(index, -10)),
          SizedBox(
            width: 34,
            child: Text(
              item.quantity.toStringAsFixed(0),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10.5),
            ),
          ),
          _unitMenu(index),
          _roundIcon(Icons.add, () => _changeIngredientAmount(index, 10)),
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 26, height: 30),
            padding: EdgeInsets.zero,
            onPressed: () => _deleteIngredient(index),
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _unitMenu(int index) {
    return Container(
      height: 28,
      padding: const EdgeInsets.only(left: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _ingredients[index].unit,
          iconSize: 16,
          style: const TextStyle(color: Colors.black, fontSize: 10.5),
          items: const [
            DropdownMenuItem(value: 'g', child: Text('g')),
            DropdownMenuItem(value: 'ml', child: Text('ml')),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _ingredients[index].unit = value;
              _aiResponse = _buildAiResponse();
            });
          },
        ),
      ),
    );
  }

  Widget _roundIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0xFFF4F4F4),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 14, color: Colors.black54),
      ),
    );
  }

  Widget _addIngredientCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add Missing Ingredient',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          _inputField(
            controller: _ingredientCtrl,
            hint: 'Search ingredient name...',
            onChanged: _updateIngredientSuggestions,
            onSubmitted: _applyIngredientSuggestion,
          ),
          if (_ingredientSuggestions.isNotEmpty) ...[
            const SizedBox(height: 8),
            _ingredientSuggestionList(),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _inputField(
                  controller: _weightCtrl,
                  hint: 'Weight (e.g., 100)',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: _addIngredient,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7BDDD7),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Add',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ingredientSuggestionList() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Column(
        children: List.generate(_ingredientSuggestions.length, (index) {
          final name = _ingredientSuggestions[index];
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _applyIngredientSuggestion(name),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  const Icon(
                    Icons.restaurant_outlined,
                    size: 15,
                    color: Colors.black38,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _aiCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _tealLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC7F6EC)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: _teal, size: 18),
              SizedBox(width: 8),
              Text(
                'Ask Snutrify AI',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(maxHeight: 150),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF85E7D5)),
            ),
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                child: Text(
                  _aiResponse,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 42,
            padding: const EdgeInsets.only(left: 14, right: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF93E8D9)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _aiQuestionCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Type your question...',
                      hintStyle: TextStyle(
                        fontSize: 10.5,
                        color: Colors.black38,
                      ),
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(fontSize: 11.5),
                    onSubmitted: (_) => _askAi(),
                  ),
                ),
                IconButton(
                  onPressed: _askAi,
                  icon: const Icon(Icons.send, color: _teal, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
  }) {
    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 11, color: Colors.black38),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _teal),
          ),
        ),
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }

  List<_DetectedIngredient> _initialIngredients() {
    final totalWeight = (widget.servingWeightGrams ?? 100).toDouble();
    final label = _mealName.toLowerCase();

    if (label.contains('biryani')) {
      return _fromParts(totalWeight, const [
        _IngredientPart('Rice', 0.48, 0.42),
        _IngredientPart('Chicken', 0.24, 0.34),
        _IngredientPart('Yogurt & Spices', 0.16, 0.08),
        _IngredientPart('Oil', 0.06, 0.14),
        _IngredientPart('Herbs', 0.06, 0.02),
      ]);
    }

    if (label.contains('pulao') || label.contains('rice')) {
      return _fromParts(totalWeight, const [
        _IngredientPart('Rice', 0.62, 0.58),
        _IngredientPart('Mixed Vegetables', 0.22, 0.16),
        _IngredientPart('Oil', 0.08, 0.20),
        _IngredientPart('Herbs & Spices', 0.08, 0.06),
      ]);
    }

    if (label.contains('chai') || label.contains('tea')) {
      return _fromParts(totalWeight, const [
        _IngredientPart('Milk Tea', 0.86, 0.72),
        _IngredientPart('Sugar', 0.10, 0.24),
        _IngredientPart('Tea Spices', 0.04, 0.04),
      ]);
    }

    if (label.contains('chicken')) {
      return _fromParts(totalWeight, const [
        _IngredientPart('Chicken Breast', 0.58, 0.62),
        _IngredientPart('Mixed Vegetables', 0.34, 0.18),
        _IngredientPart('Olive Oil', 0.05, 0.16),
        _IngredientPart('Garlic', 0.02, 0.02),
        _IngredientPart('Herbs & Spices', 0.01, 0.02),
      ]);
    }

    return _fromParts(totalWeight, [_IngredientPart(_mealName, 1, 1)]);
  }

  List<_DetectedIngredient> _fromParts(
    double totalWeight,
    List<_IngredientPart> parts,
  ) {
    final totals = _nutritionTotalsFor(_mealName, totalWeight);

    return parts.map((part) {
      final quantity = (totalWeight * part.weightFraction).clamp(1, 2000);
      return _DetectedIngredient.fromTotals(
        name: part.name,
        quantity: quantity.toDouble(),
        unit: _mealName.toLowerCase().contains('chai') ? 'ml' : 'g',
        calories: totals.calories * part.nutritionFraction,
        protein: totals.protein * part.nutritionFraction,
        carbs: totals.carbs * part.nutritionFraction,
        fats: totals.fats * part.nutritionFraction,
      );
    }).toList();
  }

  _NutritionTotals _nutritionTotalsFor(String mealName, double totalWeight) {
    final food = findFoodItem(mealName);
    if (food != null) {
      final scale = food.nutritionScaleFor(totalWeight);
      return _NutritionTotals(
        calories: food.calories * scale,
        protein: food.protein * scale,
        carbs: food.carbs * scale,
        fats: food.fats * scale,
      );
    }

    return _NutritionTotals(
      calories: _safeTotal(widget.calories, totalWeight * 1.4),
      protein: _safeTotal(widget.protein, totalWeight * 0.05),
      carbs: _safeTotal(widget.carbs, totalWeight * 0.12),
      fats: _safeTotal(widget.fats, totalWeight * 0.04),
    );
  }

  double _safeTotal(double value, double fallback) =>
      value > 0 ? value : fallback;

  void _changeIngredientAmount(int index, double delta) {
    setState(() {
      final item = _ingredients[index];
      item.quantity = (item.quantity + delta).clamp(1, 2000).toDouble();
      _aiResponse = _buildAiResponse();
    });
  }

  void _deleteIngredient(int index) {
    setState(() {
      _ingredients.removeAt(index);
      _aiResponse = _buildAiResponse();
    });
  }

  void _startDishNameEdit() {
    setState(() {
      _isEditingDishName = true;
      _dishNameCtrl.text = _mealName;
      _dishSuggestions = _matchingDishSuggestions(_mealName);
    });
  }

  void _cancelDishNameEdit() {
    setState(() {
      _isEditingDishName = false;
      _dishNameCtrl.text = _mealName;
      _dishSuggestions = [];
    });
  }

  void _updateDishSuggestions(String query) {
    setState(() {
      _dishSuggestions = _matchingDishSuggestions(query);
    });
  }

  List<String> _matchingDishSuggestions(String query) {
    final normalized = query.toLowerCase().trim();
    final allDishes = getFoodSuggestions();

    final matches =
        allDishes.where((dish) {
          final lowerDish = dish.toLowerCase();
          return normalized.isEmpty ||
              lowerDish.startsWith(normalized) ||
              lowerDish.contains(normalized);
        }).toList()..sort((a, b) {
          final aLower = a.toLowerCase();
          final bLower = b.toLowerCase();
          final aStarts = aLower.startsWith(normalized) ? 0 : 1;
          final bStarts = bLower.startsWith(normalized) ? 0 : 1;
          final startCompare = aStarts.compareTo(bStarts);
          return startCompare != 0 ? startCompare : a.compareTo(b);
        });

    return matches.take(6).toList();
  }

  void _applyDishName(String name) {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return;

    setState(() {
      _mealName = cleaned;
      _dishNameCtrl.text = cleaned;
      _isEditingDishName = false;
      _dishSuggestions = [];
      _ingredients = _initialIngredients();
      _saved = false;
      _aiResponse = _buildAiResponse();
    });
  }

  void _updateIngredientSuggestions(String query) {
    setState(() {
      _ingredientSuggestions = _matchingIngredientSuggestions(query);
    });
  }

  List<String> _matchingIngredientSuggestions(String query) {
    final normalized = query.toLowerCase().trim();
    if (normalized.isEmpty) return [];

    final allIngredients = <String>{
      ...getFoodSuggestions(),
      ..._ingredients.map((item) => item.name),
      'Rice',
      'Chicken',
      'Chicken Breast',
      'Mixed Vegetables',
      'Vegetables',
      'Olive Oil',
      'Oil',
      'Garlic',
      'Herbs & Spices',
      'Yogurt',
      'Milk',
      'Sugar',
      'Tea Spices',
      'Bread',
      'Egg',
      'Cheese',
      'Butter',
    }.toList();

    final matches =
        allIngredients.where((ingredient) {
          final lowerIngredient = ingredient.toLowerCase();
          return lowerIngredient.startsWith(normalized) ||
              lowerIngredient.contains(normalized);
        }).toList()..sort((a, b) {
          final aLower = a.toLowerCase();
          final bLower = b.toLowerCase();
          final aStarts = aLower.startsWith(normalized) ? 0 : 1;
          final bStarts = bLower.startsWith(normalized) ? 0 : 1;
          final startCompare = aStarts.compareTo(bStarts);
          return startCompare != 0 ? startCompare : a.compareTo(b);
        });

    return matches.take(6).toList();
  }

  void _applyIngredientSuggestion(String name) {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return;

    setState(() {
      _ingredientCtrl.text = cleaned;
      _ingredientCtrl.selection = TextSelection.collapsed(
        offset: cleaned.length,
      );
      _ingredientSuggestions = [];
    });
  }

  void _addIngredient() {
    final name = _ingredientCtrl.text.trim();
    final amount = double.tryParse(_weightCtrl.text.trim());

    if (name.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter ingredient name and weight')),
      );
      return;
    }

    final knownFood = findFoodItem(name);
    final caloriesPerUnit = knownFood != null ? knownFood.calories / 100 : 1.2;
    final proteinPerUnit = knownFood != null ? knownFood.protein / 100 : 0.04;
    final carbsPerUnit = knownFood != null ? knownFood.carbs / 100 : 0.10;
    final fatsPerUnit = knownFood != null ? knownFood.fats / 100 : 0.03;

    setState(() {
      _ingredients.add(
        _DetectedIngredient(
          name: name,
          quantity: amount.clamp(1, 2000).toDouble(),
          unit: 'g',
          caloriesPerUnit: caloriesPerUnit,
          proteinPerUnit: proteinPerUnit,
          carbsPerUnit: carbsPerUnit,
          fatsPerUnit: fatsPerUnit,
        ),
      );
      _ingredientCtrl.clear();
      _weightCtrl.clear();
      _ingredientSuggestions = [];
      _aiResponse = _buildAiResponse();
    });
  }

  void _askAi() {
    final question = _aiQuestionCtrl.text.trim();
    if (question.isEmpty) return;

    setState(() {
      _aiResponse =
          '${_buildAiResponse()}\n\nQuestion: $question\nAnswer: This estimate is based on your editable ingredient list. Adjust any ingredient weight and the calories/macros will update instantly.';
      _aiQuestionCtrl.clear();
    });
  }

  void _saveMeal() {
    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one ingredient first')),
      );
      return;
    }

    final meal = SavedMeal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mealName: _mealName,
      mealType: 'Scan',
      createdAt: DateTime.now(),
      ingredients: _ingredients.map((item) => item.toSaved()).toList(),
      calories: _totalCalories,
      protein: _totalProtein,
      carbs: _totalCarbs,
      fats: _totalFats,
    );

    MealLogStore.addMeal(meal);
    setState(() => _saved = true);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Meal saved to history')));
  }

  void _rescan() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _listenProfileAllergies() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _profileSub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen(
          (doc) {
            final data = doc.data() ?? {};
            final rawAllergies = data['allergies'];
            final allergies = rawAllergies is List
                ? rawAllergies
                      .map((item) => item.toString().trim())
                      .where((item) => item.isNotEmpty)
                      .toSet()
                      .toList()
                : <String>[];

            if (!mounted) return;
            setState(() {
              _profileAllergies = allergies;
              _aiResponse = _buildAiResponse();
            });
          },
          onError: (_) {
            if (!mounted) return;
            setState(() {
              _profileAllergies = [];
              _aiResponse = _buildAiResponse();
            });
          },
        );
  }

  List<String> _possibleAllergens() {
    final text = [
      _mealName,
      ..._ingredients.map((item) => item.name),
    ].join(' ').toLowerCase();

    final allergens = <String>{};
    for (final warning in widget.allergyWarnings) {
      if (warning.trim().isNotEmpty) {
        allergens.add(_titleCase(warning.trim()));
      }
    }

    final profileMatches = AllergyService().detectMatches(
      foodText: text,
      userAllergies: _profileAllergies,
    );
    for (final match in profileMatches) {
      allergens.add(_titleCase(match));
    }

    return allergens.toList()..sort();
  }

  String _noAllergenMessage() {
    if (_profileAllergies.isEmpty && widget.allergyWarnings.isEmpty) {
      return 'No saved allergies found in your profile.';
    }

    return 'No matches found for your saved profile allergies.';
  }

  String _titleCase(String value) {
    return value
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) {
          if (word.length == 1) return word.toUpperCase();
          return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
        })
        .join(' ');
  }

  String _buildAiResponse() {
    final allergens = _possibleAllergens();
    final warnings = allergens.isEmpty
        ? 'No major allergens were detected.'
        : 'Possible allergens: ${allergens.join(', ')}.';

    return 'I analyzed your $_mealName. Here is what I found:\n\n'
        'Nutritional Summary:\n'
        '- Calories: ${_totalCalories.toStringAsFixed(0)} kcal\n'
        '- Protein: ${_totalProtein.toStringAsFixed(1)}g\n'
        '- Carbs: ${_totalCarbs.toStringAsFixed(1)}g\n'
        '- Fats: ${_totalFats.toStringAsFixed(1)}g\n\n'
        'Detected ${_ingredients.length} ingredient(s). $warnings\n\n'
        'Adjust ingredient weights for a more accurate result.';
  }
}

class _DetectedIngredient {
  String name;
  double quantity;
  String unit;
  final double caloriesPerUnit;
  final double proteinPerUnit;
  final double carbsPerUnit;
  final double fatsPerUnit;

  _DetectedIngredient({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.caloriesPerUnit,
    required this.proteinPerUnit,
    required this.carbsPerUnit,
    required this.fatsPerUnit,
  });

  factory _DetectedIngredient.fromTotals({
    required String name,
    required double quantity,
    required String unit,
    required double calories,
    required double protein,
    required double carbs,
    required double fats,
  }) {
    final safeQuantity = quantity <= 0 ? 1.0 : quantity;
    return _DetectedIngredient(
      name: name,
      quantity: safeQuantity,
      unit: unit,
      caloriesPerUnit: calories / safeQuantity,
      proteinPerUnit: protein / safeQuantity,
      carbsPerUnit: carbs / safeQuantity,
      fatsPerUnit: fats / safeQuantity,
    );
  }

  double get calories => quantity * caloriesPerUnit;
  double get protein => quantity * proteinPerUnit;
  double get carbs => quantity * carbsPerUnit;
  double get fats => quantity * fatsPerUnit;

  SavedIngredient toSaved() {
    return SavedIngredient(
      name: name,
      quantity: quantity,
      unit: unit,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fats: fats,
    );
  }
}

class _IngredientPart {
  final String name;
  final double weightFraction;
  final double nutritionFraction;

  const _IngredientPart(this.name, this.weightFraction, this.nutritionFraction);
}

class _NutritionTotals {
  final double calories;
  final double protein;
  final double carbs;
  final double fats;

  const _NutritionTotals({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });
}
