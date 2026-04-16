import 'package:flutter/material.dart';
import 'package:nouri_app/api/recipe_service.dart';
import 'package:nouri_app/models/meal_model.dart';
import 'package:nouri_app/widgets/tiles.dart';

class UserRecipesGrid extends StatelessWidget {
  final String userId;
  final bool isMyProfile;

  const UserRecipesGrid({
    super.key,
    required this.userId,
    required this.isMyProfile,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DailyMeal>>(
      stream: RecipeService.getAllUserRecipes(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final recipes = snapshot.data ?? [];

        if (recipes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/nouri_illustration4.png',
                    height: 150),
                const SizedBox(height: 15),
                Text(
                  isMyProfile
                      ? "You haven't created any recipes yet."
                      : "This user hasn't posted any recipes.",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }

        // --- UPDATED GRID VIEW ---
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recipes.length,
          padding: const EdgeInsets.all(10), // Add some padding around the grid
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12.0,
            mainAxisSpacing: 12.0,
            // 0.85 makes the tile slightly taller than it is wide (image + text)
            // Adjust this number up (e.g., 0.9) to make it shorter, or down (e.g., 0.75) to make it taller
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, index) {
            final post = recipes[index];
            final mealEntry = post.meals.entries.first;
            final MealDetail mealDetail = mealEntry.value;
            final mealName = mealEntry.value.title;
            final mealImage = post.imageUrl;
            final isNetwork = mealImage != null && mealImage.startsWith('http');
            final finalImageUrl =
                mealImage ?? 'assets/images/aiMeals/meal4.png';

            final Widget imageWidget = isNetwork
                ? Image.network(finalImageUrl, fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                        child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null));
                  })
                : Image.asset(finalImageUrl, fit: BoxFit.cover);
            return RecipeTile(
              mealName: mealName,
              imageUrl: mealImage,
              mealData: mealDetail.toJson(),
              imageWidget: imageWidget,
            );
          },
        );
      },
    );
  }
}

// --- UPDATED RECIPE TILE ---
