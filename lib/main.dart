import 'package:flutter/material.dart';
import 'package:douts/screens/splash_screen.dart';
import 'package:douts/screens/login_screen.dart';
import 'package:douts/screens/register_screen.dart';
import 'package:douts/screens/home_screen.dart';
import 'package:douts/screens/profile_screen.dart';
import 'package:douts/screens/subjects.dart';
import 'package:douts/screens/faculty_screen.dart';
import 'package:douts/screens/douts_screen.dart';
import 'package:douts/theme/app_colors.dart';

void main() {
  runApp(const AskSirApp());
}

class AskSirApp extends StatelessWidget {
  const AskSirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AskSir - Doubt Resolver',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      home: const SplashScreen(),

      routes: {
        '/splash':    (context) => const SplashScreen(),
        '/login':     (context) => const LoginScreen(),
        '/register':  (context) => const RegisterScreen(),
        '/home':      (context) => const HomeScreen(),
        '/profile':   (context) => const ProfileScreen(),
        '/subjects':  (context) => const SubjectsScreen(),
        '/faculty':   (context) => const FacultyScreen(),
        '/doubts':    (context) => const DoutsScreen(),
      },
    );
  }
}