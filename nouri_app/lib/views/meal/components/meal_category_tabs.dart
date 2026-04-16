import 'package:flutter/material.dart';

class MealCategoryTabs extends StatelessWidget {
  final String selectedTab;
  final ValueChanged<String> onTabSelected;

  const MealCategoryTabs({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Define the green color from your example
    final Color greenColor = const Color(0xFF1E683B);

    // Updated list of categories using Material Icons
    final categories = [
      {
        'label': 'All',
        'icon': Icons.restaurant_menu_outlined,
      }, // A generic food icon
      {
        'label': 'Breakfast',
        'icon': Icons.free_breakfast_outlined,
      }, // Icon for toast/coffee
      {
        'label': 'Lunch',
        'icon': Icons.lunch_dining_outlined,
      }, // Icon for a burger/lunch
      {'label': 'Dinner', 'icon': Icons.dinner_dining_outlined},
      {
        'label': 'Snack',
        'icon': Icons.bakery_dining_outlined,
      }, // Icon for a pie/snack
      {
        'label': 'Tea Time',
        'icon': Icons.emoji_food_beverage_outlined,
      }, // Icon for a tea cup
    ];

    return SizedBox(
      height: 120, // Increased height to accommodate label below the box
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tab = categories[index];
          final String label = tab['label']! as String;
          final IconData icon = tab['icon']! as IconData;
          final bool isSelected = selectedTab == label;

          return GestureDetector(
            onTap: () => onTabSelected(label),
            child: SizedBox(
              width: 70, // Width for the whole item (box + text)
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // This is the new Icon Box
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isSelected ? greenColor : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: greenColor, // Outline is always green
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      size: 32,
                      // Icon color changes based on selection
                      color: isSelected ? Colors.white : greenColor,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // This is the new Label, placed below the box
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      // Text color is always green, as per your image
                      color: greenColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
