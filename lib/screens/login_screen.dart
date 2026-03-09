// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
// ignore: unnecessary_import
import 'package:flutter/foundation.dart';
import 'package:douts/theme/app_colors.dart';
import 'package:douts/services/api_service.dart';
import 'package:douts/services/auth_service.dart';
import 'package:douts/models/user_model.dart';
import 'home_screen.dart';
import 'admin_screen.dart'; // ✅ Faculty navigates here after login

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailOrPhoneController = TextEditingController(); // ✅ single field for both
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _isCheckingAuth = true;

  @override
  void initState() {
    super.initState();
    _checkIfLoggedIn();
  }

  @override
  void dispose() {
    _emailOrPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ─── Auto-login check (unchanged logic) ──────────────────────────────────
  Future<void> _checkIfLoggedIn() async {
    debugPrint('🔍 LOGIN: Checking if user is already logged in...');

    try {
      final isLoggedIn = await AuthService.isLoggedIn();
      debugPrint('🔍 LOGIN: isLoggedIn = $isLoggedIn');

      if (isLoggedIn) {
        final userData = await AuthService.getUserData();
        debugPrint('🔍 LOGIN: Found saved user data: $userData');

        if (userData != null) {
          User user = User.fromJson(userData);
          debugPrint('✅ LOGIN: Auto-login successful for ${user.fullName}');
          debugPrint('✅ LOGIN: User ID: ${user.id}');

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomeScreen(userId: user.id),
            ),
          );
          return;
        }
      }

      debugPrint('🔍 LOGIN: No saved login found, showing login screen');
    } catch (e) {
      debugPrint('❌ LOGIN: Error checking login status: $e');
    }

    setState(() {
      _isCheckingAuth = false;
    });
  }

  // ─── Smart Login dispatcher ───────────────────────────────────────────────
  // @ ఉంటే → student (email), @ లేకపోతే → faculty (phone)
  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final input = _emailOrPhoneController.text.trim();
      final isFaculty = !input.contains('@');

      debugPrint(
        '🔀 LOGIN: input="$input" → ${isFaculty ? "FACULTY API (phone)" : "STUDENT API (email)"}',
      );

      if (isFaculty) {
        await _doFacultyLogin(input);
      } else {
        await _doStudentLogin(input);
      }
    }
  }

  // ─── Student Login (original logic, zero changes) ────────────────────────
  Future<void> _doStudentLogin(String email) async {
    try {
      debugPrint('🚀 LOGIN: Starting login process...');
      debugPrint('🚀 LOGIN: Email: $email');

      final response = await ApiService.login(
        email,
        _passwordController.text,
      );

      debugPrint('📡 LOGIN: API Response received');
      debugPrint('📡 LOGIN: Response status: ${response['status']}');
      debugPrint('📡 LOGIN: Full response: $response');

      setState(() => _isLoading = false);

      if (response['status'] == true) {
        debugPrint('✅ LOGIN: Login successful!');

        User user = User.fromJson(response['user']);
        debugPrint('✅ LOGIN: User parsed - Name: ${user.fullName}, Email: ${user.email}');
        debugPrint('✅ LOGIN: User ID: ${user.id}');

        try {
          await AuthService.saveUserData(response['user']);
          debugPrint('✅ LOGIN: SharedPreferences save call completed');
          await AuthService.debugPrintAll();
          final savedData = await AuthService.getUserData();
          debugPrint('🔍 LOGIN: Retrieved saved data: $savedData');
          final isLoggedIn = await AuthService.isLoggedIn();
          debugPrint('🔍 LOGIN: Is logged in check: $isLoggedIn');
        } catch (e) {
          debugPrint('❌ LOGIN: Error saving to SharedPreferences: $e');
        }

        debugPrint('🚀 LOGIN: Navigating to home screen...');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(userId: user.id),
          ),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Welcome ${user.fullName}!'),
            backgroundColor: AppColors.primary,
            duration: const Duration(seconds: 2),
          ),
        );

        debugPrint('✅ LOGIN: Login process completed successfully!');
      } else {
        debugPrint('❌ LOGIN: Login failed - ${response['message']}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Login failed'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ LOGIN: Exception occurred: $e');
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // ─── Faculty Login (NEW — hits admin_login.php) ───────────────────────────
  Future<void> _doFacultyLogin(String phone) async {
    try {
      debugPrint('🚀 FACULTY LOGIN: Starting...');
      debugPrint('🚀 FACULTY LOGIN: Phone: $phone');

      // POST http://localhost/asksir_api/admin_login.php
      // body: { "phone": "...", "password": "..." }
      final response = await ApiService.facultyLogin(
        phone,
        _passwordController.text,
      );

      debugPrint('📡 FACULTY LOGIN: Response: $response');

      setState(() => _isLoading = false);

      if (response['status'] == true) {
        final admin = response['admin'];
        final String name = admin['name'] ?? 'Faculty';
        final int facultyId = admin['id'];

        debugPrint('✅ FACULTY LOGIN: Name=$name, ID=$facultyId');

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AdminScreen(adminId: facultyId),
          ),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Welcome $name!'),
            backgroundColor: AppColors.primary,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        debugPrint('❌ FACULTY LOGIN: Failed - ${response['message']}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Login failed'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ FACULTY LOGIN: Exception: $e');
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              const SizedBox(height: 16),
              const Text(
                'Loading...',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 60),

                  // ── Logo (unchanged) ──────────────────────────────────
                  Center(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Image.asset(
                        'assets/logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ── Welcome Text (unchanged) ──────────────────────────
                  const Text(
                    'Welcome Back!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Login to continue to AskSir',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ── Email / Phone Field ───────────────────────────────
                  // ✅ Only change in UI: label + hint updated, icon changed
                  TextFormField(
                    controller: _emailOrPhoneController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email / Phone Number',
                      hintText: 'Enter your email or phone number',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email or phone number';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // ── Password Field (unchanged) ────────────────────────
                  TextFormField(
                    controller: _passwordController,
                    obscureText: !_isPasswordVisible,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 12),

                  // ── Forgot Password (unchanged) ───────────────────────
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Forgot password feature coming soon'),
                          ),
                        );
                      },
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Login Button (unchanged) ──────────────────────────
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── OR Divider (unchanged) ────────────────────────────
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ── Register Link (unchanged) ─────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/register');
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Register',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}