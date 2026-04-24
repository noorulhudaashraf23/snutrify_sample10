import 'dart:io';
import 'package:flutter/material.dart';

import 'food_detected_screen.dart';

class EstimateWeightScreen extends StatefulWidget {
  final File imageFile;

  const EstimateWeightScreen({
    super.key,
    required this.imageFile,
  });

  @override
  State<EstimateWeightScreen> createState() => _EstimateWeightScreenState();
}

class _EstimateWeightScreenState extends State<EstimateWeightScreen> {
  static const Color brandTeal = Color(0xFF00DFA2);
  static const Color brandBlue = Color(0xFF00E5FF);

  int selectedPlate = 1;
  int weight = 347;

  final List<_PlateSize> plateSizes = const [
    _PlateSize('Small', '6–8\ninch', 0),
    _PlateSize('Medium', '9–10\ninch', 1),
    _PlateSize('Large', '11+\ninch', 2),
  ];

  void _updatePlate(int index) {
    setState(() {
      selectedPlate = index;

      if (index == 0) {
        weight = 250;
      } else if (index == 1) {
        weight = 347;
      } else {
        weight = 436;
      }
    });
  }

  void _adjustWeight(int value) {
    setState(() {
      weight += value;
      if (weight < 50) weight = 50;
    });
  }

  void _confirmAndAnalyze() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodDetectedScreen(
          imageFile: widget.imageFile,
          detectedLabel: 'Detected Food',
          confidence: selectedPlate == 2 ? 0.83 : 0.90,
          calories: weight * 1.38,
          protein: weight * 0.075,
          carbs: weight * 0.13,
          fats: weight * 0.052,
          allergyWarnings: const [],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final confidence = selectedPlate == 2 ? 83 : 90;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
          child: GestureDetector(
            onTap: _confirmAndAnalyze,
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
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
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
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 56,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const Text(
                    'Estimate Weight',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Image.file(
                        widget.imageFile,
                        width: double.infinity,
                        height: 190,
                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(height: 18),

                    _card(
                      color: const Color(0xFFEFFFF7),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _greenCircle(Icons.auto_awesome),
                              const SizedBox(width: 10),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'AI Weight Detection',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Based on plate size analysis',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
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
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Estimated\nWeight',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.black54,
                                          height: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        '$weight grams',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.check,
                                  color: brandTeal,
                                  size: 18,
                                ),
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
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.balance,
                                color: brandTeal,
                                size: 19,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Plate Size',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Help us improve accuracy by selecting your plate size',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: List.generate(plateSizes.length, (index) {
                              final p = plateSizes[index];
                              final selected = selectedPlate == index;

                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: index == 2 ? 0 : 10,
                                  ),
                                  child: GestureDetector(
                                    onTap: () => _updatePlate(index),
                                    child: Container(
                                      height: 116,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? const Color(0xFFEFFFF7)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: selected
                                              ? brandTeal
                                              : const Color(0xFFE0E0E0),
                                          width: selected ? 1.4 : 1,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: index == 0
                                                ? 36
                                                : index == 1
                                                    ? 50
                                                    : 62,
                                            height: index == 0
                                                ? 36
                                                : index == 1
                                                    ? 50
                                                    : 62,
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
                                          const SizedBox(height: 8),
                                          Text(
                                            p.title,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: selected
                                                  ? brandTeal
                                                  : Colors.black87,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            p.subtitle,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.black45,
                                              height: 1.1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Adjust Weight Manually',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'You can fine-tune the estimated weight if needed',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            height: 50,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFE0E0E0),
                              ),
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
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _adjustButton('-50g', () => _adjustWeight(-50)),
                              const SizedBox(width: 8),
                              _adjustButton('-10g', () => _adjustWeight(-10)),
                              const SizedBox(width: 8),
                              _adjustButton('+10g', () => _adjustWeight(10)),
                              const SizedBox(width: 8),
                              _adjustButton('+50g', () => _adjustWeight(50)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    _card(
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.blue,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'How It Works',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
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
                              fontSize: 12,
                              height: 1.55,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({
    required Widget child,
    Color color = Colors.white,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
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

  Widget _greenCircle(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: brandTeal,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _adjustButton(String text, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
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
              fontSize: 11,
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
  final int index;

  const _PlateSize(this.title, this.subtitle, this.index);
}