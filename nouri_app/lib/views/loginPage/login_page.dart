import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nouri_app/constants/color_manager.dart';
import 'package:nouri_app/routes/routes.dart';
import 'package:nouri_app/api/pis.dart';
import 'package:nouri_app/api/backend_api.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nouri_app/widgets/app_branding.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController =
      TextEditingController(); // Changed from phone

  bool stayLoggedIn = false;
  bool _isLoading = false;
  bool _obscurePassword = true; // For password visibility toggle

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleEmailPasswordLogin() async {
    Navigator.pushReplacementNamed(context, RoutesManager.mainWrapper);

    // final email = _emailController.text.trim();
    // final password = _passwordController.text.trim();

    // if (email.isEmpty || password.isEmpty) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //         content: Text('Please enter both email and password.')),
    //   );
    //   return;
    // }

    // setState(() => _isLoading = true);

    // try {
    //   // Call backend API
    //   final result = await BackendAPI.signIn(
    //     email: email,
    //     password: password,
    //   );

    //   if (mounted) {
    //     if (result['success'] == true) {
    //       // Success - navigate to main app
    //       ScaffoldMessenger.of(context).showSnackBar(
    //         SnackBar(content: Text(result['message'] ?? 'Login successful')),
    //       );
    //       Navigator.pushReplacementNamed(context, RoutesManager.mainWrapper);
    //     } else {
    //       // Show error
    //       ScaffoldMessenger.of(context).showSnackBar(
    //         SnackBar(content: Text(result['message'] ?? 'Login failed')),
    //       );
    //     }
    //   }
    // } catch (e) {
    //   if (mounted) {
    //     ScaffoldMessenger.of(context).showSnackBar(
    //       SnackBar(content: Text('Login failed: ${e.toString()}')),
    //     );
    //   }
    //   debugPrint('Login error: $e');
    // } finally {
    //   if (mounted) setState(() => _isLoading = false);
    // }
  }

  void _resetPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your email first.")),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Password reset link sent to $email")),
      );
    } on FirebaseAuthException catch (e) {
      String message;
      if (e.code == 'user-not-found') {
        message = "No account found with that email.";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email address.";
      } else {
        message = e.message ?? "Something went wrong.";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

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
      backgroundColor: ColorManager.pageBg,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // App Branding - Logo
                  const AppBranding(
                    logoPath: 'assets/images/logo.png',
                  ),
                  const SizedBox(height: 20),
                  // Welcome Text
                  const Text(
                    'Welcome',
                    style: TextStyle(
                      fontSize: 32,
                      color: ColorManager.textPrimary,
                      fontFamily: 'GillSans',
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Login Form
                  _buildLoginForm(),
                ],
              ),
            ),
            // Loading Overlay
            if (_isLoading)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        // Email Field
        TextField(
          controller: _emailController,
          style: const TextStyle(
            fontFamily: 'GillSans',
          ),
          decoration: InputDecoration(
            hintText: "Enter your email",
            hintStyle: const TextStyle(
              color: Colors.grey,
              fontFamily: 'GillSans',
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE2E2E2), // Stroke color
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE2E2E2), // Stroke color
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE2E2E2), // Stroke color
                width: 1,
              ),
            ),
            filled: true,
            fillColor: const Color(0xFFF1F1EE), // Fill color
          ),
          cursorColor: ColorManager.primaryColor,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        // Password Field
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          style: const TextStyle(
            fontFamily: 'GillSans',
          ),
          decoration: InputDecoration(
            hintText: "Enter your password",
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
                color: Color(0xFFE2E2E2), // Stroke color
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE2E2E2), // Stroke color
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE2E2E2), // Stroke color
                width: 1,
              ),
            ),
            filled: true,
            fillColor: const Color(0xFFF1F1EE), // Fill color
          ),
          cursorColor: ColorManager.primaryColor,
          keyboardType: TextInputType.visiblePassword,
        ),
        const SizedBox(height: 16),
        // Stay logged in + Forgot Password
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Checkbox(
                  value: stayLoggedIn,
                  activeColor: ColorManager.primaryColor,
                  onChanged: (value) {
                    setState(() {
                      stayLoggedIn = value ?? false;
                    });
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  side: const BorderSide(
                    color: Color(0xFFD0D5DD),
                    width: 1,
                  ),
                ),
                const Text(
                  "Stay logged in",
                  style: TextStyle(
                    color: ColorManager.textPrimary,
                    fontSize: 14,
                    fontFamily: 'GillSans',
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: _resetPassword,
              child: const Text(
                "Forgot password?",
                style: TextStyle(
                  color: ColorManager.primaryColor,
                  fontFamily: 'GillSans',
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        // Sign in Button - Primary Color with 16px border radius
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _handleEmailPasswordLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: const Text(
              "Sign in",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: 'GillSans',
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // OR Divider
        Row(
          children: const [
            Expanded(child: Divider(thickness: 1, color: Colors.grey)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                "OR",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontFamily: 'GillSans',
                ),
              ),
            ),
            Expanded(child: Divider(thickness: 1, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 24),
        // Continue with Apple Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton(
            onPressed: () {
              // Handle Apple sign in
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Apple Sign-In coming soon')),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: ColorManager.textPrimary,
              side: const BorderSide(color: Colors.grey, width: 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/apple_logo.png',
                  width: 20,
                  height: 20,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.apple, size: 20);
                  },
                ),
                const SizedBox(width: 12),
                const Text(
                  "Continue with Apple",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
        // Bottom Text - Create Account
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Don't have an account yet? ",
              style: TextStyle(
                color: ColorManager.textSecondary,
                fontSize: 14,
                fontFamily: 'GillSans',
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, RoutesManager.signup);
              },
              child: const Text(
                "Create now",
                style: TextStyle(
                  color: ColorManager.primaryColor,
                  fontSize: 14,
                  fontFamily: 'GillSans',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
