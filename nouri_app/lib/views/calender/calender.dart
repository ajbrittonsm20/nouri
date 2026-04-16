import 'package:flutter/material.dart';
import 'package:nouri_app/views/meal/components/meal_category_tabs.dart';
import 'package:intl/intl.dart';
import 'package:nouri_app/views/meal/components/meal_card_widget.dart';
import 'package:nouri_app/api/recipe_service.dart';
import 'package:nouri_app/views/meal/components/meal_image_service.dart'; // Needed to get image for repost
import 'package:nouri_app/routes/routes.dart';
// ⚠️ Ensure these paths match your project structure
import '../../api/meal_service.dart';
import '../../models/meal_model.dart';
import '../../api/pis.dart'; // To get APIs.user.uid

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  String selectedTab = 'All';
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
  }

  String _formatDateForApi(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Future<void> _openMealQuestionPageForDate() async {
    await Navigator.pushNamed(
      context,
      '/meal',
      arguments: selectedDate,
    );
    setState(() {});
  }

  // ⚡️ REPOST LOGIC
  void _handleRepost(BuildContext context, MealDetail mealDetail) async {
    // Show loading feedback immediately
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reposting meal...'),
        duration: Duration(seconds: 1),
      ),
    );

    try {
      // 1. Fetch the image URL so the post looks good in the feed
      String? imageUrl =
          await MealImageService.fetchMealImage(mealDetail.title);

      // 2. Create the Post Object (DailyMeal structure)
      final DailyMeal newPost = DailyMeal(
        id: '', // Service/Firestore will handle this
        userId: APIs.user.uid, // Current User ID
        date: DateTime.now().toIso8601String(),
        createdAt: DateTime.now().millisecondsSinceEpoch.toString(),
        meals: {
          'Post': mealDetail, // Generic key for single post
        },
        imageUrl: imageUrl, // Pass the fetched image
      );

      // 3. Call API
      await RecipeService.createMealPost(newPost);

      // 4. Success Feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Meal reposted successfully! 🎉'),
            backgroundColor: Color(0xFF1E683B),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to repost: $e')),
        );
      }
    }
  }

  List<MealDetail> _getActiveMeals(DailyMeal dailyMeal) {
    final List<MealDetail> meals = [];
    final Map<String, MealDetail> plan = dailyMeal.meals;

    void addIfExists(String key) {
      if (plan.containsKey(key)) meals.add(plan[key]!);
    }

    if (selectedTab == 'All') {
      addIfExists('Breakfast');
      addIfExists('Lunch');
      addIfExists('Dinner');
      addIfExists('Snack');
      addIfExists('Tea Time');
    } else {
      addIfExists(selectedTab);
    }
    return meals;
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1E683B),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateString = _formatDateForApi(selectedDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Meal Plan",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: _pickDate,
                        child: Row(
                          children: [
                            Text(
                              DateFormat('MMMM yyyy').format(selectedDate),
                              style: const TextStyle(
                                color: Color(0xFF1E683B),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(Icons.keyboard_arrow_down,
                                color: Color(0xFF1E683B)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Color(0xFFEA7122)),
                      onPressed: () {
                        _openMealQuestionPageForDate();
                      },
                    ),
                  ),
                ],
              ),
            ),

            // DATE BAR
            SizedBox(
              height: 80,
              child: _buildWeeklyDateBar(),
            ),

            const SizedBox(height: 10),

            // MEALS LIST
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 25, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Today's Meals",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 15),

                      // TABS
                      Row(
                        children: [
                          Expanded(
                            child: MealCategoryTabs(
                              selectedTab: selectedTab,
                              onTabSelected: (tab) =>
                                  setState(() => selectedTab = tab),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // LIST
                      Expanded(
                        child: FutureBuilder<DailyMeal?>(
                          future: MealAPIs.getDailyMealByDate(dateString),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }

                            final dailyMeal = snapshot.data;
                            final bool hasData =
                                dailyMeal != null && dailyMeal.meals.isNotEmpty;

                            if (!hasData) {
                              return _buildNoDataView();
                            }

                            final activeMeals = _getActiveMeals(dailyMeal);

                            return ListView.builder(
                              padding: const EdgeInsets.only(bottom: 20),
                              itemCount: activeMeals.length,
                              itemBuilder: (context, index) {
                                final mealDetail = activeMeals[index];
                                int cals = mealDetail.calories;

                                return MealCard(
                                  key: ValueKey(mealDetail.title),
                                  mealName: mealDetail.title,
                                  mealDescription: mealDetail.description,
                                  imageUrl: 'assets/images/aiMeals/meal4.png',
                                  fullMealData: mealDetail.toJson(),
                                  calories: cals,
                                  proteinG: mealDetail.proteinG,

                                  // ⚡️ CALENDAR REPOST CONFIGURATION
                                  showRepostButton: true,
                                  onRepostPressed: () {
                                    // Call the repost logic defined above
                                    _handleRepost(context, mealDetail);
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyDateBar() {
    DateTime startOfWeek =
        selectedDate.subtract(Duration(days: selectedDate.weekday - 1));

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      itemCount: 7,
      itemBuilder: (context, index) {
        DateTime date = startOfWeek.add(Duration(days: index));
        bool isSelected = date.year == selectedDate.year &&
            date.month == selectedDate.month &&
            date.day == selectedDate.day;

        return GestureDetector(
          onTap: () {
            setState(() {
              selectedDate = date;
            });
          },
          child: Container(
            width: 55,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFEA7122) : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  date.day.toString(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNoDataView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.no_meals, size: 50, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text(
            "No meals planned for this day.",
            style: TextStyle(color: Colors.grey[500], fontSize: 15),
          ),
        ],
      ),
    );
  }
}
