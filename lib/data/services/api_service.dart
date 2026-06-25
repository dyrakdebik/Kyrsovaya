import 'dart:convert';
import 'package:http/http.dart' as http;

typedef MealEntry = ({String id, String name, String imageUrl});

class ApiService {
  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// Возвращает все итальянские блюда из TheMealDB одним запросом.
  Future<List<MealEntry>> fetchItalianMeals() async {
    final response = await http
        .get(Uri.parse('$_baseUrl/filter.php?a=Italian'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Сервер вернул ошибку: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'] as List<dynamic>?;
    if (meals == null) return [];

    return meals.map((e) {
      final m = e as Map<String, dynamic>;
      return (
        id: m['idMeal'] as String,
        name: (m['strMeal'] as String).toLowerCase(),
        imageUrl: m['strMealThumb'] as String,
      );
    }).toList();
  }
}
