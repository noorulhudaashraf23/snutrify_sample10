import '../nutrition/food_database.dart';

class ChatLogic {
  String getResponse(String input) {
    final text = input.toLowerCase().trim();

    if (text.isEmpty) {
      return 'Type a food item or ask for nutrition advice.';
    }

    final foodItem = findFoodItem(text);
    if (foodItem != null) {
      return '${foodItem.name}\nCalories: ${foodItem.calories} kcal\nProtein: ${foodItem.protein}g\nCarbs: ${foodItem.carbs}g\nFats: ${foodItem.fats}g\n\nAsk me about healthy swaps or portion tips.';
    }

    if (text.contains('vitamin d')) {
      return 'Good vitamin D sources include eggs, fortified milk, salmon, tuna, mushrooms exposed to sunlight, and safe sunlight exposure. Pair them with balanced meals for better consistency.';
    }

    if (text.contains('high-protein') || text.contains('high protein')) {
      return 'A high-protein day can include eggs at breakfast, chicken roll or daal chana at lunch, and chilli chicken with vegetable rice at dinner. Keep portions balanced with vegetables and water.';
    }

    if (text.contains('diet') || text.contains('nutrition')) {
      return 'For balanced nutrition, combine a protein source like eggs, daal chana, or chicken roll with vegetables, whole grains, and a lighter drink like green tea.';
    }

    if (text.contains('weight loss') || text.contains('lose weight')) {
      return 'Choose lighter options like vegetable rice, chai without sugar, boiled eggs, or a shake made with low-fat milk.';
    }

    if (text.contains('breakfast')) {
      return 'A good breakfast can include eggs, paratha, chai, and a glass of juice or green tea.';
    }

    if (text.contains('snack')) {
      return 'Healthy snack ideas include a small brownie, fruits with juice, or a handful of french fries occasionally.';
    }

    if (text.contains('drink') || text.contains('tea') || text.contains('coffee')) {
      return 'Coffee, chai, and green tea are great choices; keep sugar low and pair them with a light snack.';
    }

    return 'Ask about food like biryani, pulao, french fries, chicken roll, samosa, macaroni, daal chana, shake, juice, brownie, eggs, bread, paratha, chai, coffee, green tea, vegetable rice, fried rice, chicken manchurian or chilli chicken.';
  }
}
