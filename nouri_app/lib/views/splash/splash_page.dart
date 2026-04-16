import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nouri_app/routes/routes.dart';
import 'package:nouri_app/widgets/app_branding.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Set status bar style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg/splash_bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // App Logo and Name - Bigger and Bold
                const AppBranding(
                  logoPath: 'assets/images/white_logo.png',
                ),
                const SizedBox(
                    height: 20), // Reduced gap between logo and vector
                // Central Artistic Graphic - Fixed size
                Expanded(
                  child: Center(
                    child: Image.asset(
                      'assets/images/splash_vector.png',
                      width: MediaQuery.of(context).size.width * 0.85,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                // Main Heading - Gill Sans Regular
                const Text(
                  'Start Discovering\nYour Kitchen',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'GillSans',
                    fontSize: 32,
                    fontWeight: FontWeight
                        .normal, // This correctly maps to "Gill Sans.otf"
                    color: Colors.white,
                    height: 1.2,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 40),
                // Get Started Button - Black text color
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, RoutesManager.signup);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFFE0F7D7), // Pale green background
                      foregroundColor: Colors.black, // Black text color
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(
                        fontFamily: 'GillSans',
                        fontSize: 18,
                        fontWeight: FontWeight.normal, // Regular
                        letterSpacing: 0.5,
                        color: Colors.black, // Explicit black color
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Sign in link
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, RoutesManager.login);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text(
                    'Already have an account? Sign in',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      decorationThickness: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

}