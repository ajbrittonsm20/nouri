// meal_model.dart

/// Represents a single ingredient item within a meal.
class Ingredient {
  final String name;
  final String quantity;

  Ingredient({
    required this.name,
    required this.quantity,
  });

  // Convert to JSON (for saving to Firestore)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
    };
  }

  // Create from JSON (for reading from Firestore)
  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? '',
    );
  }
}

/// Represents the full details for a single meal (e.g., Breakfast, Lunch).
class MealDetail {
  final String title;
  final String description;
  final String recipe;
  final List<Ingredient> ingredients;
  final int durationMinutes;
  final int calories;
  final int carbsG;
  final int proteinG;

  MealDetail({
    required this.title,
    required this.description,
    required this.recipe,
    required this.ingredients,
    required this.durationMinutes,
    required this.calories,
    required this.carbsG,
    required this.proteinG,
  });

  // Convert to JSON (for saving to Firestore)
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'recipe': recipe,
      // Map the list of Ingredient objects to a list of JSON maps
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
      'duration_minutes': durationMinutes,
      'calories': calories,
      'carbs_g': carbsG,
      'protein_g': proteinG,
    };
  }

  // Create from JSON (for reading from Firestore)
  factory MealDetail.fromJson(Map<String, dynamic> json) {
    // Safely map the JSON list to a list of Ingredient objects
    final ingredientsList = (json['ingredients'] as List<dynamic>?)
        ?.map((i) => Ingredient.fromJson(i as Map<String, dynamic>))
        .toList() ?? [];

    return MealDetail(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      recipe: json['recipe'] ?? '',
      ingredients: ingredientsList,
      // Use the null-aware operator and cast to int safely
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 0,
      calories: (json['calories'] as num?)?.toInt() ?? 0,
      carbsG: (json['carbs_g'] as num?)?.toInt() ?? 0,
      proteinG: (json['protein_g'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Represents the full meal plan for a single day.
class DailyMeal {
  final String id; // Unique ID for Firestore document
  final String userId; // ID of the user who owns this meal plan
  final String date;
  final String? imageUrl;
  // Map<String, MealDetail> where key is "Breakfast", "Lunch", etc.
  final Map<String, MealDetail> meals;
  final String createdAt;

  DailyMeal({
    required this.id,
    required this.userId,
    this.imageUrl,
    required this.date,
    required this.meals,
    required this.createdAt,
  });

  // Convert to JSON (for saving to Firestore)
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    if (imageUrl != null) {
      data['image_url'] = imageUrl;
    }
    data['date'] = date;
    data['created_at'] = createdAt;
    // Map the MealDetail objects to JSON maps
    data['meals'] = meals.map((key, value) => MapEntry(key, value.toJson()));
    return data;
  }

  // Create from JSON (for reading from Firestore)
  factory DailyMeal.fromJson(Map<String, dynamic> json) {
    final mealsMap = <String, MealDetail>{};
    final jsonMeals = json['meals'] as Map<String, dynamic>?;

    if (jsonMeals != null) {
      jsonMeals.forEach((key, value) {
        // Create MealDetail objects from the nested map value
        mealsMap[key] = MealDetail.fromJson(value as Map<String, dynamic>);
      });
    }

    return DailyMeal(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      date: json['date'] ?? '',
      createdAt: json['created_at'] ?? '',
      imageUrl: json['image_url'] as String?,
      meals: mealsMap,
    );
  }
}