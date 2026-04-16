import 'package:flutter/material.dart';
import 'package:nouri_app/constants/color_manager.dart';
import 'package:nouri_app/views/meal/components/meal_category_tabs.dart';
import 'package:intl/intl.dart';
import 'package:nouri_app/views/meal/components/meal_card_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:developer';

import '../../api/meal_service.dart';
import '../../models/meal_model.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with AutomaticKeepAliveClientMixin {
  String selectedTab = 'All';
  late DateTime selectedDate;

  int consumedCalories = 0;
  Set<String> consumedMeals = {};

  // Macronutrient values
  int protein = 82;
  int proteinGoal = 96;
  int carbs = 82;
  int carbsGoal = 96;
  int fat = 82;
  int fatGoal = 96;

  @override
  void initState() {
    super.initState();
    selectedDate = _getMidnight(DateTime.now());
    _loadCachedData();
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> _loadCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    final String todayKey = _formatDateForApi(DateTime.now());
    final String? lastSavedDate = prefs.getString('last_date');

    if (lastSavedDate == todayKey) {
      if (mounted) {
        setState(() {
          consumedCalories = prefs.getInt('daily_calories') ?? 0;
          consumedMeals = (prefs.getStringList('eaten_meals') ?? []).toSet();
        });
      }
    } else {
      if (mounted) {
        setState(() {
          consumedCalories = 0;
          consumedMeals = {};
        });
      }
      await prefs.remove('daily_calories');
      await prefs.remove('eaten_meals');
      await prefs.setString('last_date', todayKey);
    }
  }

  Future<void> _saveCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    final String todayKey = _formatDateForApi(DateTime.now());

    await prefs.setString('last_date', todayKey);
    await prefs.setInt('daily_calories', consumedCalories);
    await prefs.setStringList('eaten_meals', consumedMeals.toList());
  }

  DateTime _getMidnight(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _formatDateForApi(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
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

  int _calculateTotalCalories(DailyMeal dailyMeal) {
    int total = 0;
    dailyMeal.meals.forEach((key, meal) {
      total += meal.calories;
    });
    return total;
  }

  Future<void> _openMealQuestionPageForDate() async {
    await Navigator.pushNamed(
      context,
      '/meal',
      arguments: selectedDate,
    );
    setState(() {});
  }

  void _changeDate(int days) {
    setState(() {
      selectedDate = selectedDate.add(Duration(days: days));
    });
  }

  List<DateTime> _getWeekDates() {
    final startOfWeek =
        selectedDate.subtract(Duration(days: selectedDate.weekday % 7));
    return List.generate(7, (index) => startOfWeek.add(Duration(days: index)));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final dateString = _formatDateForApi(selectedDate);
    final weekDates = _getWeekDates();
    final screenH = MediaQuery.of(context).size.height;

    // UI requirement: image header ~60%, white section ~40%
    final topH = (screenH * 0.60).clamp(380.0, 560.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<DailyMeal?>(
          future: MealAPIs.getDailyMealByDate(dateString),
          builder: (context, snapshot) {
            final dailyMeal = snapshot.data;
            final bool hasData =
                dailyMeal != null && dailyMeal.meals.isNotEmpty;

            int totalCalories =
                hasData ? _calculateTotalCalories(dailyMeal!) : 2000;
            int remainingCalories = totalCalories - consumedCalories;
            if (remainingCalories < 0) remainingCalories = 0;

            double percent =
                totalCalories == 0 ? 0 : consumedCalories / totalCalories;
            if (percent > 1.0) percent = 1.0;

            return Column(
              children: [
                // Upper Half with Image Background
                Container(
                  height: topH,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/bg/dashboard_bg.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: LayoutBuilder(builder: (context, constraints) {
                    // Smaller ring like the UI and avoid overflow
                    final double circleSize =
                        (constraints.maxHeight * 0.30).clamp(90.0, 130.0);

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                            // 1. Date Selector
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0, vertical: 10.0),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.arrow_back_ios,
                                        color: Colors.white, size: 18),
                                    onPressed: () => _changeDate(-7),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: List.generate(7, (index) {
                                        final date = weekDates[index];
                                        final isToday = date.day == DateTime.now().day &&
                                            date.month == DateTime.now().month &&
                                            date.year == DateTime.now().year;
                                        final isSelected = date.day == selectedDate.day &&
                                            date.month == selectedDate.month &&
                                            date.year == selectedDate.year;

                                        return Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                selectedDate = date;
                                              });
                                            },
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  DateFormat('E').format(date)[0],
                                                  style: TextStyle(
                                                    color: Colors.white.withOpacity(0.7),
                                                    fontSize: 11,
                                                    fontFamily: 'GillSans',
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Container(
                                                  width: 28,
                                                  height: 28,
                                                  decoration: BoxDecoration(
                                                    color: isSelected || isToday
                                                        ? Colors.white
                                                        : Colors.transparent,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      '${date.day}',
                                                      style: TextStyle(
                                                        color: isSelected || isToday
                                                            ? Colors.green.shade800
                                                            : Colors.white,
                                                        fontSize: 12,
                                                        fontWeight: (isSelected || isToday)
                                                            ? FontWeight.w600
                                                            : FontWeight.normal,
                                                        fontFamily: 'GillSans',
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.arrow_forward_ios,
                                        color: Colors.white, size: 18),
                                    onPressed: () => _changeDate(7),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            ),

                            // 2. Question Text
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.0),
                              child: Text(
                                "What's cooking today?",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize:
                                      20, // Slightly smaller font to save space
                                  fontFamily: 'GillSans',
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),

                            // 3. Circular Progress (Responsive Size)
                            SizedBox(
                              height: circleSize,
                              width: circleSize,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: circleSize,
                                    height: circleSize,
                                    child: CircularProgressIndicator(
                                      value: 1.0,
                                      strokeWidth: 6,
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                  ),
                                  SizedBox(
                                    width: circleSize,
                                    height: circleSize,
                                    child: CircularProgressIndicator(
                                      value: percent,
                                      strokeWidth: 6,
                                      color: Colors.white,
                                      strokeCap: StrokeCap.round,
                                    ),
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "$remainingCalories",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: circleSize *
                                              0.22, // Responsive font size
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'GillSans',
                                        ),
                                      ),
                                      Text(
                                        "kcal left",
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 12,
                                          fontFamily: 'GillSans',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // 4. Macros
                            Padding(
                              padding: const EdgeInsets.fromLTRB(24.0, 8, 24.0, 12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _buildMacroStat(
                                      label: "Protein",
                                      current: protein,
                                      goal: proteinGoal,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildMacroStat(
                                      label: "Carbs",
                                      current: carbs,
                                      goal: carbsGoal,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildMacroStat(
                                      label: "Fat",
                                      current: fat,
                                      goal: fatGoal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                ),

                // Lower Half (The Meal List) remains unchanged
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 20),
                      child: !hasData
                          ? _buildNoDataView()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    _buildMealTypeButton('All'),
                                    const SizedBox(width: 8),
                                    _buildMealTypeButton('Breakfast'),
                                    const SizedBox(width: 8),
                                    _buildMealTypeButton('Lunch'),
                                    const SizedBox(width: 8),
                                    _buildMealTypeButton('Dinner'),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount:
                                        _getActiveMeals(dailyMeal!).length,
                                    itemBuilder: (context, index) {
                                      final mealDetail =
                                          _getActiveMeals(dailyMeal)[index];
                                      int cals = mealDetail.calories;

                                      bool isConsumed = consumedMeals
                                          .contains(mealDetail.title);

                                      return MealCard(
                                        key: ValueKey(mealDetail.title),
                                        mealName: mealDetail.title,
                                        mealDescription: mealDetail.description,
                                        imageUrl:
                                            'assets/images/aiMeals/meal4.png',
                                        fullMealData: mealDetail.toJson(),
                                        calories: cals,
                                        proteinG: mealDetail.proteinG,
                                        onAddPressed: () {
                                          setState(() {
                                            consumedCalories += cals;
                                            consumedMeals.add(mealDetail.title);
                                          });
                                          _saveCachedData();

                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  "Consumed ${mealDetail.title} ($cals kcal)"),
                                              duration:
                                                  const Duration(seconds: 1),
                                              backgroundColor:
                                                  ColorManager.primaryColor,
                                            ),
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
            );
          },
        ),
      ),
      floatingActionButton: FutureBuilder<DailyMeal?>(
        future: MealAPIs.getDailyMealByDate(dateString),
        builder: (context, snapshot) {
          final hasData = snapshot.hasData && snapshot.data != null;
          if (!hasData && snapshot.connectionState == ConnectionState.done) {
            return FloatingActionButton(
              backgroundColor: ColorManager.primaryColor,
              shape: const CircleBorder(),
              onPressed: _openMealQuestionPageForDate,
              child: const Icon(Icons.add, color: Colors.white, size: 28),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildMacroBar(String label, int current, int goal) {
    final progress = current / goal;
    final clampedProgress = progress > 1.0 ? 1.0 : progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "$current/$goal $label",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'GillSans',
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: clampedProgress,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMacroStat({
    required String label,
    required int current,
    required int goal,
  }) {
    final progress = goal == 0 ? 0.0 : (current / goal);
    final clamped = progress > 1.0 ? 1.0 : progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontFamily: 'GillSans',
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(text: '$current'),
              TextSpan(
                text: '/$goal',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'GillSans',
            color: Colors.white.withOpacity(0.85),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: clamped,
            minHeight: 6,
            backgroundColor: Colors.white.withOpacity(0.25),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildMealTypeButton(String label) {
    final isSelected = selectedTab == label;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTab = label;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? ColorManager.green : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? ColorManager.primaryColor
                  : const Color(0xFFE2E2E2),
              width: 1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected
                  ? ColorManager.primaryColor
                  : ColorManager.textPrimary,
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontFamily: 'GillSans',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoDataView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "No meal plan for today.",
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 16,
              fontFamily: 'GillSans',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _openMealQuestionPageForDate,
            child: const Text(
              "Create Plan",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: 'GillSans',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
