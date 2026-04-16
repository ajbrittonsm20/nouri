import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:nouri_app/constants/color_manager.dart';
import 'package:nouri_app/api/pis.dart';
import 'package:nouri_app/routes/routes.dart';
import 'package:flutter/cupertino.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignupWithEmailPage extends StatefulWidget {
  const SignupWithEmailPage({super.key});

  @override
  State<SignupWithEmailPage> createState() => _SignupWithEmailPageState();
}

class _SignupWithEmailPageState extends State<SignupWithEmailPage> {
  int currentStep = 0;
  TextEditingController nameController = TextEditingController(); 
  TextEditingController emailController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmController = TextEditingController();

  bool resendEnabled = false;
  int seconds = 60;
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    nameController.dispose();
    emailController.dispose();
    codeController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  void startTimer() {
    resendEnabled = false;
    seconds = 60;
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds == 0) {
        t.cancel();
        setState(() => resendEnabled = true);
      } else {
        setState(() => seconds--);
      }
    });
  }

  void nextStep() {
    if (currentStep < 2) {
      setState(() => currentStep++);
      // Only start timer/code logic if moving to the code step (step 1)
      if (currentStep == 1) startTimer(); 
    }
  }

  Widget _progressBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 3,
          width: 80,
          decoration: BoxDecoration(
            color: index <= currentStep
                ? ColorManager.primaryColor
                : Colors.grey[300],
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
Widget _emailStep() {
    bool isValidEmail(String email) {
      // Basic email regex
      final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      return regex.hasMatch(email);
    }
    
    // Name is optional now, so we don't need to check it for button enabling

    return StatefulBuilder(
      builder: (context, setState) {
        // 🟢 UPDATED: Only check if email is valid. Name is optional.
        bool isNextButtonEnabled = isValidEmail(emailController.text);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Enter your email",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ColorManager.welcomeColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "We’ll send you a verification code to confirm your email and set up your account.",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // 🆕 NAME Input Field (Optional)
            TextField(
              controller: nameController,
              onChanged: (value) {
                // Just refresh UI, no validation needed for button
                setState(() {}); 
              },
              decoration: InputDecoration(
                labelText: "Name", // Updated label to indicate optional
                labelStyle: const TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: ColorManager.primaryColor,
                    width: 2.0,
                  ),
                ),
              ),
              cursorColor: ColorManager.primaryColor,
              keyboardType: TextInputType.name,
            ),

            const SizedBox(height: 20),
            
            // 📧 Email Input Field (Required)
            TextField(
              controller: emailController,
              onChanged: (value) {
                setState(() {}); // refresh UI to check email validity
              },
              decoration: InputDecoration(
                labelText: "Email",
                labelStyle: const TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: ColorManager.primaryColor,
                    width: 2.0,
                  ),
                ),
              ),
              cursorColor: ColorManager.primaryColor,
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 20),

            // 🟠 Send Code Button (Enabled immediately if email is valid)
            ElevatedButton(
              onPressed: isNextButtonEnabled ? nextStep : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: isNextButtonEnabled
                    ? ColorManager.primaryColor
                    : const Color.fromARGB(122, 236, 122, 40),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                "Send Code",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  Widget _codeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Enter your email code",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ColorManager.welcomeColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Your code was sent to ${emailController.text}.",
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 8),
        const Text(
          "Change",
          style: TextStyle(
            color: Color(0xFFDC6803),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: codeController,
          maxLength: 6,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            counterText: "",
            hintText: "••••••",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: ColorManager.primaryColor,
                width: 2.0,
              ),
            ),
          ),
          cursorColor: ColorManager.primaryColor,
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: resendEnabled ? startTimer : null,
              child: Text(
                "Resend Code",
                style: TextStyle(
                  color: resendEnabled
                      ? ColorManager.primaryColor
                      : Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              "New code in ${seconds}s",
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 30),
        // 1. Send OTP to email when exact OTP then move next to password screen
        ElevatedButton(
          // ⚠️ DUMMY OTP LOGIC: Replace "123456" with actual verification logic later.
          onPressed: codeController.text == "123456" ? nextStep : null, 
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorManager.primaryColor,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text("Continue", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _passwordStep() {
    bool hasMinLength = passwordController.text.length >= 8;
    bool hasNumber = RegExp(r'\d').hasMatch(passwordController.text);
    bool hasSpecialChar = RegExp(r'[!@#\$%^&*(),.?":{}|<>]',).hasMatch(passwordController.text);

    bool isPasswordValid = hasMinLength && hasNumber && hasSpecialChar;
    bool passwordsMatch = passwordController.text.trim() == confirmController.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Create password",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ColorManager.welcomeColor,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Must be at least 8 characters long, contain at least one number and one special character.",
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),

        // 🔒 Password field
        TextField(
          controller: passwordController,
          obscureText: true,
          onChanged: (_) { (context as Element).markNeedsBuild(); },
          decoration: InputDecoration(
            labelText: "Enter your password",
            labelStyle: const TextStyle(color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: ColorManager.primaryColor,
                width: 2.0,
              ),
            ),
          ),
          cursorColor: ColorManager.primaryColor,
        ),

        const SizedBox(height: 10),
        const Text(
          "Your password must have",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),

        // ✅ Conditions
        Row(children: [Icon(CupertinoIcons.check_mark_circled, color: hasMinLength ? Colors.green : Colors.grey, size: 20,),const SizedBox(width: 8,),Text("Must be at least 8 characters long",style: TextStyle(decoration: hasMinLength? TextDecoration.lineThrough: TextDecoration.none,color: hasMinLength ? Colors.green : Colors.black87,),),]),
        Row(children: [Icon(CupertinoIcons.check_mark_circled, color: hasNumber ? Colors.green : Colors.grey, size: 20,),const SizedBox(width: 8,),Text("Must contain a number",style: TextStyle(decoration: hasNumber? TextDecoration.lineThrough: TextDecoration.none,color: hasNumber ? Colors.green : Colors.black87,),),]),
        Row(children: [Icon(CupertinoIcons.check_mark_circled, color: hasSpecialChar ? Colors.green : Colors.grey, size: 20,),const SizedBox(width: 8,),Text("Must contain a special character",style: TextStyle(decoration: hasSpecialChar? TextDecoration.lineThrough: TextDecoration.none,color: hasSpecialChar ? Colors.green : Colors.black87,),),]),

        const SizedBox(height: 20),

        // 🔁 Confirm password field
        TextField(
          controller: confirmController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: "Confirm your password",
            labelStyle: const TextStyle(color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: ColorManager.primaryColor,
                width: 2.0,
              ),
            ),
          ),
          cursorColor: ColorManager.primaryColor,
        ),

        const SizedBox(height: 20),

        // 🟢 Create button with API Logic
        ElevatedButton(
          onPressed: (isPasswordValid && passwordsMatch)
              ? () async {
                  if (!passwordsMatch) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Passwords do not match!")),
                    );
                    return;
                  }

                  try {
                    // 1. Create User in Firebase Auth
                    await APIs.auth.createUserWithEmailAndPassword(
                      email: emailController.text.trim(),
                      password: passwordController.text.trim(),
                    );
                    
                    // 2. Update Display Name in Firebase Auth (Fixes name: "null" in Firestore)
                    final currentUser = APIs.auth.currentUser;
                    if (currentUser != null) {
                      await currentUser.updateDisplayName(nameController.text.trim());
                    }

                    // 3. Store user info in Firestore (Password is NOT stored here)
                    if (APIs.auth.currentUser != null) {
                      await APIs.createUser().then((value) {
                         log('User created and stored in DB successfully with name: ${nameController.text.trim()}');
                         
                         // 2. show tost create user and redirect to login page
                         
                         // Show SnackBar/Toast
                         ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text("Account created successfully! Please log in.")),
                         );
                         
                         // 📝 START REDIRECT LOGIC COMMENT 📝
                         
                        Navigator.pushReplacementNamed(context, RoutesManager.login); 
                         // 📝 END REDIRECT LOGIC COMMENT 📝
                         
                      });
                    }

                  } on FirebaseAuthException catch (e) {
                    log("FirebaseAuth Error: $e");
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.message ?? "Auth Error")),
                    );
                  } catch (e) {
                    log("Error: $e");
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Something went wrong")),
                    );
                  }
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: (isPasswordValid && passwordsMatch)
                ? ColorManager.primaryColor
                : const Color(0xE5702833),
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text("Create", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> steps = [_emailStep(), _codeStep(), _passwordStep()];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Sign in Nouri",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (currentStep > 0)
              setState(() => currentStep--);
            else
              Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _progressBar(),
            const SizedBox(height: 40),
            Expanded(child: SingleChildScrollView(child: steps[currentStep])),
          ],
        ),
      ),
    );
  }
}