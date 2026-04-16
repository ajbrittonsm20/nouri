import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal_model.dart'; // Import your DailyMeal model
import 'pis.dart'; // Import your main APIs class to access 'user' and 'firestore'

class MealAPIs {
  
  // Reference to the collection
  static CollectionReference get _mealsCollection => 
      APIs.firestore.collection('daily_meals');

  // ===========================================================================
  // CREATE / UPDATE
  // ===========================================================================

  /// Create or Overwrite a meal plan for a specific date.
  /// We use the ID from the model if it exists, otherwise we create a new doc.
  static Future<void> saveDailyMeal(DailyMeal dailyMeal) async {
    try {
      final docRef = _mealsCollection.doc(dailyMeal.id.isNotEmpty ? dailyMeal.id : null);
      
      // If the model didn't have an ID (new creation), update it with the new Ref ID
      final mealToSave = DailyMeal(
        id: docRef.id,
        userId: APIs.user.uid, // Ensure current user ID is attached
        date: dailyMeal.date,
        meals: dailyMeal.meals,
        createdAt: DateTime.now().toString(),
      );

      await docRef.set(mealToSave.toJson());
      log('Meal Plan Saved: ${dailyMeal.date}');
    } catch (e) {
      log('Error saving meal: $e');
      rethrow;
    }
  }

  // ===========================================================================
  // READ (GET)
  // ===========================================================================

  /// Get a meal plan for a SPECIFIC DATE for the current user.
  /// Returns null if no plan exists for that day.
  static Future<DailyMeal?> getDailyMealByDate(String date) async {
    try {
      final querySnapshot = await _mealsCollection
          .where('user_id', isEqualTo: APIs.user.uid)
          .where('date', isEqualTo: date)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return DailyMeal.fromJson(querySnapshot.docs.first.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      log('Error getting daily meal: $e');
      return null;
    }
  }

  /// Get meal plans for a DATE RANGE (e.g., Weekly view).
  /// Expects format "YYYY-MM-DD".
  static Stream<List<DailyMeal>> getWeeklyMeals(String startDate, String endDate) {
    // NOTE: Firestore requires a composite index for queries with multiple fields
    // (user_id + date). Check your debug console for a link to create it automatically.
    
    return _mealsCollection
        .where('user_id', isEqualTo: APIs.user.uid)
        .where('date', isGreaterThanOrEqualTo: startDate)
        .where('date', isLessThanOrEqualTo: endDate)
        .orderBy('date') // Sort by date
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return DailyMeal.fromJson(doc.data() as Map<String, dynamic>);
          }).toList();
        });
  }
  
  /// Get ALL meals for a specific user (e.g. viewing a friend's profile)
  static Stream<List<DailyMeal>> getMealsForUser(String targetUserId) {
    return _mealsCollection
        .where('user_id', isEqualTo: targetUserId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return DailyMeal.fromJson(doc.data() as Map<String, dynamic>);
          }).toList();
        });
  }

  // ===========================================================================
  // DELETE
  // ===========================================================================

  static Future<void> deleteDailyMeal(String mealId) async {
    try {
      await _mealsCollection.doc(mealId).delete();
      log('Meal Plan Deleted: $mealId');
    } catch (e) {
      log('Error deleting meal: $e');
    }
  }
}