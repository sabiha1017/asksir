import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

class AuthService {
  // Save user data after login/register
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    try {
      debugPrint('🔥 AuthService: Starting to save user data...');
      debugPrint('🔥 User Data to save: $userData');

      final prefs = await SharedPreferences.getInstance();
      debugPrint('🔥 SharedPreferences instance obtained');

      final userDataString = json.encode(userData);
      debugPrint('🔥 JSON encoded: $userDataString');

      final result1 = await prefs.setString('user_data', userDataString);
      debugPrint('🔥 setString result: $result1');

      final result2 = await prefs.setBool('is_logged_in', true);
      debugPrint('🔥 setBool result: $result2');

      // Verify save
      final savedData = prefs.getString('user_data');
      final isLoggedIn = prefs.getBool('is_logged_in');
      debugPrint('✅ SAVED DATA VERIFICATION:');
      debugPrint('✅ user_data: $savedData');
      debugPrint('✅ is_logged_in: $isLoggedIn');
    } catch (e) {
      debugPrint('❌ ERROR saving user data: $e');
      rethrow;
    }
  }

  // Get user data
  static Future<Map<String, dynamic>?> getUserData() async {
    try {
      debugPrint('🔍 AuthService: Getting user data...');
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString('user_data');

      debugPrint('🔍 Retrieved user_data: $userDataString');

      if (userDataString != null) {
        final userData = json.decode(userDataString);
        debugPrint('✅ User data found: $userData');
        return userData;
      }

      debugPrint('⚠️ No user data found');
      return null;
    } catch (e) {
      debugPrint('❌ ERROR getting user data: $e');
      return null;
    }
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    try {
      debugPrint('🔍 Checking if user is logged in...');
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      debugPrint('🔍 is_logged_in: $isLoggedIn');
      return isLoggedIn;
    } catch (e) {
      debugPrint('❌ ERROR checking login status: $e');
      return false;
    }
  }

  // Logout - Clear user data
  static Future<void> logout() async {
    try {
      debugPrint('🔥 AuthService: Logging out...');
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('user_data');
      await prefs.setBool('is_logged_in', false);

      debugPrint('✅ Logout successful');

      // Verify
      final userData = prefs.getString('user_data');
      final isLoggedIn = prefs.getBool('is_logged_in');
      debugPrint(
        '✅ After logout - user_data: $userData, is_logged_in: $isLoggedIn',
      );
    } catch (e) {
      debugPrint('❌ ERROR during logout: $e');
      rethrow;
    }
  }

  // Debug: Print all stored data
  static Future<void> debugPrintAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    debugPrint('📋 ALL STORED KEYS: $keys');
    for (var key in keys) {
      debugPrint('📋 $key: ${prefs.get(key)}');
    }
  }
}
