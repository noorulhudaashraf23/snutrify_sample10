import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.0.2.2:5000/api";
  // 🔥 For Android Emulator use 10.0.2.2
  // For real device → use your PC IP (e.g. 192.168.1.5)

  // 🟢 1. INGREDIENTS API
  static Future<List<dynamic>> getIngredients(String dish) async {
    final response = await http.post(
      Uri.parse("$baseUrl/ingredients"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"dish": dish}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to get ingredients");
    }
  }

  // 🟢 2. NUTRITION API
  static Future<Map<String, dynamic>> getNutrition(
    List<String> ingredients,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/nutrition"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"ingredients": ingredients}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to get nutrition");
    }
  }

  // 🟢 3. ALLERGEN API
  static Future<String> checkAllergens(
    List<String> ingredients,
    List<String> allergies,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/allergens"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"ingredients": ingredients, "allergies": allergies}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["message"];
    } else {
      throw Exception("Failed to check allergens");
    }
  }
}
