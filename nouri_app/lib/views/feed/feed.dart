import 'package:flutter/material.dart';
import 'package:nouri_app/api/pis.dart';
import 'package:nouri_app/api/recipe_service.dart'; // 🆕 Import RecipeService
import 'package:nouri_app/models/meal_model.dart';
import 'package:nouri_app/models/user_model.dart';
import 'package:nouri_app/views/profile/profile_page.dart';
import 'package:nouri_app/constants/color_manager.dart';
import 'feedpost.dart'; // Ensure this import is correct

class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Nouri Feed",
          style: TextStyle(
              color: Colors.black, fontFamily: 'Billabong', fontSize: 32),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              showSearch(context: context, delegate: UserSearchDelegate());
            },
          ),
        ],
      ),
      // ⚡️ FIX: Use RecipeService.getFeedRecipes() to fetch followed users' posts
      body: StreamBuilder<List<DailyMeal>>(
        stream: RecipeService.getFeedRecipes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
             return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 60, color: Colors.grey),
                  SizedBox(height: 10),
                  Text("Follow users to see their recipes here!",
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          final posts = snapshot.data!;

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              // Safely get the first meal details
              final mealDetail = post.meals.values.isNotEmpty 
                  ? post.meals.values.first 
                  : null;

              if (mealDetail == null) return const SizedBox.shrink();

              return FeedPostItem(post: post, mealDetail: mealDetail);
            },
          );
        },
      ),
    );
  }
}

class UserSearchDelegate extends SearchDelegate {
  @override
  String get searchFieldLabel => 'Search users...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _searchUserList();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(
        child: Text("Type a name to find chefs!",
            style: TextStyle(color: Colors.grey)),
      );
    }
    return _searchUserList();
  }

  Widget _searchUserList() {
    return StreamBuilder(
      stream: APIs.firestore
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: '${query}z')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No users found."));
        }

        final users = snapshot.data!.docs.map((doc) {
          return NouriUser.fromJson(doc.data());
        }).toList();

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            if (user.id == APIs.user.uid) return const SizedBox.shrink();

            String? displayImage = user.image;
            if (displayImage == 'null' || displayImage.isEmpty) {
              displayImage = null;
            }

            return ListTile(
              leading: CircleAvatar(
                backgroundColor: ColorManager.primaryColor.withOpacity(0.1),
                backgroundImage: displayImage != null 
                    ? NetworkImage(displayImage) 
                    : null,
                child: displayImage == null
                    ? const Icon(Icons.person, color: ColorManager.primaryColor)
                    : null,
              ),
              title: Text(user.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(user.email),
              onTap: () {
                close(context, null);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfilePage(user: user),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}