import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // ⚠️ Change this based on your device
  static const String baseUrl = 'http://10.0.2.2/asksir_api';

  // ─── Student Login (form-data — login.php reads $_POST) ──────────────────
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login.php'),
            body: {'email': email, 'password': password}, // form-data OK
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Connection timeout'),
          );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'status': false, 'message': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      return {'status': false, 'message': 'Connection error: ${e.toString()}'};
    }
  }

  // ─── Faculty Login ────────────────────────────────────────────────────────
  // ✅ FIX: JSON body + Content-Type header add చేశాను
  // admin_login.php లో file_get_contents("php://input") వాడుతోంది
  // కాబట్టి JSON గా పంపాలి — form-data పని చేయదు!
  static Future<Map<String, dynamic>> facultyLogin(
    String phone,
    String password,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/admin_login.php'),
            headers: {
              'Content-Type': 'application/json', // ✅ ఇది లేకపోవడమే problem!
            },
            body: jsonEncode({                    // ✅ jsonEncode — form-data కాదు
              'phone': phone,
              'password': password,
            }),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Connection timeout'),
          );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'status': false, 'message': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      return {'status': false, 'message': 'Connection error: ${e.toString()}'};
    }
  }

  // ─── Register ─────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String hallticketNo,
    required String phone,
    required String year,
    required String groupName,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/register.php'),
            body: {
              'full_name': fullName,
              'email': email,
              'password': password,
              'hallticket_no': hallticketNo,
              'phone': phone,
              'year': year,
              'group_name': groupName,
            },
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Connection timeout'),
          );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'status': false, 'message': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      return {'status': false, 'message': 'Connection error: ${e.toString()}'};
    }
  }
}