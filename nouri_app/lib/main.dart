import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Import Firebase Core
import 'package:nouri_app/routes/routes.dart';
import 'firebase_options.dart'; // Import the generated Firebase options file

void main() async { // Make main() asynchronous
  // 1. Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Single Firebase init (Auth, FCM, Storage only). Skip if already initialized (e.g. by native).
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).catchError((Object e, StackTrace st) {
      if (e.toString().contains('duplicate-app') ||
          e.toString().contains('already exists')) {
        debugPrint('Firebase [DEFAULT] already exists, using existing app.');
        return Firebase.app();
      }
      throw e;
    });
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: RoutesManager.splash,
      routes: RoutesManager.getRoutes(),
      onGenerateRoute: RoutesManager.generateRoute,
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.white,
      ),
    );
  }
}
