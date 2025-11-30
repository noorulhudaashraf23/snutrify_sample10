import 'package:flutter/material.dart';

class FoodDetectedScreen extends StatelessWidget {
  const FoodDetectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF00DFA2);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Food Detected',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // MAIN SCROLL AREA
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // IMAGE + TITLE CARD
                    _DetectedMealCard(),

                    const SizedBox(height: 16),
                    const Text(
                      'Nutrition Summary',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _NutritionSummaryGrid(),

                    const SizedBox(height: 20),
                    const Text(
                      'Detected Ingredients',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const _DetectedIngredientsList(),

                    const SizedBox(height: 20),
                    const _AskAiCard(),

                    const SizedBox(height: 20),

                    // 🔒 UPGRADE CARD 1 – Edit ingredients
                    const _UpgradeCard(
                      icon: Icons.tune,
                      title: 'Create an account to edit ingredients\nand get full precision.',
                      buttonLabel: 'Create Account',
                    ),

                    const SizedBox(height: 12),

                    // 🔒 UPGRADE CARD 2 – AI chat + history
                    const _UpgradeCard(
                      icon: Icons.auto_awesome,
                      title:
                          'Want AI nutrition advice?\nCreate an account to chat with AI and save your food history.',
                      buttonLabel: 'Create Free Account',
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // BOTTOM BAR: Rescan / Got It
            _BottomActionsBar(
              onRescan: () => Navigator.pop(context),
              onGotIt: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------- WIDGETS -----------------

class _DetectedMealCard extends StatelessWidget {
  const _DetectedMealCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                child: Image.asset(
                  'lib/assets/images/onboarding_grill.jpg',
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00DFA2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Detected',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Grilled Chicken Breast',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'with mixed vegetables',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    // In full app: rename/edit meal title
                  },
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NutritionSummaryGrid extends StatelessWidget {
  const _NutritionSummaryGrid();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: const [
        _NutrientCard(
          label: 'Calories',
          value: '414 kcal',
          bgColor: Color(0xFFFFF4E0),
        ),
        _NutrientCard(
          label: 'Protein',
          value: '50.5 g',
          bgColor: Color(0xFFFFE6E9),
        ),
        _NutrientCard(
          label: 'Carbs',
          value: '15.5 g',
          bgColor: Color(0xFFFFFBE0),
        ),
        _NutrientCard(
          label: 'Fats',
          value: '15.6 g',
          bgColor: Color(0xFFE7F1FF),
        ),
      ],
    );
  }
}

class _NutrientCard extends StatelessWidget {
  final String label;
  final String value;
  final Color bgColor;

  const _NutrientCard({
    required this.label,
    required this.value,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (MediaQuery.of(context).size.width - 16 * 2 - 12) / 2,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Mock detected ingredients list
class _DetectedIngredientsList extends StatelessWidget {
  const _DetectedIngredientsList();

  @override
  Widget build(BuildContext context) {
    final items = [
      _IngredientRow(name: 'Chicken Breast', amount: '150', unit: 'g'),
      _IngredientRow(name: 'Mixed Vegetables', amount: '100', unit: 'g'),
      _IngredientRow(name: 'Olive Oil', amount: '10', unit: 'g'),
      _IngredientRow(name: 'Garlic', amount: '5', unit: 'g'),
      _IngredientRow(name: 'Herbs & Spices', amount: '2', unit: 'g'),
    ];

    return Column(
      children: items
          .map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: row,
            ),
          )
          .toList(),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  final String name;
  final String amount;
  final String unit;

  const _IngredientRow({
    required this.name,
    required this.amount,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6FA),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.keyboard_arrow_down, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    amount,
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FA),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                Text(
                  unit,
                  style: const TextStyle(fontSize: 13),
                ),
                const Icon(Icons.keyboard_arrow_down, size: 18),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.delete_outline,
              size: 18,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }
}

// Ask AI Card
class _AskAiCard extends StatelessWidget {
  const _AskAiCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE7FFF5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.auto_awesome, color: Color(0xFF00DFA2), size: 20),
              SizedBox(width: 8),
              Text(
                'Ask Snutrify AI',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Ask anything about this meal…',
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _QuickQuestionChip('Is this healthy?'),
              _QuickQuestionChip('How to make it low-calorie?'),
              _QuickQuestionChip('Give alternatives'),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Type your question…',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF00DFA2),
                  ),
                  child: const Icon(
                    Icons.send_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _QuickQuestionChip extends StatelessWidget {
  final String label;
  const _QuickQuestionChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE0F2EC)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }
}

// Upgrade cards (those circled in your screenshot)
class _UpgradeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String buttonLabel;

  const _UpgradeCard({
    required this.icon,
    required this.title,
    required this.buttonLabel,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF00DFA2);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFFE7FFF5), Color(0xFFF5FFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: primary.withOpacity(0.12),
            child: Icon(icon, color: primary, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // In full app: navigate to Register / Pricing
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
                backgroundColor: primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text(
                buttonLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Bottom fixed bar
class _BottomActionsBar extends StatelessWidget {
  final VoidCallback onRescan;
  final VoidCallback onGotIt;

  const _BottomActionsBar({
    required this.onRescan,
    required this.onGotIt,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF00DFA2);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onRescan,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text('Rescan'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: onGotIt,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'Got It',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
