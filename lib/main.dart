import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Ocean Luxury',

      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF08131F),
        primaryColor: const Color(0xFFD4AF37),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A2342),
          elevation: 0,
          centerTitle: true,
        ),
      ),

      home:SplashScreen(),
    );
  }
}