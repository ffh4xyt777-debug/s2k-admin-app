import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminApi {
  static const String baseUrl = "https://b2ktour.top/Api/S2k_Tour_Mamun_420";

  static Future<Map<String, dynamic>> get(String path) async {
    final res = await http.get(Uri.parse("$baseUrl/$path"));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse("$baseUrl/$path"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );
    return jsonDecode(res.body);
  }
}