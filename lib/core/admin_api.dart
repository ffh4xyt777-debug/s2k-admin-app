import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminApi {
  static const String baseUrl = "https://b2ktour.top/Api/S2k_Tour_Mamun_420";

  static Future<Map<String, dynamic>> get(String path) async {
    final res = await http.get(
      Uri.parse("$baseUrl/$path"),
      headers: {
        "X-API-KEY": "S2K_TOUR_SECRET_2026",
        "Content-Type": "application/json",
      },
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

  static Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse("$baseUrl/$path"),
      headers: {
        "X-API-KEY": "S2K_TOUR_SECRET_2026",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );
    return jsonDecode(res.body);
  }
}