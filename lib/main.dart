import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/signup_page.dart'; // Ensure this import exists
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pages/calculator_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AlerticaApp());
}

class AlerticaApp extends StatelessWidget {
  const AlerticaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => CalculatorScreen(),
        '/home': (context) => HomePage(),
        '/login_page': (context) => LoginPage(),
        '/signup_page': (context) => SignupPage(), // Register signup page
        '/calculator': (context) => const CalculatorScreen(),
      },
    );
  }
}
