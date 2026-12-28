import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal_summary.dart';
import '../models/meal_detail.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories.php'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List list = data['categories'] ?? [];
      return list.map((json) => Category.fromJson(json)).toList();
    }
    throw Exception('Грешка при вчитување на категориите');
  }

  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/filter.php?c=${Uri.encodeComponent(category)}'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List list = data['meals'] ?? [];
      return list.map((json) => MealSummary.fromJson(json)).toList();
    }
    throw Exception('Грешка при вчитување на јадењата');
  }

  Future<List<MealSummary>> searchMealsInCategory(
    String query,
    String category,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/search.php?s=${Uri.encodeComponent(query)}'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List? list = data['meals'];
      if (list == null) return [];
      return list
          .map((json) => MealSummary.fromJson(json))
          .where((meal) =>
              meal.category == null ||
              meal.category!.toLowerCase() == category.toLowerCase())
          .toList();
    }
    throw Exception('Грешка при пребарување');
  }

  Future<MealDetail> fetchMealDetail(String id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/lookup.php?i=${Uri.encodeComponent(id)}'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List list = data['meals'] ?? [];
      if (list.isNotEmpty) {
        return MealDetail.fromJson(list.first);
      }
    }
    throw Exception('Рецептот не е пронајден');
  }

  Future<MealDetail> fetchRandomMeal() async {
    final response = await http.get(Uri.parse('$_baseUrl/random.php'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List list = data['meals'] ?? [];
      if (list.isNotEmpty) {
        return MealDetail.fromJson(list.first);
      }
    }
    throw Exception('Грешка при вчитување на рандом рецепт');
  }
}
