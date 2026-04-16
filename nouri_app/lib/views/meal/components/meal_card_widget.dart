import 'package:flutter/material.dart';
import 'package:nouri_app/views/meal/components/meal_image_service.dart';
import 'package:nouri_app/views/meal/components/MealDetailsBottomSheet.dart';

class MealCard extends StatefulWidget {
  final String mealName;
  final String mealDescription;
  final String? imageUrl;
  final Map<String, dynamic>? fullMealData;
  final int calories;
  final int proteinG; // ⚡️ ADDED: Protein in grams

  // Dashboard specific
  final VoidCallback? onAddPressed;
  final bool isConsumed;

  // Calendar specific (NEW)
  final bool showRepostButton;
  final VoidCallback? onRepostPressed;

  const MealCard({
    super.key,
    required this.mealName,
    required this.mealDescription,
    this.imageUrl,
    this.fullMealData,
    this.calories = 0,
    this.proteinG = 0, // ⚡️ ADDED: Default value for protein
    this.onAddPressed,
    this.isConsumed = false,
    this.showRepostButton = false,
    this.onRepostPressed,
  });

  @override
  State<MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<MealCard> {
  String? finalImageUrl;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    String? fetchedFromService = await MealImageService.fetchMealImage(widget.mealName);
    if (!mounted) return;
    setState(() {
      finalImageUrl = fetchedFromService ?? widget.imageUrl;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const String fallbackAsset = 'assets/images/aiMeals/meal4.png';
    Widget imageWidget;
    if (isLoading) {
      imageWidget = Container(color: Colors.grey[200], child: const Center(child: CircularProgressIndicator()));
    } else {
      if (finalImageUrl != null && finalImageUrl!.startsWith('http')) {
          imageWidget = Image.network(finalImageUrl!, fit: BoxFit.cover, errorBuilder: (_,__,___)=>Image.asset(fallbackAsset, fit: BoxFit.cover));
      } else {
          imageWidget = Image.asset(finalImageUrl ?? fallbackAsset, fit: BoxFit.cover, errorBuilder: (_,__,___)=>Image.asset(fallbackAsset, fit: BoxFit.cover));
      }
    }
    Widget largeImage = imageWidget;

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => MealDetailsBottomSheet(
              title: widget.mealName,
              description: widget.mealDescription,
              mealData: widget.fullMealData ?? {},
              imageWidget: largeImage,
              postImageUrl: finalImageUrl,
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(width: 70, height: 70, child: imageWidget),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.mealName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // ⚡️ UPDATED: Calorie and Protein Row
                    Row(
                      children: [
                        // Calories with Fire Icon 🔥
                        const Icon(Icons.local_fire_department, size: 14, color: Colors.redAccent),
                        const SizedBox(width: 4),
                        Text(
                          "${widget.calories} kcal",
                          style: TextStyle(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.w500),
                        ),
                        
                        const SizedBox(width: 12), // Spacer between stats
                        
                        // Protein with Dumbbell Icon 🏋️
                        const Icon(Icons.fitness_center, size: 14, color: Colors.green),
                        const SizedBox(width: 4),
                        Text(
                          "${widget.proteinG}g", // Display protein in grams
                          style: TextStyle(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // ⚡️ ACTION BUTTON LOGIC (remains the same)
              if (widget.showRepostButton)
                // CALENDAR MODE: Repost Button
                IconButton(
                  icon: const Icon(Icons.sync, color: Color(0xFFEA7122), size: 26),
                  onPressed: widget.onRepostPressed,
                  tooltip: "Repost Meal",
                )
              else if (!widget.isConsumed)
                // DASHBOARD MODE: Plus Button
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                        BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4, offset: const Offset(0,2)) 
                    ]
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.add, color: Color(0xFFEA7122)),
                    onPressed: widget.onAddPressed,
                    padding: EdgeInsets.zero,
                  ),
                )
              else
                // DASHBOARD MODE: Consumed Checkmark
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.check_circle, color: Color(0xFF1E683B), size: 28),
                ),
            ],
          ),
        ),
      ),
    );
  }
}