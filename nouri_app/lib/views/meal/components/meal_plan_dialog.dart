import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:nouri_app/constants/color_manager.dart';
import 'package:nouri_app/api/meal_service.dart';
import 'package:nouri_app/api/pis.dart';
import 'package:nouri_app/models/meal_model.dart';
class MealPlanDialog extends StatefulWidget {
  final String responseText;
  final VoidCallback onRetry;
  final VoidCallback onContinue;

  const MealPlanDialog({
    super.key,
    required this.responseText,
    required this.onRetry,
    required this.onContinue,
  });

  @override
  State<MealPlanDialog> createState() => _MealPlanDialogState();
}

class _MealPlanDialogState extends State<MealPlanDialog> {
  bool _isSaving = false;
  List<dynamic> _parsedDays = []; // This will hold the List of days from JSON
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _parseJsonResponse();
  }

  /// 1. PARSE THE AI RESPONSE
  void _parseJsonResponse() {
    try {
      log("Raw AI Response: ${widget.responseText}");

      // A. Clean up markdown if the AI accidentally added it (e.g., ```json ... ```)
      String cleanJson = widget.responseText
          .replaceAll(RegExp(r'^```json'), '') // Remove start tag
          .replaceAll(RegExp(r'^```'), '')     // Remove start tag generic
          .replaceAll(RegExp(r'```$'), '')     // Remove end tag
          .trim();

      // B. Decode JSON
      final dynamic decodedData = jsonDecode(cleanJson);

      // C. Validate Structure (Must be a List)
      if (decodedData is List) {
        setState(() {
          _parsedDays = decodedData;
        });
      } else {
        throw FormatException("Expected a JSON List, got ${decodedData.runtimeType}");
      }

    } catch (e) {
      log("JSON Parse Error: $e");
      setState(() {
        _errorMessage = "Failed to load meal plan format. Please Retry.";
      });
    }
  }

  /// 2. SAVE TO FIRESTORE
  Future<void> _saveAndContinue() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final String currentUserId = APIs.user.uid;
      final String createdAt = DateTime.now().toIso8601String();

      // Loop through every day in the list
      for (var dayData in _parsedDays) {
        
        // Prepare the data map for DailyMeal.fromJson
        // We need to inject ID, UserID, and CreatedAt because the AI doesn't give those
        final Map<String, dynamic> mealMap = {
          'id': '', // Empty ID, API will assign document ID
          'user_id': currentUserId,
          'created_at': createdAt,
          'date': dayData['date'], // "YYYY-MM-DD" from AI
          'meals': dayData['meals'], // The nested map of meals
        };

        // Convert to Dart Object
        DailyMeal dailyMeal = DailyMeal.fromJson(mealMap);

        // Save to Firestore
        await MealAPIs.saveDailyMeal(dailyMeal);
      }

      // Success -> Navigate
      widget.onContinue();

    } catch (e) {
      log("Error saving meals: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving plan: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "🍽️ Your AI Meal Plan",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: ColorManager.welcomeColor,
              ),
            ),
            const SizedBox(height: 16),

            // --- CONTENT AREA ---
            if (_errorMessage != null)
              Expanded(
                child: Center(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else if (_parsedDays.isEmpty)
               const Expanded(child: Center(child: CircularProgressIndicator()))
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _parsedDays.length,
                  itemBuilder: (context, index) {
                    final dayData = _parsedDays[index];
                    final date = dayData['date'] ?? 'Day ${index + 1}';
                    final meals = dayData['meals'] as Map<String, dynamic>?;
                    
                    // Calculate total calories for the UI preview
                    int totalCals = 0;
                    if (meals != null) {
                      meals.forEach((k, v) {
                        totalCals += (v['calories'] as num?)?.toInt() ?? 0;
                      });
                    }

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: CircleAvatar(
                          backgroundColor: ColorManager.primaryColor.withOpacity(0.2),
                          child: Text(
                            "${index + 1}",
                            style: const TextStyle(color: ColorManager.primaryColor),
                          ),
                        ),
                        title: Text(
                          "Date: $date",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "${meals?.length ?? 0} Meals • ~$totalCals Kcal",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 10),

            // --- BUTTONS ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _isSaving ? null : widget.onRetry,
                  child: const Text(
                    "Retry",
                    style: TextStyle(color: Color(0xFFEA7122)),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: _isSaving ? null : _saveAndContinue,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20, 
                          width: 20, 
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                        )
                      : const Text(
                          "Confirm & Save",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}