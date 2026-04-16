import 'package:flutter/material.dart';
import 'package:nouri_app/api/recipe_service.dart'; // ⚠️ Ensure this path is correct
import 'package:nouri_app/models/meal_model.dart'; // ⚠️ Ensure this path is correct
// ⚡️ NEW IMPORT: Required for opening external URLs (like Google Maps)
import 'package:url_launcher/url_launcher.dart'; 

class MealDetailsBottomSheet extends StatelessWidget {
  final String title;
  final String description;
  final Map<String, dynamic> mealData; // To hold calories, time, macros, recipe, ingredients
  final Widget imageWidget; // We pass the rendered image from the card directly
  final String? postImageUrl;
  const MealDetailsBottomSheet({
    super.key,
    required this.title,
    required this.description,
    required this.mealData,
    required this.imageWidget,
    this.postImageUrl,
  });

  // 🆕 Function to handle Reposting
  void _handleRepost(BuildContext context) async {
    // 1. Create a MealDetail object from the passed data
    final MealDetail mealDetail = MealDetail.fromJson(mealData);

    // 2. Wrap it in a DailyMeal structure for the RecipeService
    final DailyMeal newPost = DailyMeal(
      id: '', // Will be set by the service
      userId: '', // Will be set by the service
      date: DateTime.now().toIso8601String(),
      createdAt: '', // Will be set by the service
      meals: {
        'Post': mealDetail,
      }, // Use a generic key like 'Post' for a single recipe entry
      imageUrl: postImageUrl,
    );

    // 3. Call the Repost (Create) API
    try {
      // Show loading indicator or snackbar before calling the API
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Posting meal to your recipes...')),
      );

      await RecipeService.createMealPost(newPost);

      // Dismiss the bottom sheet and show success
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal reposted successfully! 🎉')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to repost meal: $e')));
    }
  }

  // ⚡️ NEW FUNCTION: Launches Google Maps for nearby stores
