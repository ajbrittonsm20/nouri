import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

class APIs {
  // Firebase Instances
  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore firestore = FirebaseFirestore.instance;
  static GoogleSignIn googleSignIn = GoogleSignIn.instance;

  // Get Current User safely
  static User? get user => auth.currentUser;

  // Cached user data
  static NouriUser? me;

  // SIGN IN WITH GOOGLE
  static Future<UserCredential?> signInWithGoogle() async {
    try {
      // Corrected: Use authenticate() instead of signIn()
      final GoogleSignInAccount? googleUser = await googleSignIn.authenticate();
      if (googleUser == null) {
        // User cancelled the sign-in flow
        return null;
      }

      final googleAuth = await googleUser.authentication;

      // Corrected: Only use idToken for GoogleAuthProvider.credential
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      // After login - your existing logic
      if (FirebaseAuth.instance.currentUser != null) {
        // Use FirebaseAuth.instance.currentUser
        // Assuming userExists() and createUser() are defined elsewhere
        // and handle their own async nature
        if (!await userExists()) {
          await createUser();
        } else {
          await getSelfInfo();
        }
      }

      return userCredential;
    } catch (e) {
      log("❌ Google Sign In Error: $e");
      return null;
    }
  }

  // CHECK IF USER EXISTS
  static Future<bool> userExists() async {
    final u = auth.currentUser;
    if (u == null) return false;

    return (await firestore.collection('users').doc(u.uid).get()).exists;
  }

  // CREATE USER
  static Future<void> createUser() async {
    final u = auth.currentUser;
    if (u == null) return;

    final time = DateTime.now().toIso8601String();

    final newUser = NouriUser(
      id: u.uid,
      name: u.displayName ?? "Unknown User",
      email: u.email ?? "",
      password: "",
      bio: "",
      image: u.photoURL ?? "",
      createdAt: time,
      lastActive: time,
      isOnline: true,
      pushToken: '',
      recipesCount: 0,
      followingCount: 0,
      followersCount: 0,
    );

    await firestore.collection('users').doc(u.uid).set(newUser.toJson());

    me = newUser;
    log("✅ New User Created");
  }

  // FETCH USER DATA
  static Future<void> getSelfInfo() async {
    final u = auth.currentUser;
    if (u == null) return;

    final doc = await firestore.collection('users').doc(u.uid).get();

    if (doc.exists) {
      me = NouriUser.fromJson(doc.data()!);
      await updateActiveStatus(true);
      log("👤 User Loaded: ${me!.email}");
    }
  }

  // UPDATE ACTIVE STATUS
  static Future<void> updateActiveStatus(bool isOnline) async {
    final u = auth.currentUser;
    if (u == null) return;

    await firestore.collection('users').doc(u.uid).update({
      'isOnline': isOnline,
      'lastActive': DateTime.now().toIso8601String(),
    });
  }

  // SIGN OUT
  static Future<void> signOut() async {
    try {
      await updateActiveStatus(false);
      await googleSignIn.signOut();
      await auth.signOut();
      me = null;
    } catch (e) {
      log("❌ Sign Out Error: $e");
    }
  }
}
