class AllergyService {
  static final Map<String, List<String>> allergenMap = {
    'peanut': ['peanut', 'groundnut', 'peanut butter'],
    'milk': ['milk', 'cheese', 'butter', 'cream', 'whey', 'yogurt'],
    'egg': ['egg', 'mayonnaise'],
    'soy': ['soy', 'soybean', 'tofu', 'soy sauce'],
    'wheat': ['wheat', 'bread', 'flour', 'pasta', 'noodles'],
    'shellfish': ['shrimp', 'prawn', 'crab', 'lobster'],
    'fish': ['fish', 'salmon', 'tuna'],
    'sesame': ['sesame', 'tahini'],
    'tree nut': ['almond', 'cashew', 'walnut', 'pistachio'],
  };

  List<String> detectMatches({
    required String foodText,
    required List<String> userAllergies,
  }) {
    final lowerFood = foodText.toLowerCase();
    final matches = <String>[];

    for (final allergy in userAllergies) {
      final allergyKey = allergy.toLowerCase().trim();
      final variants = allergenMap[allergyKey] ?? [allergyKey];

      final found = variants.any((item) => lowerFood.contains(item));
      if (found) {
        matches.add(allergy);
      }
    }

    return matches;
  }
}