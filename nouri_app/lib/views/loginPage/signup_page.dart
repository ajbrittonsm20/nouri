import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nouri_app/constants/color_manager.dart';
import 'package:nouri_app/routes/routes.dart';
import 'package:nouri_app/api/backend_api.dart';
import 'package:nouri_app/widgets/loading_overlay.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  int currentQuestion = 0;
  final int totalQuestions = 13; // Increased by 1 for email/password

  // Form data
  String firstName = '';
  String lastName = '';
  String email = '';
  String password = '';
  String location = '';
  File? profileImage;
  bool _obscurePassword = true;
  double foodBudget = 50.0;
  List<String> dietaryGoals = [];
  int mealsPerWeek = 5;
  String timePerMeal = '';
  String familySize = '';
  String cookingTools = '';
  String groceryAccess = '';
  List<String> dietaryRestrictions = [];
  List<String> foodLikes = [];

  final List<String> questions = [
    "What's your name?",
    "Create your account",
    "Where your based?",
    "Add a profile image",
    "What's your food budget?",
    "Any dietary goals?",
    "How many meals/week?",
    "Average time per meal?",
    "Family size?",
    "Cooking tools available?",
    "Ability to get to grocery stores",
    "Dietary Restrictions",
    "Food Likes",
  ];

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: ColorManager.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            _buildProgressBar(),
            // Question Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      questions[currentQuestion],
                      style: const TextStyle(
                        fontSize: 28,
                        color: ColorManager.textPrimary,
                        fontFamily: 'GillSans',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    _buildQuestionContent(),
                  ],
                ),
              ),
            ),
            // Continue Button
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    currentQuestion == totalQuestions - 1 ? "Submit" : "Continue",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'GillSans',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = (currentQuestion + 1) / totalQuestions;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: ColorManager.textPrimary),
            onPressed: currentQuestion > 0
                ? () {
                    setState(() {
                      currentQuestion--;
                    });
                  }
                : null,
          ),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: Container(
                  decoration: BoxDecoration(
                    color: ColorManager.textPrimary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward, color: ColorManager.textPrimary),
            onPressed: currentQuestion < totalQuestions - 1
                ? () {
                    if (_validateCurrentQuestion()) {
                      setState(() {
                        currentQuestion++;
                      });
                    }
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionContent() {
    switch (currentQuestion) {
      case 0:
        return _buildNameQuestion();
      case 1:
        return _buildEmailPasswordQuestion();
      case 2:
        return _buildLocationQuestion();
      case 3:
        return _buildProfileImageQuestion();
      case 4:
        return _buildFoodBudgetQuestion();
      case 5:
        return _buildDietaryGoalsQuestion();
      case 6:
        return _buildMealsPerWeekQuestion();
      case 7:
        return _buildTimePerMealQuestion();
      case 8:
        return _buildFamilySizeQuestion();
      case 9:
        return _buildCookingToolsQuestion();
      case 10:
        return _buildGroceryAccessQuestion();
      case 11:
        return _buildDietaryRestrictionsQuestion();
      case 12:
        return _buildFoodLikesQuestion();
      default:
        return const SizedBox();
    }
  }

  // Question 0: Name
  Widget _buildNameQuestion() {
    return Column(
      children: [
        _buildTextField(
          label: "First name",
          hint: "First name",
          onChanged: (value) => firstName = value,
          initialValue: firstName,
        ),
        const SizedBox(height: 20),
        _buildTextField(
          label: "Last name",
          hint: "Last name",
          onChanged: (value) => lastName = value,
          initialValue: lastName,
        ),
      ],
    );
  }

  // Question 1: Email and Password
  Widget _buildEmailPasswordQuestion() {
    return Column(
      children: [
        _buildTextField(
          label: "Email",
          hint: "Enter your email",
          onChanged: (value) {
            setState(() {
              email = value;
            });
          },
          initialValue: email,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Password",
              style: TextStyle(
                fontFamily: 'GillSans',
                color: ColorManager.textPrimary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: TextEditingController(text: password)
                ..selection = TextSelection.collapsed(
                  offset: password.length,
                ),
              obscureText: _obscurePassword,
              style: const TextStyle(fontFamily: 'GillSans'),
              onChanged: (value) {
                setState(() {
                  password = value;
                });
              },
              keyboardType: TextInputType.visiblePassword,
              decoration: InputDecoration(
                hintText: "Enter your password (min 8 characters)",
                hintStyle: const TextStyle(
                  color: Colors.grey,
                  fontFamily: 'GillSans',
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE2E2E2),
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE2E2E2),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE2E2E2),
                    width: 1,
                  ),
                ),
                filled: true,
                fillColor: const Color(0xFFF1F1EE),
              ),
            ),
            if (password.isNotEmpty && password.length < 8)
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text(
                  "Password must be at least 8 characters",
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontFamily: 'GillSans',
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // Question 2: Location (was Question 1)
  Widget _buildLocationQuestion() {
    return _buildTextField(
      label: "Location",
      hint: "Location",
      onChanged: (value) => location = value,
      initialValue: location,
    );
  }

  // Question 3: Profile Image (was Question 2)
  Widget _buildProfileImageQuestion() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 300,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F1EE),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE2E2E2),
            width: 1,
          ),
        ),
        child: profileImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  profileImage!,
                  fit: BoxFit.cover,
                ),
              )
            : const Center(
                child: Icon(
                  Icons.add_photo_alternate,
                  size: 60,
                  color: Colors.grey,
                ),
              ),
      ),
    );
  }

  // Question 4: Food Budget
  Widget _buildFoodBudgetQuestion() {
    return Column(
      children: [
        Text(
          '\$${foodBudget.toInt()}',
          style: const TextStyle(
            fontSize: 48,
            color: ColorManager.textPrimary,
            fontFamily: 'GillSans',
          ),
        ),
        const SizedBox(height: 40),
        Slider(
          value: foodBudget,
          min: 10,
          max: 500,
          divisions: 49,
          activeColor: ColorManager.primaryColor,
          inactiveColor: Colors.grey[300],
          onChanged: (value) {
            setState(() {
              foodBudget = value;
            });
          },
        ),
      ],
    );
  }

  // Question 5: Dietary Goals
  Widget _buildDietaryGoalsQuestion() {
    final options = [
      "Eat Healthier",
      "Maintain Weight",
      "Gain Muscle",
      "Lose Weight",
      "Plant Based",
      "Heavier Protein Intake",
      "Improve Energy",
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: options.map((option) {
        final isSelected = dietaryGoals.contains(option);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                dietaryGoals.remove(option);
              } else {
                dietaryGoals.add(option);
              }
            });
          },
          child: Container(
            width: (MediaQuery.of(context).size.width - 72) / 2,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? ColorManager.green : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? ColorManager.primaryColor
                    : const Color(0xFFD0D5DD),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    option,
                    style: const TextStyle(
                      fontFamily: 'GillSans',
                      color: ColorManager.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color: isSelected
                      ? ColorManager.primaryColor
                      : Colors.grey[300],
                  size: 20,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // Question 6: Meals Per Week
  Widget _buildMealsPerWeekQuestion() {
    return Column(
      children: [
        Text(
          '$mealsPerWeek meals',
          style: const TextStyle(
            fontSize: 48,
            color: ColorManager.textPrimary,
            fontFamily: 'GillSans',
          ),
        ),
        const SizedBox(height: 40),
        Slider(
          value: mealsPerWeek.toDouble(),
          min: 1,
          max: 21,
          divisions: 20,
          activeColor: ColorManager.primaryColor,
          inactiveColor: Colors.grey[300],
          onChanged: (value) {
            setState(() {
              mealsPerWeek = value.toInt();
            });
          },
        ),
      ],
    );
  }

  // Question 7: Time Per Meal
  Widget _buildTimePerMealQuestion() {
    final options = [
      "Up to 15 min",
      "15-30 min",
      "30-45 min",
      "45+ min",
    ];

    return Column(
      children: options.map((option) {
        final isSelected = timePerMeal == option;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () {
              setState(() {
                timePerMeal = option;
              });
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? ColorManager.green : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? ColorManager.primaryColor
                      : const Color(0xFFD0D5DD),
                  width: 1,
                ),
              ),
              child: Text(
                option,
                style: const TextStyle(
                  fontFamily: 'GillSans',
                  color: ColorManager.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Question 8: Family Size
  Widget _buildFamilySizeQuestion() {
    final options = [
      "1 person",
      "2 people",
      "3-4 people",
      "5+ people",
    ];

    return Column(
      children: options.map((option) {
        final isSelected = familySize == option;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () {
              setState(() {
                familySize = option;
              });
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? ColorManager.green : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? ColorManager.primaryColor
                      : const Color(0xFFD0D5DD),
                  width: 1,
                ),
              ),
              child: Text(
                option,
                style: const TextStyle(
                  fontFamily: 'GillSans',
                  color: ColorManager.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Question 9: Cooking Tools
  Widget _buildCookingToolsQuestion() {
    final options = [
      "Basic setup",
      "Full kitchen",
      "Special appliances",
      "Limited Tools Available",
    ];

    return Column(
      children: options.map((option) {
        final isSelected = cookingTools == option;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () {
              setState(() {
                cookingTools = option;
              });
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? ColorManager.green : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? ColorManager.primaryColor
                      : const Color(0xFFD0D5DD),
                  width: 1,
                ),
              ),
              child: Text(
                option,
                style: const TextStyle(
                  fontFamily: 'GillSans',
                  color: ColorManager.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Question 10: Grocery Access
  Widget _buildGroceryAccessQuestion() {
    final options = [
      "I shop in person",
      "I prefer delivery",
      "A mix of both",
      "Limited access",
    ];

    return Column(
      children: options.map((option) {
        final isSelected = groceryAccess == option;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () {
              setState(() {
                groceryAccess = option;
              });
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? ColorManager.green : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? ColorManager.primaryColor
                      : const Color(0xFFD0D5DD),
                  width: 1,
                ),
              ),
              child: Text(
                option,
                style: const TextStyle(
                  fontFamily: 'GillSans',
                  color: ColorManager.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Question 11: Dietary Restrictions
  Widget _buildDietaryRestrictionsQuestion() {
    final allergies = [
      "Nuts",
      "Dairy",
      "Gluten",
      "Shellfish",
      "Eggs",
    ];

    final dislikes = [
      "Spicy",
      "Sweet",
      "Sour",
      "Bitter",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Allergies Section
        const Text(
          "Allergies",
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'GillSans',
            color: ColorManager.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: allergies.map((item) {
            final isSelected = dietaryRestrictions.contains(item);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    dietaryRestrictions.remove(item);
                  } else {
                    dietaryRestrictions.add(item);
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? ColorManager.green : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? ColorManager.primaryColor
                        : const Color(0xFFD0D5DD),
                    width: 1,
                  ),
                ),
                child: Text(
                  item,
                  style: const TextStyle(
                    fontFamily: 'GillSans',
                    color: ColorManager.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 24),
        // Food Dislikes Section
        const Text(
          "Food Dislikes",
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'GillSans',
            color: ColorManager.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: dislikes.map((item) {
            final isSelected = dietaryRestrictions.contains(item);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    dietaryRestrictions.remove(item);
                  } else {
                    dietaryRestrictions.add(item);
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? ColorManager.green : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? ColorManager.primaryColor
                        : const Color(0xFFD0D5DD),
                    width: 1,
                  ),
                ),
                child: Text(
                  item,
                  style: const TextStyle(
                    fontFamily: 'GillSans',
                    color: ColorManager.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // Question 12: Food Likes
  Widget _buildFoodLikesQuestion() {
    // This would typically show food images in a grid
    // For now, using a simple grid of food categories
    final foodCategories = [
      "Burger",
      "Pizza",
      "Salad",
      "Pasta",
      "Sushi",
      "Tacos",
      "Chicken",
      "Seafood",
      "Dessert",
      "Breakfast",
      "Soup",
      "Sandwich",
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: foodCategories.length,
      itemBuilder: (context, index) {
        final item = foodCategories[index];
        final isSelected = foodLikes.contains(item);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                foodLikes.remove(item);
              } else {
                foodLikes.add(item);
              }
            });
          },
          child: Container(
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
            child: Center(
              child: Text(
                item,
                style: const TextStyle(
                  fontFamily: 'GillSans',
                  color: ColorManager.textPrimary,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required Function(String) onChanged,
    String? initialValue,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'GillSans',
            color: ColorManager.textPrimary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: TextEditingController(text: initialValue)
            ..selection = TextSelection.collapsed(
              offset: initialValue?.length ?? 0,
            ),
          style: const TextStyle(fontFamily: 'GillSans'),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Colors.grey,
              fontFamily: 'GillSans',
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE2E2E2),
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE2E2E2),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE2E2E2),
                width: 1,
              ),
            ),
            filled: true,
            fillColor: const Color(0xFFF1F1EE),
          ),
          keyboardType: keyboardType ?? TextInputType.text,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        profileImage = File(pickedFile.path);
      });
    }
  }

  // Upload profile image to Firebase Storage
  Future<String?> _uploadProfileImageToFirebase(File imageFile) async {
    try {
      // Get Firebase Storage instance
      final storage = FirebaseStorage.instance;
      
      // Generate unique filename using timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ext = imageFile.path.split('.').last.toLowerCase();
      final fileName = 'profile_$timestamp.$ext';

      // Create reference to Firebase Storage in profile_pics folder
      // Using the same pattern as existing code in pis.dart
      final ref = storage.ref().child('profile_pics/$fileName');

      print('📤 Uploading image to: profile_pics/$fileName');

      // Upload the file with metadata
      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/$ext',
          customMetadata: {
            'uploadedAt': DateTime.now().toIso8601String(),
          },
        ),
      );

      // Wait for upload to complete with timeout
      final snapshot = await uploadTask.timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Upload timeout - please check your internet connection');
        },
      );
      
      // Check upload state
      if (snapshot.state == TaskState.success) {
        // Get download URL
        final downloadUrl = await snapshot.ref.getDownloadURL();
        print('✅ Profile image uploaded successfully: $downloadUrl');
        return downloadUrl;
      } else {
        print('❌ Upload failed. Task state: ${snapshot.state}');
        return null;
      }
    } on FirebaseException catch (e) {
      print('❌ Firebase Storage error: ${e.code} - ${e.message}');
      
      // Provide helpful error messages
      String errorMsg = 'Failed to upload image';
      if (e.code == 'object-not-found') {
        errorMsg = 'Storage bucket not found. Please check Firebase Storage setup.';
      } else if (e.code == 'unauthorized') {
        errorMsg = 'Storage permission denied. Please check Firebase Storage rules.';
      } else if (e.code == 'canceled') {
        errorMsg = 'Upload was cancelled.';
      }
      
      print('Error details: $errorMsg');
      return null;
    } catch (e) {
      print('❌ Error uploading profile image: $e');
      return null;
    }
  }

  bool _validateCurrentQuestion() {
    switch (currentQuestion) {
      case 0:
        return firstName.isNotEmpty && lastName.isNotEmpty;
      case 1:
        return email.isNotEmpty && password.isNotEmpty && password.length >= 8;
      case 2:
        return location.isNotEmpty;
      case 3:
        return profileImage != null;
      case 5:
        return dietaryGoals.isNotEmpty;
      case 7:
        return timePerMeal.isNotEmpty;
      case 8:
        return familySize.isNotEmpty;
      case 9:
        return cookingTools.isNotEmpty;
      case 10:
        return groceryAccess.isNotEmpty;
      default:
        return true;
    }
  }

  void _handleContinue() {
    if (!_validateCurrentQuestion()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete this question before continuing'),
        ),
      );
      return;
    }

    if (currentQuestion < totalQuestions - 1) {
      setState(() {
        currentQuestion++;
      });
    } else {
      _submitForm();
    }
  }

  void _submitForm() async {
    // Show loading overlay
    LoadingOverlay.show(context, message: 'Creating your account...');

    try {
      String? imageUrl;

      // Upload profile image to Firebase Storage if selected
      if (profileImage != null) {
        // Update loading message
        LoadingOverlay.hide(context);
        LoadingOverlay.show(context, message: 'Uploading profile image...');
        
        print('📤 Uploading profile image to Firebase Storage...');
        imageUrl = await _uploadProfileImageToFirebase(profileImage!);
        
        if (imageUrl == null) {
          // Close loading overlay
          if (mounted) LoadingOverlay.hide(context);
          
          // Show error - Storage not set up
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to upload profile image. Please check Firebase Storage setup.'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 4),
              ),
            );
          }
          return; // Stop signup if image upload fails
        }
        print('✅ Image uploaded. URL: $imageUrl');
      }

      // Update loading message
      LoadingOverlay.hide(context);
      LoadingOverlay.show(context, message: 'Creating your account...');

      // Call backend API to sign up with image URL (or without if upload failed)
      print('📤 Creating user account in backend...');
      final result = await BackendAPI.signUp(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        imageUrl: imageUrl, // Pass image URL to backend (null if upload failed)
      );

      // Close loading overlay
      if (mounted) LoadingOverlay.hide(context);

      if (result['success'] == true) {
        // Success - show message and navigate to login page
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Account created successfully! Please sign in.'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
          // Navigate to login page after successful signup
          Navigator.pushReplacementNamed(context, RoutesManager.login);
        }
      } else {
        // Show error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Sign up failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Close loading overlay
      if (mounted) LoadingOverlay.hide(context);
      
      // Show error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      print('❌ Signup error: $e');
    }
  }
}
