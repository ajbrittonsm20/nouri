import 'package:flutter/material.dart';
import 'package:nouri_app/api/pis.dart';
import 'package:nouri_app/api/recipe_service.dart'; // 🆕 Import Recipe Service
import 'package:nouri_app/models/meal_model.dart';
import 'package:nouri_app/models/user_model.dart';
import 'package:nouri_app/views/profile/profile_page.dart';

class FeedPostItem extends StatelessWidget {
  final DailyMeal post;
  final MealDetail mealDetail;

  const FeedPostItem({super.key, required this.post, required this.mealDetail});

  // 🆕 REPOST LOGIC
  void _repostMeal(BuildContext context) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reposting to your profile...')),
      );

      // Create a new DailyMeal object for the current user
      final repostedMeal = DailyMeal(
        id: '', // RecipeService will generate ID
        userId: APIs.user.uid, // Assign to CURRENT user (ME)
        date: DateTime.now().toIso8601String(),
        createdAt: '', 
        imageUrl: post.imageUrl, // Keep the original image
        meals: post.meals, // Keep the original meal details
      );

      // Save to DB
      await RecipeService.createMealPost(repostedMeal);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recipe reposted successfully! 🎉')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to repost: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<NouriUser?>(
      future: APIs.getUserById(post.userId),
      builder: (context, snapshot) {
        final user = snapshot.data;
        
        final String userName = user?.name ?? "Nouri Chef";
        
        String? userImage = user?.image;
        if (userImage == 'null' || userImage == null || userImage.isEmpty) {
          userImage = null; 
        }

        ImageProvider imageProvider;
        String? postImgUrl = post.imageUrl;
        if (postImgUrl != null && postImgUrl != 'null' && postImgUrl.startsWith('http')) {
          imageProvider = NetworkImage(postImgUrl);
        } else {
          imageProvider = const AssetImage('assets/images/aiMeals/meal4.png');
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: GestureDetector(
                onTap: () {
                  if (user != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProfilePage(user: user)),
                    );
                  }
                },
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFFBAA47), Color(0xFFD91A46), Color(0xFFA60F93)],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: userImage != null ? NetworkImage(userImage) : null,
                          child: userImage == null ? const Icon(Icons.person, size: 20, color: Colors.grey) : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    const Icon(Icons.more_horiz),
                  ],
                ),
              ),
            ),

            // 2. IMAGE
            Container(
              height: 350,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                image: DecorationImage(
                  image: imageProvider,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),

            // 3. ACTION BUTTONS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  // const Icon(Icons.favorite_border, size: 28),
                  // const SizedBox(width: 16),
                  // const Icon(Icons.chat_bubble_outline, size: 26),
                  // const SizedBox(width: 16),
                  // const Icon(Icons.send, size: 26),
                  const Spacer(),
                  // ⚡️ REPOST BUTTON
                  GestureDetector(
                    onTap: () => _repostMeal(context),
                    child: const Icon(Icons.sync, size: 28),
                  ),
                ],
              ),
            ),

            // 4. CAPTION
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(color: Colors.black),
                      children: [
                        TextSpan(
                          text: "$userName ",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: mealDetail.description),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "View Recipe • ${mealDetail.calories} kcal",
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}