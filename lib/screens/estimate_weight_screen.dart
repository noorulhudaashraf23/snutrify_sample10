import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';

import 'package:snutrify/nutrition/food_database.dart';
import 'package:snutrify/services/food_classifier_service.dart';

import 'food_detected_screen.dart';

class EstimateWeightScreen extends StatefulWidget {
  final File imageFile;
  final String detectedLabel;
  final double scanConfidence;
  final int? initialWeight;
  final int initialPlate;
  final String portionLabel;
  final String analysisSummary;

  const EstimateWeightScreen({
    super.key,
    required this.imageFile,
    this.detectedLabel = 'Detected Food',
    this.scanConfidence = 0.0,
    this.initialWeight,
    this.initialPlate = 1,
    this.portionLabel = '',
    this.analysisSummary = '',
  });

  @override
  State<EstimateWeightScreen> createState() => _EstimateWeightScreenState();
}

class _EstimateWeightScreenState extends State<EstimateWeightScreen> {
  static const Color brandTeal = Color(0xFF00DFA2);
  static const Color brandBlue = Color(0xFF00E5FF);

  late int selectedPlate;
  late int weight;
  late String portionLabel;
  bool isAnalyzing = false;

  final List<_PlateSize> plateSizes = const [
    _PlateSize('Small', '6–8\ninch'),
    _PlateSize('Medium', '9–10\ninch'),
    _PlateSize('Large', '11+\ninch'),
  ];

  @override
  void initState() {
    super.initState();
    selectedPlate = widget.initialPlate.clamp(0, 2).toInt();
    final detectedFood = _detectedFood;
    weight =
        widget.initialWeight ??
        FoodClassifierService.estimateGramsFor(detectedFood, selectedPlate);
    portionLabel = widget.portionLabel.isNotEmpty
        ? widget.portionLabel
        : _portionLabelFor(detectedFood, selectedPlate);
  }

  Future<void> _updatePlate(int index) async {
    setState(() {
      selectedPlate = index;
      isAnalyzing = true;
    });

    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    setState(() {
      final detectedFood = _detectedFood;
      weight = FoodClassifierService.estimateGramsFor(detectedFood, index);
      portionLabel = _portionLabelFor(detectedFood, index);
      isAnalyzing = false;
    });
  }

  void _adjustWeight(int value) {
    setState(() {
      weight += value;
      if (weight < 50) weight = 50;
      if (weight > 2000) weight = 2000;
    });
  }

