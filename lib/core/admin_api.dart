import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AdminApi {
  static const String baseUrl = "https://b2ktour.top/Api/S2k_Tour_Mamun_420";
  static String? token;

  // Load saved token on app start
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('admin_token');
  }

  // Save token after login
  static Future<void> saveToken(String t) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_token', t);
    token = t;
  }

  // Clear token on logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_token');
    token = null;
  }

  static Map<String, String> get _headers => {
        "X-API-KEY": "S2K_ADMIN_SECURE_2026_X9K2M7",
        "Content-Type": "application/json",
        if (token != null && token!.isNotEmpty) "Authorization": "Bearer $token",
      };

  // GET request
  static Future<Map<String, dynamic>> get(String path) async {
    final res = await http.get(
      Uri.parse("$baseUrl/$path"),
      headers: _headers,
    );
    if (res.statusCode >= 400) {
      try {
        final err = jsonDecode(res.body);
        return {"status": "error", "message": err['message'] ?? "HTTP ${res.statusCode}"};
      } catch (_) {
        return {"status": "error", "message": "HTTP ${res.statusCode}"};
      }
    }
    return jsonDecode(res.body);
  }

  // POST request
  static Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse("$baseUrl/$path"),
      headers: _headers,
      body: jsonEncode(body),
    );
    if (res.statusCode >= 400) {
      try {
        final err = jsonDecode(res.body);
        return {"status": "error", "message": err['message'] ?? "HTTP ${res.statusCode}"};
      } catch (_) {
        return {"status": "error", "message": "HTTP ${res.statusCode}"};
      }
    }
    return jsonDecode(res.body);
  }
}