Future<void> _launchMapsForStores() async {
  final Uri uri = Uri.parse("geo:0,0?q=grocery store near me");

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    print("❌ Cannot open Google Maps app. Trying fallback...");
    
    final Uri mapsApp = Uri.parse(
      "comgooglemaps://?q=grocery+store+near+me"
    );

    if (await canLaunchUrl(mapsApp)) {
      await launchUrl(mapsApp, mode: LaunchMode.externalApplication);
    } else {
      print("❌ Google Maps app also not reachable.");
    }
  }
}

  @override
  Widget build(BuildContext context) {
    // safe parsing of data
    final time = mealData['duration_minutes'] ?? 15;
    final cals = mealData['calories'] ?? 0;
    final protein = mealData['protein_g'] ?? 0;
    final carbs = mealData['carbs_g'] ?? 0;
    
    // ⚡️ Get Recipe and Ingredients
    final String recipe = mealData['recipe'] ?? "No recipe instructions provided.";
    final List<dynamic> ingredients = mealData['ingredients'] ?? [];


    // Use a color constant if available, otherwise use your green color
    const Color primaryColor = Color(0xFF1E683B);
    const Color orangeColor = Color(0xFFEA7122); // Assuming orange for secondary action

    return Container(
      height: MediaQuery.of(context).size.height * 0.85, // Takes 85% of screen
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // --- Header (Title & Close Button) ---
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.grey[200],
                    shape: const CircleBorder(),
                  ),
                ),
              ],
            ),
          ),

          // ⚡️ MODIFIED: Scrollable Content with Recipe and Ingredients
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // Align text left
                  children: [
                    // --- Large Image ---
                    Container(
                      height: 220,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child:
                            imageWidget, // Display the image passed from parent
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Stats Row (Time, Cals, Macros) ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          Icons.bakery_dining_outlined,
                          "Meal",
                          primaryColor,
                        ), // Placeholder for type
                        _buildStatItem(
                          Icons.timer_outlined,
                          "$time min",
                          primaryColor,
                        ),
                        _buildStatItem(
                          Icons.local_fire_department_outlined,
                          "$cals kcal",
                          primaryColor,
                        ),
                        _buildStatItem(
                          Icons.fitness_center_outlined,
                          "${protein}g protein",
                          primaryColor,
                        ),
                        _buildStatItem(
                          Icons.grain_outlined,
                          "${carbs}g carb",
                          primaryColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // --- Description (Centered) ---
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // --- Ingredients Section ---
                    const Text(
                      "Ingredients",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    // Display ingredients in a list
                    if (ingredients.isNotEmpty)
                      ...ingredients.map((item) {
                        final name = item['name'] ?? 'Ingredient';
                        final quantity = item['quantity'] ?? 'Amount';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.circle, size: 8, color: primaryColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  "${name[0].toUpperCase()}${name.substring(1)} (${quantity})",
                                  style: TextStyle(fontSize: 15, color: Colors.grey[800]),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList()
                    else
                      const Text("No ingredients listed.", style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                      
                    const SizedBox(height: 30),

                    // --- Recipe Section ---
                    const Text(
                      "Recipe Instructions",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    // Display recipe instructions
                    Text(
                      recipe,
                      style: TextStyle(fontSize: 15, color: Colors.grey[800], height: 1.5),
                    ),
                    
                    const SizedBox(height: 30), // Spacing before new Maps section

                    // ⚡️ NEW SECTION: FIND INGREDIENTS NEARBY (Maps Integration)
                    Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[300]!)
                        ),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                const Text(
                                    "Need Ingredients?",
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                    ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                    "Find nearby grocery or department stores to pick up everything you need for this meal.",
                                    style: TextStyle(fontSize: 14, color: Colors.grey),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                    onPressed: _launchMapsForStores,
                                    icon: const Icon(Icons.pin_drop, color: Colors.white),
                                    label: const Text(
                                        "Show Stores on Map",
                                        style: TextStyle(color: Colors.white, fontSize: 16),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: orangeColor,
                                        minimumSize: const Size(double.infinity, 45),
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                        ),
                                    ),
                                ),
                            ],
                        ),
                    ),
                    // -------------------------------------------------------------
                    
                    const SizedBox(height: 50), // Extra space above the fixed button bar
                  ],
                ),
              ),
            ),
          ),

          // --- Bottom Action Buttons (Remove, Swap, Repost) ---
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  Icons.delete_outline,
                  "Remove",
                  false,
                  primaryColor,
                  () {
                    // TODO: Implement Remove logic
                  },
                ),
                _buildActionButton(
                  Icons.swap_horiz,
                  "Swap",
                  true,
                  orangeColor, // Use the separate orange color
                  () {
                    // TODO: Implement Swap logic
                  },
                ),
                // 🆕 REPOST BUTTON
                _buildActionButton(
                  Icons.send_time_extension,
                  "Repost",
                  false,
                  primaryColor,
                  () {
                    _handleRepost(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  // 🛠 MODIFIED: Added VoidCallback for onTap handler
  Widget _buildActionButton(
    IconData icon,
    String label,
    bool isPrimary,
    Color primaryColor,
    VoidCallback onTap,
  ) {
    // Determine the color for the icon/text based on the primary flag,
    // using the provided primaryColor only for the non-primary state (i.e., when isPrimary is false).
    final Color iconTextColor = isPrimary ? Colors.white : primaryColor;
    final Color backgroundColor = isPrimary ? const Color(0xFFEA7122) : Colors.white; // Use specific orange for the 'Swap' background

    return InkWell(
      // Use InkWell for better tapping visual feedback
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: backgroundColor,
              border: isPrimary ? null : Border.all(color: Colors.grey[300]!),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: iconTextColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.blueGrey[800],
            ),
          ),
        ],
      ),
    );
  }
}