import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/meal_model.dart'; // Import your DailyMeal model
import 'pis.dart'; // Import your main APIs class to access 'user' and 'firestore'

class RecipeService {
  // Collection reference for all user recipe posts
  static final CollectionReference _recipeCollection = 
      APIs.firestore.collection('user_recipes');

  // =========================================================================
  // C R E A T E
  // =========================================================================

  /// Creates a new DailyMeal post for the current user.
  static Future<void> createMealPost(DailyMeal meal) async {
    final time = DateTime.now().millisecondsSinceEpoch.toString();
    final newDocId = _recipeCollection.doc().id; // Generate a unique ID

    final newMeal = DailyMeal(
      id: newDocId,
      userId: APIs.user.uid,
      imageUrl: meal.imageUrl,
      date: meal.date, 
      meals: meal.meals,
      createdAt: time,
    );

    log('Creating meal post with ID: $newDocId');
    await _recipeCollection.doc(newDocId).set(newMeal.toJson());
    
    // Increment the user's recipesCount
    await APIs.firestore.collection('users').doc(APIs.user.uid).update({
      'recipes_count': FieldValue.increment(1),
    });
  }

  // =========================================================================
  // R E A D (Streams for UI)
  // =========================================================================

  /// Reads all meal posts created by a specific user.
  static Stream<List<DailyMeal>> getAllUserRecipes(String userId) {
    return _recipeCollection
        .where('user_id', isEqualTo: userId)
        .orderBy('created_at', descending: true) 
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return DailyMeal.fromJson(data);
          }).toList();
        });
  }

  /// 🆕 NEW: Reads recipes ONLY from users I am following (The Feed).
  static Stream<List<DailyMeal>> getFeedRecipes() async* {
    final myId = APIs.user.uid;

    // 1. Listen to the list of users I follow
    var followingStream = APIs.firestore
        .collection('users')
        .doc(myId)
        .collection('following')
        .snapshots();

    // 2. When the following list changes, update the recipe query
    await for (var snapshot in followingStream) {
      List<String> followingIds = snapshot.docs.map((doc) => doc.id).toList();

      // Handle case where user follows no one
      if (followingIds.isEmpty) {
        yield []; 
        continue;
      }

      // ⚠️ Firestore Limitation: 'whereIn' supports max 10 values.
      // We take the first 10 to prevent crashes.
      List<String> safeIds = followingIds.take(10).toList();

      // 3. Query recipes where user_id is in the following list
      yield* _recipeCollection
          .where('user_id', whereIn: safeIds)
          .orderBy('created_at', descending: true)
          .snapshots()
          .map((recipeSnap) {
            return recipeSnap.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return DailyMeal.fromJson(data);
            }).toList();
          });
    }
  }

  // =========================================================================
  // U P D A T E
  // =========================================================================

  /// Updates an existing DailyMeal post.
  static Future<void> updateMealPost(DailyMeal meal) async {
    log('Updating meal post with ID: ${meal.id}');
    if (meal.userId != APIs.user.uid) {
      log('Error: User does not own this meal post.');
      return;
    }
    await _recipeCollection.doc(meal.id).update(meal.toJson());
  }

  // =========================================================================
  // D E L E T E
  // =========================================================================

  /// Deletes a specific DailyMeal post.
  static Future<void> deleteMealPost(String mealId, String userId) async {
    log('Deleting meal post with ID: $mealId');

    await _recipeCollection.doc(mealId).delete();

    if (userId == APIs.user.uid) {
      await APIs.firestore.collection('users').doc(APIs.user.uid).update({
        'recipes_count': FieldValue.increment(-1),
      });
    }
  }
}