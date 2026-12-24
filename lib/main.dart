
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'screens/main_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Login menggunakan Anonymous Authentication
  try {
    UserCredential userCredential =
        await FirebaseAuth.instance.signInAnonymously();

    debugPrint(
      'FIREBASE LOGIN BERHASIL: ${userCredential.user?.uid}',
    );
  } catch (e) {
    debugPrint('FIREBASE LOGIN ERROR: $e');
  }

  runApp(const SmartIrrigationApp());
}

class SmartIrrigationApp extends StatelessWidget {
  const SmartIrrigationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Irrigation',
      theme: AppTheme.lightTheme,
      home: const MainNavigation(),
    );
  }
}
