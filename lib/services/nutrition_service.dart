import 'dart:convert';
import 'package:http/http.dart' as http;

class NutritionData {
  final String foodName;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;

  NutritionData({
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });
}

class NutritionService {
  static const String _appId = 'YOUR_NUTRITIONIX_APP_ID';
  static const String _apiKey = 'YOUR_NUTRITIONIX_API_KEY';

  Future<NutritionData?> fetchNutrition(String query) async {
    try {
      final uri = Uri.parse(
        'https://trackapi.nutritionix.com/v2/natural/nutrients',
      );

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'x-app-id': _appId,
          'x-app-key': _apiKey,
        },
        body: jsonEncode({
          'query': query,
        }),
      );

      if (response.statusCode != 200) {
        return null;
      }

      final data = jsonDecode(response.body);
      final foods = data['foods'] as List?;

      if (foods == null || foods.isEmpty) {
        return null;
      }

      final food = foods.first;

      return NutritionData(
        foodName: (food['food_name'] ?? query).toString(),
        calories: (food['nf_calories'] ?? 0).toDouble(),
        protein: (food['nf_protein'] ?? 0).toDouble(),
        carbs: (food['nf_total_carbohydrate'] ?? 0).toDouble(),
        fats: (food['nf_total_fat'] ?? 0).toDouble(),
      );
    } catch (e) {
      return null;
    }
  }
}