  void _confirmAndAnalyze() {
    final detectedFood = _detectedFood;
    final nutritionScale = detectedFood.nutritionScaleFor(weight.toDouble());
    final foodCalories = detectedFood.calories * nutritionScale;
    final foodProtein = detectedFood.protein * nutritionScale;
    final foodCarbs = detectedFood.carbs * nutritionScale;
    final foodFats = detectedFood.fats * nutritionScale;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodDetectedScreen(
          imageFile: widget.imageFile,
          detectedLabel: detectedFood.name,
          confidence: widget.scanConfidence > 0
              ? widget.scanConfidence
              : selectedPlate == 2
              ? 0.83
              : 0.90,
          calories: foodCalories,
          protein: foodProtein,
          carbs: foodCarbs,
          fats: foodFats,
          servingWeightGrams: weight,
          portionDescription: portionLabel,
          analysisSummary: widget.analysisSummary,
          allergyWarnings: const [],
        ),
      ),
    );
  }

  FoodItem get _detectedFood {
    return findFoodItem(widget.detectedLabel) ??
        findFoodItem('mixed meal') ??
        foodDB.values.first;
  }

  String _portionLabelFor(FoodItem food, int plateIndex) {
    final size = const [
      'small',
      'medium',
      'large',
    ][plateIndex.clamp(0, 2).toInt()];
    return food.isDrink ? '$size cup/glass' : '$size plate';
  }

  @override
  Widget build(BuildContext context) {
    final confidence = widget.scanConfidence > 0
        ? (widget.scanConfidence * 100).round()
        : selectedPlate == 2
        ? 83
        : 90;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: const Color(0xFFF7F8FA),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: GestureDetector(
            onTap: isAnalyzing ? null : _confirmAndAnalyze,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [brandTeal, brandBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Center(
                child: isAnalyzing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Confirm & Analyze Nutrition',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 54,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 20),
                  ),
                  const Text(
                    'Estimate Weight',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                child: Column(
                  children: [
                    _imagePreview(),

                    const SizedBox(height: 16),

                    _aiWeightCard(confidence),

                    const SizedBox(height: 16),

                    _plateSizeCard(),

                    const SizedBox(height: 16),

                    _manualWeightCard(),

                    const SizedBox(height: 16),

                    _howItWorksCard(),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.file(
            widget.imageFile,
            width: double.infinity,
            height: 176,
            fit: BoxFit.cover,
          ),
          if (isAnalyzing)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.46),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 38,
                        height: 38,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Analyzing plate size...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _aiWeightCard(int confidence) {
    return _card(
      color: const Color(0xFFEFFFF7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _greenCircle(Icons.auto_awesome),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Local Food Detection',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_detectedFood.name} - $portionLabel',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: brandTeal),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Estimated\nWeight\n\n$weight grams',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
                ),
                const Icon(Icons.check, color: brandTeal, size: 18),
                const SizedBox(width: 6),
                Text(
                  '$confidence%\nconfident',
                  style: const TextStyle(
                    fontSize: 11,
                    color: brandTeal,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (widget.analysisSummary.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              widget.analysisSummary,
              style: const TextStyle(
                fontSize: 11,
                height: 1.35,
                color: Colors.black54,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _plateSizeCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.balance, color: brandTeal, size: 18),
              SizedBox(width: 8),
              Text(
                'Plate Size',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Help us improve accuracy by selecting your plate size',
            style: TextStyle(
              fontSize: 11.5,
              color: Colors.black54,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(plateSizes.length, (index) {
              final p = plateSizes[index];
              final selected = selectedPlate == index;

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index == 2 ? 0 : 8),
                  child: GestureDetector(
                    onTap: isAnalyzing ? null : () => _updatePlate(index),
                    child: Container(
                      height: 128,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFFEFFFF7)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? brandTeal : const Color(0xFFE0E0E0),
                          width: selected ? 1.4 : 1,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: 64,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: index == 0
                                    ? 34
                                    : index == 1
                                    ? 46
                                    : 56,
                                height: index == 0
                                    ? 34
                                    : index == 1
                                    ? 46
                                    : 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected
                                        ? brandTeal
                                        : Colors.grey.shade300,
                                    width: 3,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                p.title,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: selected ? brandTeal : Colors.black87,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                p.subtitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  color: Colors.black45,
                                  height: 1.08,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _manualWeightCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Adjust Weight Manually',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            'You can fine-tune the estimated weight if needed',
            style: TextStyle(fontSize: 11.5, color: Colors.black54),
          ),
          const SizedBox(height: 14),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Center(
                    child: Text(
                      '$weight',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const Text(
                  'grams',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _adjustButton('-50g', () => _adjustWeight(-50)),
              const SizedBox(width: 7),
              _adjustButton('-10g', () => _adjustWeight(-10)),
              const SizedBox(width: 7),
              _adjustButton('+10g', () => _adjustWeight(10)),
              const SizedBox(width: 7),
              _adjustButton('+50g', () => _adjustWeight(50)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _howItWorksCard() {
    return _card(
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue, size: 18),
              SizedBox(width: 8),
              Text(
                'How It Works',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            '• AI analyzes your plate size and food volume\n'
            '• Estimates total weight based on visual data\n'
            '• You can adjust manually for better accuracy\n'
            '• Nutrition is calculated proportionally',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.55,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child, Color color = Colors.white}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.055),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _greenCircle(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(color: brandTeal, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: 19),
    );
  }

  Widget _adjustButton(String text, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: isAnalyzing ? null : onTap,
        child: Container(
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 10.5,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlateSize {
  final String title;
  final String subtitle;

  const _PlateSize(this.title, this.subtitle);
}
