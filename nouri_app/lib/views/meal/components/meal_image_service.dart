import 'dart:convert';
import 'package:http/http.dart' as http;

class MealImageService {
  static final Map<String, String> _cache = {};

  static const String _unsplashAccessKey = "u071fJLSpWGiIBq4jCabwQwjzInM5VQAtWL7sCJe7No";

  /// Fetch meal image by searching Unsplash
  static Future<String?> fetchMealImage(String mealName) async {
    // Return from cache
    if (_cache.containsKey(mealName)) return _cache[mealName];

    try {
      final url = Uri.parse(
        "https://api.unsplash.com/search/photos?page=1&query=${Uri.encodeComponent(mealName)}&client_id=$_unsplashAccessKey",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["results"] != null && data["results"].isNotEmpty) {
          final imageUrl = data["results"][0]["urls"]["small"];
          _cache[mealName] = imageUrl;
          return imageUrl;
        }
      }
    } catch (e) {
      print("❌ Unsplash Error for $mealName: $e");
    }

    return null;
  }
}
