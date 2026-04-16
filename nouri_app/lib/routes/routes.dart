import 'package:flutter/material.dart';
import 'package:nouri_app/views/welcomePage/onboardingPage.dart';
import 'package:nouri_app/views/loginPage/login_page.dart';
import 'package:nouri_app/views/loginPage/signup_page.dart';
import 'package:nouri_app/views/loginPage/email.dart';
import 'package:nouri_app/views/meal/mealQuestion_page.dart';
import 'package:nouri_app/views/dashboard/dashboard.dart';
import 'package:nouri_app/views/main_wrapper.dart';
import 'package:nouri_app/views/splash/splash_page.dart';
import 'package:nouri_app/widgets/loading_widget.dart';
class RoutesManager {
  // ✅ Define route names
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String email = '/email';
  static const String meal = '/meal';
  static const String dashboard = '/dashboard';
  static const String mainWrapper = '/mainWrapper';
  static const String splash = '/';
  static const String loading = '/loading';
  // ✅ Map of routes
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      onboarding: (context) => const OnboardingPage(),
      login: (context) => const LoginPage(),
      signup: (context) => const SignupPage(),
      email: (context) => const SignupWithEmailPage(),
      meal: (context) => const MealQuestionPage(),
      dashboard: (context) => const DashboardPage(),
      mainWrapper: (context) => const MainWrapper(),
      splash: (context) => const SplashScreen(),
      loading: (context) => const LoadingWidget(),
    };
  }

  // ✅ Optional: dynamic route generator (for pages needing arguments)
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // 🟢 Example placeholder (remove if not needed)
      // case '/call':
      //   final args = settings.arguments as Map<String, dynamic>?;
      //   return MaterialPageRoute(
      //     builder: (context) => CallPage(
      //       channelName: args?['channelName'] ?? 'default_channel',
      //       isVideoCall: args?['isVideoCall'] ?? true,
      //     ),
      //   );

      default:
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(
              child: Text(
                "Route Not Found",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        );
    }
  }
}
