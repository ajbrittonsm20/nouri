import 'package:flutter/material.dart';
import 'package:nouri_app/constants/color_manager.dart';
import 'package:nouri_app/data/questions.dart';
import 'package:dart_openai/dart_openai.dart';
import 'package:nouri_app/views/meal/components/meal_plan_dialog.dart';

class MealQuestionPage extends StatefulWidget {
  const MealQuestionPage({super.key});

  @override
  State<MealQuestionPage> createState() => _MealQuestionPageState();
}

class _MealQuestionPageState extends State<MealQuestionPage> {
  int questionIndex = 0;
  int selectedIndex = -1;
  bool isLoading = false;
  String? gptResponseText;
  final List<Map<String, String>> selectedAnswers = [];
  DateTime? _startDate;

  @override
  void initState() {
    super.initState();

    // 1. Set the static API key property (if required by the package version)
    OpenAI.apiKey ="sk-XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX";
         OpenAI.requestsTimeOut = Duration(seconds: 200);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    _startDate = args is DateTime ? args : DateTime.now();
  }

  void selectOption(int questionIndex, String title, String desc) {
    selectedAnswers.add({
      "question": questions[questionIndex]["title"],
      "answer": title,
      "desc": desc,
    });
  }

  String buildMealPrompt(DateTime startDate) {
    final buffer = StringBuffer();

    buffer.writeln("""
You are a professional certified nutritionist AI. Generate a personalized **7-day meal plan** starting from the date ${startDate.toIso8601String().split('T')[0]}.

### RESPONSE RULES (IMPORTANT)
- Return **ONLY valid JSON**.
- NO markdown, NO explanation text, NO comments.
- The response must be a **JSON array of 7 objects** (one per day).
- Every meal must follow the exact schema below.

### STRICT OUTPUT JSON FORMAT
[
  {
    "date": "YYYY-MM-DD",
    "meals": {
      "Breakfast": {
        "title": "string",
        "description": "1–2 lines description",
        "recipe": "step-by-step instructions",
        "ingredients": [
          { "name": "string", "quantity": "string" }
        ],
        "duration_minutes": number,
        "calories": number,
        "carbs_g": number,
        "protein_g": number
      },
      "Lunch": { ...same structure... },
      "Dinner": { ...same structure... },
      "Snack": { ...same structure... },
      "Tea Time": { ...same structure... }
    }
  }
]

### ADDITIONAL GENERATION RULES
- Titles must be **short, realistic meals** (e.g., “Avocado Toast”, “Chicken Quinoa Bowl”).
- Recipes must be **simple, easy-to-follow cooking steps**.
- Ingredients must be **detailed**: include exact quantities and common measurements.
- Make calorie + macro values realistic: no placeholders.
- Duration must be realistic (10–40 minutes depending on meal).
- If a meal is irrelevant for a day, still include the field but leave description & recipe minimal.

### USER PREFERENCES
""");

    for (var ans in selectedAnswers) {
      buffer.writeln("- ${ans["question"]}: ${ans["answer"]} (${ans["desc"]})");
    }

    return buffer.toString();
  }

  Future<void> sendAnswersToGPT() async {
    setState(() => isLoading = true);

    try {
      final prompt = buildMealPrompt(_startDate ?? DateTime.now());
      final response = await OpenAI.instance.chat.create(
        model: "gpt-4o-mini",
        messages: [
          OpenAIChatCompletionChoiceMessageModel(
            role: OpenAIChatMessageRole.user,
            content: [
              OpenAIChatCompletionChoiceMessageContentItemModel.text(prompt),
            ],
          ),
        ],
      );

      final text =
          response.choices.first.message.content?.first.text ?? "No response.";
      print("🧠 GPT Response:\n$text"); // ✅ print in console

      setState(() {
        gptResponseText = text;
        isLoading = false;
      });

      _showFormattedResponseDialog(text);
    } catch (e) {
      print("❌ GPT error: $e");
      setState(() {
        isLoading = false;
      });
      _showErrorDialog(e.toString());
    }
  }

  Future<void> _showFormattedResponseDialog(String text) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return MealPlanDialog(
          responseText: text,
          onRetry: () {
            Navigator.pop(context);
            sendAnswersToGPT();
          },
          onContinue: () {
            Navigator.pop(context);
            Navigator.pop(context, text);
          },
        );
      },
    );
  }

  Future<void> _showErrorDialog(String message) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              sendAnswersToGPT();
            },
            child: const Text(
              "Retry",
              style: TextStyle(color: Color(0xFFEA7122)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double progress) {
    return Container(
      color: ColorManager.primaryColor,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  if (questionIndex > 0) {
                    setState(() {
                      questionIndex--;
                      selectedIndex = -1;
                    });
                  }
                },
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                ),
              ),
              TextButton(
                onPressed: () {
                  if (questionIndex < questions.length - 1) {
                    setState(() {
                      questionIndex++;
                      selectedIndex = -1;
                    });
                  }
                },
                child: const Text(
                  "Skip",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.4),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              "Generating your personalized plan...",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions[questionIndex];
    final options = currentQuestion["options"] as List<dynamic>;
    final progress = (questionIndex + 1) / questions.length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(progress),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentQuestion["title"],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: ColorManager.welcomeColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentQuestion["desc"],
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 30),
                        Expanded(
                          child: ListView.builder(
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final option = options[index];
                              final isSelected = selectedIndex == index;

                              return GestureDetector(
                                onTap: () =>
                                    setState(() => selectedIndex = index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? ColorManager.primaryColor
                                          : const Color(0xFFD0D5DD),
                                      width: 1.5,
                                    ),
                                    color: Colors.white,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              option["title"],
                                              style: const TextStyle(
                                                color:
                                                    ColorManager.welcomeColor,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              option["desc"],
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isSelected)
                                        Image.asset(
                                          currentQuestion["image"],
                                          height: 80,
                                          width: 80,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        ElevatedButton(
                          onPressed: selectedIndex != -1
                              ? () async {
                                  final selectedOption = options[selectedIndex];
                                  selectOption(
                                    questionIndex,
                                    selectedOption["title"],
                                    selectedOption["desc"],
                                  );

                                  if (questionIndex < questions.length - 1) {
                                    setState(() {
                                      questionIndex++;
                                      selectedIndex = -1;
                                    });
                                  } else {
                                    await sendAnswersToGPT();
                                  }
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorManager.primaryColor,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "Continue",
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (isLoading) _buildLoadingOverlay(),
          ],
        ),
      ),
    );
  }
}
