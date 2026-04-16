import 'package:flutter/material.dart';
import 'package:nouri_app/constants/color_manager.dart';
import 'package:nouri_app/views/calender/calender.dart';
import 'package:nouri_app/views/profile/profile_page.dart'; 
import 'package:nouri_app/views/dashboard/dashboard.dart';
import 'package:nouri_app/views/feed/feed.dart';
// 🆕 Add these imports for Feed functionality

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 0;

  // List of page widgets corresponding to the navigation items
  final List<Widget> _pages = [
    const DashboardPage(),       // 0: Home
    const CalendarPage(),   // 1: Calendar
    const CartPage(),       // 2: Cart
    const FeedPage(),       // 3: Feed (Real Implementation)
    const ProfilePage(),    // 4: Profile (My Profile)
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // --- Icon Builder ---
  Widget _buildIcon(int index, IconData outlineIcon, IconData filledIcon) {
    final bool isActive = index == _selectedIndex;
    final Color color = isActive ? ColorManager.primaryColor : Colors.grey.shade400;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isActive ? filledIcon : outlineIcon,
          color: color,
          size: 24,
        ),
        // Active indicator line
        if (isActive) 
          Container(
            margin: const EdgeInsets.only(top: 4),
            height: 2,
            width: 30, 
            decoration: BoxDecoration(
              color: ColorManager.primaryColor,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The currently selected page is displayed here
      body: Center(
        child: _pages.elementAt(_selectedIndex),
      ),
      
      // The custom Bottom Navigation Bar
      bottomNavigationBar: Container(
        height: 70, // Standard height for visibility
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 0,
              blurRadius: 10,
              offset: const Offset(0, -3), // subtle shadow at the top
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // 0: Home
            _navItem(0, Icons.home_outlined, Icons.home, "Home"),
            // 1: Calendar
            _navItem(1, Icons.calendar_today_outlined, Icons.calendar_today, "Calendar"),
            // 2: Cart
            _navItem(2, Icons.shopping_cart_outlined, Icons.shopping_cart, "Cart"),
            // 3: Feed (Using an appropriate icon)
            _navItem(3, Icons.feed_outlined, Icons.feed, "Feed"),
            // 4: Profile
            _navItem(4, Icons.person_outline, Icons.person, "Profile"),
          ],
        ),
      ),
    );
  }

  // Helper widget for each navigation item
  Widget _navItem(int index, IconData outlineIcon, IconData filledIcon, String label) {
    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index),
        child: Padding(
          padding: const EdgeInsets.only(top: 8.0), // Pad to account for the active line
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIcon(index, outlineIcon, filledIcon),
            ],
          ),
        ),
      ),
    );
  }
}


class CartPage extends StatelessWidget {
  const CartPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text("Cart Page"));
  }
}
