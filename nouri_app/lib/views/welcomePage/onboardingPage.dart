import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:nouri_app/routes/routes.dart';
import 'package:nouri_app/constants/color_manager.dart';
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      "color": ColorManager.primaryColor, // 🔸 Orange
      "image": "assets/images/nouri_illustration1.png",
      "title": "Easy and Smart Eating Routine",
      "desc":
          "Create your weekly meal plan tailored to your budget and family.",
    },
    {
      "color": ColorManager.green, // 🟩 Green
      "image": "assets/images/nouri_illustration2.png",
      "title": "Plan with AI Assistance",
      "desc": "Our AI helps you choose healthy and affordable meal options.",
    },
    {
      "color": ColorManager.orange, // Reuse Orange for third slide
      "image": "assets/images/nouri_illustration3.png",
      "title": "Shop with Confidence",
      "desc": "Get shopping lists and stay within your budget effortlessly.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 🔶 PageView (slides)
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: page["color"],
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(50),
                        bottomRight: Radius.circular(50),
                      ),
                    ),
                    child: SingleChildScrollView(
                      // ✅ Add this
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 30,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FadeInDown(
                              duration: const Duration(milliseconds: 800),
                              child: const Text(
                                "Nouri",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                            Builder(
                              builder: (context) {
                                // For the 3rd page (index 2), animate from left to right
                                if (index == 2) {
                                  return SlideInLeft(
                                    duration: const Duration(
                                      milliseconds: 1000,
                                    ),
                                    child: Image.asset(
                                      page["image"],
                                      height:
                                          MediaQuery.of(context).size.height *
                                          0.25,
                                      fit: BoxFit.contain,
                                    ),
                                  );
                                } else {
                                  // For other pages, use fade up animation
                                  return FadeInUp(
                                    duration: const Duration(
                                      milliseconds: 1000,
                                    ),
                                    child: Image.asset(
                                      page["image"],
                                      height:
                                          MediaQuery.of(context).size.height *
                                          0.25,
                                      fit: BoxFit.contain,
                                    ),
                                  );
                                }
                              },
                            ),
                            const SizedBox(height: 20),
                            FadeInUp(
                              duration: const Duration(milliseconds: 1200),
                              child: Text(
                                page["title"],
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FadeInUp(
                              duration: const Duration(milliseconds: 1300),
                              child: Text(
                                page["desc"],
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 15,
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // ⚪ Bottom Section (same for all slides)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
              child: Column(
                children: [
                  // 🔸 Progress Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        height: 5,
                        width: _currentPage == index ? 45 : 25,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? _pages[index]["color"]
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // 🔹 Create Account Button
                  FadeInUp(
                    duration: const Duration(milliseconds: 1500),
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.pushNamed(context, RoutesManager.signup);
                      },
                      height: 55,
                      color: ColorManager.primaryColor, // orange brand color
                      minWidth: double.infinity,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        "Create an account",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // 🔹 Login Button
                  FadeInUp(
                    duration: const Duration(milliseconds: 1600),
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, RoutesManager.login);
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(55),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: Colors.grey.shade400,
                          width: 1.2,
                        ),
                      ),
                      child: const Text(
                        "Login",
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  FadeInUp(
                    duration: const Duration(milliseconds: 1700),
                    child: const Text.rich(
                      TextSpan(
                        text: "By creating your account, you agree to our ",
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                        children: [
                          TextSpan(
                            text: "Terms of Service.",
                            style: TextStyle(
                              color: Colors.blueGrey,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
