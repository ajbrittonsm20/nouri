import 'package:firebase_auth/firebase_auth.dart';
import 'package:nouri_app/routes/routes.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Function to handle Sign Out
  void _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    // Navigate back to login/onboarding screen
    Navigator.pushNamedAndRemoveUntil(
      context,
      RoutesManager.onboarding,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Settings and activities",
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ----------- Preferences Section -------------
            const Text(
              "Preferences",
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff7A7D88)),
            ),
            const SizedBox(height: 10),

            _settingsCard([
              _tile(Icons.lock_outline, "Privacy Settings"),
              _tile(Icons.favorite_border, "Favorites"),
              _tile(Icons.notifications_none, "Notifications"),
              _tile(Icons.edit_outlined, "Creator Preferences"),
              _tile(Icons.credit_card, "Payment methods"),
            ]),

            const SizedBox(height: 25),

            // ----------- Support Section -------------
            const Text(
              "Support",
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff7A7D88)),
            ),
            const SizedBox(height: 10),

            _settingsCard([
              _tile(Icons.bug_report_outlined, "Report a bug"),
              _tile(CupertinoIcons.phone, "Contact Support"),
              _tile(Icons.feedback_outlined, "Feedback"),
              _tile(Icons.info_outline, "Version Info"),
            ]),

            const SizedBox(height: 25),

            // ----------- Login Section (3rd Card) -------------
            const Text(
              "Login",
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff7A7D88)),
            ),
            const SizedBox(height: 10),

            _settingsCard([
              // Custom Tile for Sign Out (Red Color + OnTap Action)
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  "Log out",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600, // Slightly bolder for emphasis
                    color: Colors.red, // Red Text
                  ),
                ),
                onTap: () => _signOut(context), // Trigger Sign Out
              ),
            ]),
            
            const SizedBox(height: 40), // Bottom padding
          ],
        ),
      ),
    );
  }

  // ------------------ SETTINGS CARD ------------------
  Widget _settingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(children: children),
    );
  }

  // ------------------ ROW TILE ------------------
  static Widget _tile(IconData icon, String title) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.black87),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        ),
        const Divider(height: 1, thickness: 0.4),
      ],
    );
  }
}