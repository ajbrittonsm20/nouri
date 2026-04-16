import 'package:flutter/material.dart';
import 'package:nouri_app/views/meal/components/MealDetailsBottomSheet.dart'; // ⚠️ Ensure this path is correct

class RecipeTile extends StatelessWidget {
  final String mealName;
  final String? imageUrl;
  // ⚡️ NEW: Meal data required by MealDetailsBottomSheet
  final Map<String, dynamic> mealData;
  // ⚡️ NEW: To pass the image widget created inside the tile (the network/asset image)
  final Widget imageWidget; 

  const RecipeTile({
    super.key,
    required this.mealName,
    this.imageUrl,
    required this.mealData, // ⚡️ ADDED
    required this.imageWidget, // ⚡️ ADDED
  });

  // 🆕 Function to show the bottom sheet
  void _showDetailsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the sheet to take up 85% of the screen height
      builder: (context) {
        // Since MealDetailsBottomSheet is a StatelessWidget, we pass the data here
        return MealDetailsBottomSheet(
          title: mealName,
          description: mealData['description'] ?? "A delightful meal for your plan.",
          mealData: mealData,
          imageWidget: imageWidget,
          postImageUrl: imageUrl, // Pass the original URL/path
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String finalImageUrl = imageUrl ?? 'assets/images/aiMeals/meal4.png';
    final bool isNetwork = finalImageUrl.startsWith('http');
    
    // 1. Create the Image Widget that will be reused
    final Widget imageContent = isNetwork
        ? Image.network(finalImageUrl, fit: BoxFit.cover, loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(child: CircularProgressIndicator(value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                : null));
          })
        : Image.asset(finalImageUrl, fit: BoxFit.cover);


    return InkWell(
      // ⚡️ MODIFIED: Call the function to show the bottom sheet
      onTap: () {
        _showDetailsBottomSheet(context);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey.shade100,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                // ⚡️ Use the created imageContent widget
                child: imageContent, 
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              mealName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black87,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}